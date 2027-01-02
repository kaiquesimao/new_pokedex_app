import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/locale/game_text_source.dart';
import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/core/network/poke_api_limits.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/mappers/ability_detail_mapper.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/ability_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:riverpod/misc.dart';

/// Number of Pokémon summaries fetched per batch for an ability list.
const int abilityPokemonBatchSize = 30;

const String _abilityDetailCacheCategory = 'ability_detail';

Map<String, dynamic>? _decodeAbilityJson(String raw) {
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

List<Map<String, dynamic>> _abilityMapList(Object? value) {
  if (value is! List) return const [];
  final result = <Map<String, dynamic>>[];
  for (final item in value) {
    if (item is Map<String, dynamic>) {
      result.add(item);
    } else if (item is Map<Object?, Object?>) {
      result.add(Map<String, dynamic>.from(item));
    }
  }
  return result;
}

bool _hasAbilityEffectEntry(
  List<Map<String, dynamic>> entries,
  String targetLang,
  String textKey,
) {
  for (final entry in entries) {
    final language = entry['language'];
    final langName = language is Map<Object?, Object?>
        ? language['name'] as String?
        : null;
    if (langName != targetLang) continue;
    final text = entry[textKey] as String?;
    if (text != null && text.trim().isNotEmpty) return true;
  }
  return false;
}

/// Fetches and maps `/ability/{slug}` for the current app locale.
final FutureProviderFamily<AbilityDetail, String> abilityDetailProvider =
    FutureProvider.family<AbilityDetail, String>(
      (ref, slug) async {
        final normalizedSlug = slug.trim().toLowerCase();
        final db = ref.watch(appDatabaseProvider);
        final client = ref.watch(pokeApiClientProvider);
        final locale = ref.watch(appLocaleProvider);
        final targetLang = locale.pokeApiCode;

        Map<String, dynamic>? cachedJson;
        var isFresh = false;
        try {
          final cached = await db.getReferenceEntry(
            category: _abilityDetailCacheCategory,
            slug: normalizedSlug,
          );
          if (cached != null) {
            cachedJson = _decodeAbilityJson(cached.payloadJson);
            isFresh = db.isFresh(cached.cachedAt);
          }
        } on Object {
          cachedJson = null;
          isFresh = false;
        }

        Map<String, dynamic> json;
        if (cachedJson != null && isFresh) {
          json = cachedJson;
        } else {
          try {
            json = await client.getAbility(normalizedSlug);
            try {
              final rawName = json['name'];
              final cacheName = rawName is String && rawName.trim().isNotEmpty
                  ? rawName.trim()
                  : normalizedSlug;
              await db.upsertReferenceEntry(
                category: _abilityDetailCacheCategory,
                slug: normalizedSlug,
                name: cacheName,
                payloadJson: jsonEncode(json),
              );
            } on Object {
              // Keep fetched payload even if persistence fails.
            }
          } on Object {
            if (cachedJson != null) {
              json = cachedJson;
            } else {
              rethrow;
            }
          }
        }

        final mapped = mapAbilityDetailJson(
          json,
          fallbackSlug: normalizedSlug,
          targetLang: targetLang,
        );
        if (targetLang == 'en') return mapped;

        final resolver = ref.watch(gameTextResolverProvider);
        final mt = ref.watch(machineTranslationBackendProvider);

        final namesList = json['names'] as List<dynamic>? ?? const [];
        final resolvedName = await resolver.resolveFromEntries(
          entries: namesList,
          kind: GameTextKind.name,
          targetLang: targetLang,
          slugFallback: mapped.displayName,
        );

        final effectEntries = _abilityMapList(json['effect_entries']);
        final hasOfficialShort = _hasAbilityEffectEntry(
          effectEntries,
          targetLang,
          'short_effect',
        );
        final hasOfficialEffect = _hasAbilityEffectEntry(
          effectEntries,
          targetLang,
          'effect',
        );

        final flavorEntries = _abilityMapList(json['flavor_text_entries']);
        final usedFlavorFallback =
            !_hasAbilityEffectEntry(effectEntries, targetLang, 'short_effect') &&
            !_hasAbilityEffectEntry(effectEntries, 'en', 'short_effect') &&
            !_hasAbilityEffectEntry(effectEntries, targetLang, 'effect') &&
            !_hasAbilityEffectEntry(effectEntries, 'en', 'effect');
        final hasOfficialFlavor =
            usedFlavorFallback &&
            PokeApiLocalizedText.hasEntry(
              flavorEntries,
              targetLang,
              'flavor_text',
            );

        Future<String?> translateText(String? text, bool isOfficial) async {
          if (isOfficial || text == null || text.trim().isEmpty) return text;
          final translated = await mt.translate(
            text: text,
            fromLang: 'en',
            toLang: targetLang,
          );
          return (translated != null && translated.trim().isNotEmpty)
              ? translated.trim()
              : text;
        }

        final shortIsOfficial = usedFlavorFallback
            ? hasOfficialFlavor
            : hasOfficialShort;
        final effectIsOfficial = usedFlavorFallback
            ? hasOfficialFlavor
            : hasOfficialEffect;

        String? shortEffect;
        String? effect;
        if (mapped.shortEffect != null &&
            mapped.shortEffect == mapped.effect &&
            !shortIsOfficial &&
            !effectIsOfficial) {
          final translated = await translateText(mapped.shortEffect, false);
          shortEffect = translated;
          effect = translated;
        } else {
          final results = await Future.wait([
            translateText(mapped.shortEffect, shortIsOfficial),
            translateText(mapped.effect, effectIsOfficial),
          ]);
          shortEffect = results[0];
          effect = results[1];
        }

        return AbilityDetail(
          slug: mapped.slug,
          displayName: resolvedName.text,
          shortEffect: shortEffect,
          effect: effect,
          pokemon: mapped.pokemon,
        );
      },
      // Surface network/API errors immediately so OfflineEmptyState + retry works.
      retry: (_, _) => null,
    );

/// Paginated summary loading state for Pokémon belonging to an ability.
class const AbilityPokemonSummariesState({
  final Map<int, PokemonSummary> byId = const {},
  final Set<int> attemptedIds = const {},
  final bool isLoading = false,
  final bool isLoadingMore = false,
  final int requestedCount = 0,
  final int loadedCount = 0,
  final int totalCount = 0,
}) {
  bool get hasMore => loadedCount < totalCount;

  List<PokemonSummary> get items => byId.values.toList();

  AbilityPokemonSummariesState copyWith({
    Map<int, PokemonSummary>? byId,
    Set<int>? attemptedIds,
    bool? isLoading,
    bool? isLoadingMore,
    int? requestedCount,
    int? loadedCount,
    int? totalCount,
  }) {
    return AbilityPokemonSummariesState(
      byId: byId ?? this.byId,
      attemptedIds: attemptedIds ?? this.attemptedIds,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      requestedCount: requestedCount ?? this.requestedCount,
      loadedCount: loadedCount ?? this.loadedCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

/// Loads [PokemonSummary] items for an ability in bounded-concurrency batches.
class AbilityPokemonSummariesNotifier(final String abilitySlug)
    extends Notifier<AbilityPokemonSummariesState> {
  PokemonRepository get _repository => ref.read(pokemonRepositoryProvider);

  static const int _concurrency = pokeApiMaxConcurrentRequests;
  int _generation = 0;
  List<AbilityPokemonEntry> _entries = const [];

  @override
  AbilityPokemonSummariesState build() {
    final generation = ++_generation;
    final detailAsync = ref.watch(abilityDetailProvider(abilitySlug));

    return detailAsync.when(
      loading: () {
        _entries = const [];
        return const AbilityPokemonSummariesState(isLoading: true);
      },
      error: (_, _) {
        _entries = const [];
        return const AbilityPokemonSummariesState();
      },
      data: (detail) {
        _entries = detail.pokemon;
        if (_entries.isEmpty) {
          return const AbilityPokemonSummariesState();
        }

        final initialCount = math.min(
          _entries.length,
          abilityPokemonBatchSize,
        );
        unawaited(
          Future.microtask(
            () => _loadRange(
              start: 0,
              end: initialCount,
              isInitial: true,
              generation: generation,
            ),
          ),
        );
        return AbilityPokemonSummariesState(
          isLoading: true,
          requestedCount: initialCount,
          totalCount: _entries.length,
        );
      },
    );
  }

  /// Loads the next batch of Pokémon summaries when more entries remain.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    if (_entries.isEmpty) return;

    final start = state.loadedCount;
    final end = math.min(
      _entries.length,
      start + abilityPokemonBatchSize,
    );
    if (end <= start) return;

    await _loadRange(
      start: start,
      end: end,
      isInitial: false,
      generation: _generation,
    );
  }

  Future<void> _loadRange({
    required int start,
    required int end,
    required bool isInitial,
    required int generation,
  }) async {
    if (!ref.mounted || generation != _generation) return;

    final batch = _entries.sublist(start, end);
    if (batch.isEmpty) return;

    state = state.copyWith(
      isLoading: isInitial,
      isLoadingMore: !isInitial,
      requestedCount: end,
      totalCount: _entries.length,
    );

    final nextById = Map<int, PokemonSummary>.from(state.byId);
    final nextAttempted = Set<int>.from(state.attemptedIds);
    var nextIndex = 0;

    void publish({required bool done}) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        byId: Map<int, PokemonSummary>.unmodifiable(nextById),
        attemptedIds: Set<int>.unmodifiable(nextAttempted),
        isLoading: isInitial && !done,
        isLoadingMore: !isInitial && !done,
        requestedCount: end,
        loadedCount: done ? end : state.loadedCount,
        totalCount: _entries.length,
      );
    }

    Future<void> worker() async {
      while (true) {
        if (!ref.mounted || generation != _generation) return;
        final index = nextIndex++;
        if (index >= batch.length) return;

        final entry = batch[index];
        try {
          final summary = await _repository.getSummaryById(entry.pokemonId);
          nextById[entry.pokemonId] = summary;
        } on Object catch (_) {
          // Keep row visible with slug/id fallback when a single summary fails.
        } finally {
          nextAttempted.add(entry.pokemonId);
        }

        publish(done: false);
      }
    }

    final workerCount = math.min(_concurrency, batch.length);
    await Future.wait(List.generate(workerCount, (_) => worker()));
    publish(done: true);
  }
}

/// Family provider tracking incremental summary fetches for an ability slug.
final NotifierProviderFamily<
  AbilityPokemonSummariesNotifier,
  AbilityPokemonSummariesState,
  String
>
abilityPokemonSummariesProvider =
    NotifierProvider.family<
      AbilityPokemonSummariesNotifier,
      AbilityPokemonSummariesState,
      String
    >(AbilityPokemonSummariesNotifier.new);
