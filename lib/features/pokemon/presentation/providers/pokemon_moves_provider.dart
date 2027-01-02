import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/core/network/poke_api_limits.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_move_models.dart';
import 'package:pokedex_app/features/pokemon/data/special_moves_catalog.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:riverpod/misc.dart';

const String _moveDetailCacheCategory = 'move_detail';

/// Fetches the raw JSON payload for a PokéAPI `/move/:slug` resource.
typedef MoveJsonFetcher = Future<Map<String, dynamic>> Function(String slug);

/// Cache / provider family key for a localized move detail summary.
typedef MoveDetailKey = ({String slug, String targetLang});

/// Simple bounded-concurrency gate keeping move requests within
/// [pokeApiMaxConcurrentRequests].
class _AsyncSemaphore(final int _maxConcurrent) {
  int _active = 0;
  final Queue<Completer<void>> _waiters = Queue<Completer<void>>();

  Future<T> run<T>(Future<T> Function() action) async {
    if (_active >= _maxConcurrent) {
      final completer = Completer<void>();
      _waiters.addLast(completer);
      await completer.future;
    }
    _active++;
    try {
      return await action();
    } finally {
      _active--;
      if (_waiters.isNotEmpty) {
        _waiters.removeFirst().complete();
      }
    }
  }
}

/// Default move JSON fetcher backed by [dioProvider].
///
/// Coordinators can swap this to `ref.watch(pokeApiClientProvider).getMove`
/// once `PokeApiClient.getMove` is added; tests can override it directly.
final moveJsonFetcherProvider = Provider<MoveJsonFetcher>((ref) {
  final client = ref.watch(pokeApiClientProvider);
  final semaphore = _AsyncSemaphore(pokeApiMaxConcurrentRequests);
  return (slug) => semaphore.run(() => client.getMove(slug));
});

/// In-memory cache of parsed [MoveDetailSummary] values keyed by
/// `(slug, targetLang)` so scrolling and filtering never refetch.
class MoveDetailMemoryCache {
  final Map<MoveDetailKey, MoveDetailSummary> _entries = {};

  MoveDetailSummary? get(MoveDetailKey key) => _entries[key];

  String? localizedNameFor(String slug, String targetLang) {
    final trimmed = slug.trim();
    if (trimmed.isEmpty) return null;
    final entry =
        _entries[(slug: trimmed, targetLang: targetLang)] ??
        _entries[(slug: trimmed.toLowerCase(), targetLang: targetLang)];
    return entry?.name;
  }

  void set(MoveDetailKey key, MoveDetailSummary summary) {
    _entries[key] = summary;
  }

  void clear() => _entries.clear();
}

final moveDetailMemoryCacheProvider = Provider<MoveDetailMemoryCache>(
  (ref) => MoveDetailMemoryCache(),
);

Map<String, dynamic>? _decodeMoveJson(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic> && decoded.isNotEmpty) return decoded;
    if (decoded is Map<Object?, Object?> && decoded.isNotEmpty) {
      return Map<String, dynamic>.from(decoded);
    }
  } on FormatException {
    return null;
  }
  return null;
}

List<Map<String, dynamic>> _moveMapList(Object? raw) {
  if (raw is! List<dynamic>) return const [];
  final result = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      result.add(item);
    } else if (item is Map<Object?, Object?>) {
      result.add(Map<String, dynamic>.from(item));
    }
  }
  return result;
}

bool _hasMoveShortEffect(
  List<Map<String, dynamic>> entries,
  String targetLang,
) {
  for (final entry in entries) {
    final language = entry['language'];
    final langName = language is Map<Object?, Object?>
        ? language['name'] as String?
        : null;
    if (langName != targetLang) continue;
    final text = entry['short_effect'] as String?;
    if (text != null && text.trim().isNotEmpty) return true;
  }
  return false;
}

/// Lazily fetches and caches localized metadata for a single move.
///
/// Returns `null` when offline or when a request fails so the UI can fall back
/// cleanly to the move slug and placeholder stat values without crashing.
final FutureProviderFamily<MoveDetailSummary?, MoveDetailKey>
moveDetailSummaryProvider =
    FutureProvider.family<MoveDetailSummary?, MoveDetailKey>(
      (ref, key) async {
        final slug = key.slug.trim();
        if (slug.isEmpty) return null;

        final cache = ref.watch(moveDetailMemoryCacheProvider);
        final cached = cache.get(key);
        if (cached != null) return cached;

        final curated = curatedSpecialMoveBySlug(slug);
        if (curated != null) {
          final summary = toMoveDetailSummary(
            curated,
            targetLang: key.targetLang,
          );
          cache.set(key, summary);
          return summary;
        }

        final normalizedSlug = slug.toLowerCase();
        final db = ref.watch(appDatabaseProvider);
        Map<String, dynamic>? diskJson;
        var isFresh = false;
        try {
          final entry = await db.getReferenceEntry(
            category: _moveDetailCacheCategory,
            slug: normalizedSlug,
          );
          if (entry != null) {
            diskJson = _decodeMoveJson(entry.payloadJson);
            isFresh = db.isFresh(entry.cachedAt);
          }
        } on Object {
          diskJson = null;
          isFresh = false;
        }

        Map<String, dynamic> json;
        if (diskJson != null && isFresh) {
          json = diskJson;
        } else {
          final fetcher = ref.watch(moveJsonFetcherProvider);
          try {
            json = await fetcher(slug);
            try {
              final rawName = json['name'];
              final cacheName = rawName is String && rawName.trim().isNotEmpty
                  ? rawName.trim()
                  : normalizedSlug;
              await db.upsertReferenceEntry(
                category: _moveDetailCacheCategory,
                slug: normalizedSlug,
                name: cacheName,
                payloadJson: jsonEncode(json),
              );
            } on Object {
              // Keep fetched payload even if disk write fails.
            }
          } on Object catch (_) {
            if (diskJson != null) {
              json = diskJson;
            } else {
              return null;
            }
          }
        }

        var summary = parseMoveDetailJson(json, targetLang: key.targetLang);
        if (key.targetLang != 'en') {
          final mt = ref.watch(machineTranslationBackendProvider);
          final namesList = _moveMapList(json['names']);
          final hasOfficialName = PokeApiLocalizedText.hasEntry(
            namesList,
            key.targetLang,
            'name',
          );
          final effectEntries = _moveMapList(json['effect_entries']);
          final hasOfficialEffect = _hasMoveShortEffect(
            effectEntries,
            key.targetLang,
          );

          Future<String?> translateIfNeeded(
            String? text,
            bool isOfficial,
          ) async {
            if (isOfficial || text == null || text.trim().isEmpty) return text;
            final translated = await mt.translate(
              text: text,
              fromLang: 'en',
              toLang: key.targetLang,
            );
            return (translated != null && translated.trim().isNotEmpty)
                ? translated.trim()
                : text;
          }

          final results = await Future.wait([
            translateIfNeeded(summary.name, hasOfficialName),
            translateIfNeeded(summary.shortEffect, hasOfficialEffect),
          ]);
          summary = MoveDetailSummary(
            slug: summary.slug,
            name: results[0] ?? summary.name,
            type: summary.type,
            damageClass: summary.damageClass,
            power: summary.power,
            accuracy: summary.accuracy,
            pp: summary.pp,
            shortEffect: results[1],
          );
        }

        cache.set(key, summary);
        return summary;
      },
    );
