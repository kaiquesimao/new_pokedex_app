import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/network/poke_api_limits.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_move_models.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:riverpod/misc.dart';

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
  final dio = ref.watch(dioProvider);
  final semaphore = _AsyncSemaphore(pokeApiMaxConcurrentRequests);
  return (slug) => semaphore.run(() async {
    final response = await dio.get<Map<String, dynamic>>('/move/$slug');
    return response.data ?? const <String, dynamic>{};
  });
});

/// In-memory cache of parsed [MoveDetailSummary] values keyed by
/// `(slug, targetLang)` so scrolling and filtering never refetch.
class MoveDetailMemoryCache {
  final Map<MoveDetailKey, MoveDetailSummary> _entries = {};

  MoveDetailSummary? get(MoveDetailKey key) => _entries[key];

  void set(MoveDetailKey key, MoveDetailSummary summary) {
    _entries[key] = summary;
  }

  void clear() => _entries.clear();
}

final moveDetailMemoryCacheProvider = Provider<MoveDetailMemoryCache>(
  (ref) => MoveDetailMemoryCache(),
);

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

        final fetcher = ref.watch(moveJsonFetcherProvider);
        try {
          final json = await fetcher(slug);
          final summary = parseMoveDetailJson(json, targetLang: key.targetLang);
          cache.set(key, summary);
          return summary;
        } on Object catch (_) {
          return null;
        }
      },
    );
