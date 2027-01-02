import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/network/connectivity_service.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/network/poke_api_limits.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_ref.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_stat_sorter.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_form_visibility.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_list_filter_utils.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

class const PokemonListState({
  final List<PokemonSummary> items = const [],
  final bool isLoadingIds = false,
  final bool isLoadingSummaries = false,
  final bool isLoadingMore = false,
  final bool hasMore = true,
  final int nextOffset = 0,
  final int lockedItemCount = 0,
  final int batchTarget = 0,
  final String? error,
  final bool errorIsConnectivityFailure = false,
  final bool isOfflineMode = false,
  final List<int> catalogIds = const [],
  final int catalogCursor = 0,
}) {
  bool get isInitialLoading => isLoadingIds && items.isEmpty;

  bool get showFullSkeleton =>
      items.isEmpty && (isLoadingIds || isLoadingSummaries);

  PokemonListState copyWith({
    List<PokemonSummary>? items,
    bool? isLoadingIds,
    bool? isLoadingSummaries,
    bool? isLoadingMore,
    bool? hasMore,
    int? nextOffset,
    int? lockedItemCount,
    int? batchTarget,
    String? error,
    bool? errorIsConnectivityFailure,
    bool? isOfflineMode,
    bool clearError = false,
    List<int>? catalogIds,
    int? catalogCursor,
  }) {
    return PokemonListState(
      items: items ?? this.items,
      isLoadingIds: isLoadingIds ?? this.isLoadingIds,
      isLoadingSummaries: isLoadingSummaries ?? this.isLoadingSummaries,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextOffset: nextOffset ?? this.nextOffset,
      lockedItemCount: lockedItemCount ?? this.lockedItemCount,
      batchTarget: batchTarget ?? this.batchTarget,
      error: clearError ? null : (error ?? this.error),
      errorIsConnectivityFailure:
          !clearError &&
          (errorIsConnectivityFailure ?? this.errorIsConnectivityFailure),
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      catalogIds: catalogIds ?? this.catalogIds,
      catalogCursor: catalogCursor ?? this.catalogCursor,
    );
  }
}

class PokemonListNotifier extends Notifier<PokemonListState> {
  PokemonRepository get _repository => ref.read(pokemonRepositoryProvider);
  ConnectivityService get _connectivity =>
      ref.read(connectivityServiceProvider);

  static const int _catalogBatchSize = 20;
  static const int _concurrency = pokeApiMaxConcurrentRequests;

  int _loadGeneration = 0;
  Set<PokemonType>? _weakToTypesCache;
  PokemonType? _weakToTypesFor;

  Set<PokemonFormCategory> get _formCategories =>
      ref.read(pokemonFiltersProvider).formCategories;

  @override
  PokemonListState build() {
    ref
      ..listen<PokemonListFilters>(pokemonFiltersProvider, (previous, next) {
        if (previous == next) return;
        unawaited(reloadForFilters(next));
      })
      ..listen<String>(profileSettingsProvider.select((s) => s.appLanguage), (
        previous,
        next,
      ) {
        if (previous == null) return;
        // Reload when app language changes so localized names/flavor texts refresh.
        unawaited(loadInitial());
      })
      ..listen<AsyncValue<bool>>(connectivityStatusProvider, (previous, next) {
        final online = next.value;
        if (online != true) return;
        if (showingOfflineData) {
          unawaited(loadInitial());
        }
      });
    return const PokemonListState();
  }

  Future<void> loadInitial() async {
    if (state.isLoadingIds || state.isLoadingSummaries) return;

    await _connectivity.refresh();

    final generation = ++_loadGeneration;
    state = const PokemonListState(isLoadingIds: true);

    try {
      final filters = ref.read(pokemonFiltersProvider);
      if (filters.usesSearchOnlyMode) {
        await _loadSearchInitial(filters, generation);
      } else if (filters.usesCatalogMode) {
        await _loadCatalogInitial(filters, generation);
      } else {
        await _loadPaginatedInitial(generation);
      }
      if (generation != _loadGeneration) return;
      // ponytail: defer name-index warm so first paint only pays for the list.
      if (_connectivity.isOnline) {
        unawaited(_repository.warmPokemonNameIndex().catchError((Object _) {}));
      }
    } on Object catch (error) {
      if (generation != _loadGeneration) return;
      final connectivityFailure = isConnectivityFailure(error);
      final l10n = lookupAppLocalizations(
        ref.read(appLocaleProvider).materialLocale,
      );
      state = PokemonListState(
        error: friendlyErrorMessage(l10n, error),
        errorIsConnectivityFailure: connectivityFailure,
        isOfflineMode: connectivityFailure,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore ||
        state.isLoadingSummaries ||
        state.isLoadingIds ||
        !state.hasMore) {
      return;
    }

    await _connectivity.refresh();

    final generation = _loadGeneration;
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final filters = ref.read(pokemonFiltersProvider);
      if (filters.usesSearchOnlyMode) {
        await _loadSearchMore(generation);
      } else if (filters.usesCatalogMode) {
        await _loadCatalogMore(filters, generation);
      } else {
        await _loadPaginatedMore(generation);
      }
    } on Object catch (error) {
      if (generation != _loadGeneration) return;
      final connectivityFailure = isConnectivityFailure(error);
      final l10n = lookupAppLocalizations(
        ref.read(appLocaleProvider).materialLocale,
      );
      state = state.copyWith(
        isLoadingMore: false,
        error: friendlyErrorMessage(l10n, error),
        errorIsConnectivityFailure: connectivityFailure,
        isOfflineMode: connectivityFailure,
      );
    }
  }

  Future<void> reloadForFilters(PokemonListFilters filters) async {
    _weakToTypesCache = null;
    _weakToTypesFor = null;
    _loadGeneration++;
    state = const PokemonListState();
    await loadInitial();
  }

  Future<void> _loadPaginatedInitial(int generation) async {
    final slice = await _repository.getPokemonListSlice(
      offset: 0,
    );

    if (generation != _loadGeneration) return;

    final nameById = await _nameByIdMap();
    final ids = _filterIdsByForm(slice.ids, nameById);

    await _loadBatchProgressive(
      ids: ids,
      generation: generation,
      lockedItems: const [],
      hasMore: slice.hasMore,
      nextOffset: slice.nextOffset,
      filters: null,
      weakToTypes: null,
      catalogIds: const [],
      catalogCursor: 0,
      isOfflineMode: slice.fromCache && !_connectivity.isOnline,
    );
  }

  Future<void> _loadPaginatedMore(int generation) async {
    final slice = await _repository.getPokemonListSlice(
      offset: state.nextOffset,
    );

    if (generation != _loadGeneration) return;

    final nameById = await _nameByIdMap();
    final ids = _filterIdsByForm(slice.ids, nameById);

    await _loadBatchProgressive(
      ids: ids,
      generation: generation,
      lockedItems: state.items,
      hasMore: slice.hasMore,
      nextOffset: slice.nextOffset,
      filters: null,
      weakToTypes: null,
      catalogIds: state.catalogIds,
      catalogCursor: state.catalogCursor,
      isOfflineMode:
          (slice.fromCache || state.isOfflineMode) && !_connectivity.isOnline,
    );
  }

  Future<void> _loadSearchInitial(
    PokemonListFilters filters,
    int generation,
  ) async {
    final sortedIds = await _resolveSearchOnlyIds(filters);

    if (generation != _loadGeneration) return;

    if (sortedIds.isEmpty) {
      state = const PokemonListState(hasMore: false);
      return;
    }

    final batch = sortedIds.take(_catalogBatchSize).toList();

    await _loadBatchProgressive(
      ids: batch,
      generation: generation,
      lockedItems: const [],
      hasMore: sortedIds.length > batch.length,
      nextOffset: 0,
      filters: null,
      weakToTypes: null,
      catalogIds: sortedIds,
      catalogCursor: batch.length,
    );
  }

  Future<void> _loadSearchMore(int generation) async {
    final remaining = state.catalogIds.skip(state.catalogCursor).toList();
    final batch = remaining.take(_catalogBatchSize).toList();

    if (batch.isEmpty) {
      state = state.copyWith(isLoadingMore: false, hasMore: false);
      return;
    }

    await _loadBatchProgressive(
      ids: batch,
      generation: generation,
      lockedItems: state.items,
      hasMore: state.catalogCursor + batch.length < state.catalogIds.length,
      nextOffset: state.nextOffset,
      filters: null,
      weakToTypes: null,
      catalogIds: state.catalogIds,
      catalogCursor: state.catalogCursor + batch.length,
    );
  }

  Future<void> _loadCatalogInitial(
    PokemonListFilters filters,
    int generation,
  ) async {
    final catalogIndex = await _loadCatalogIndexOrNull();
    if (!ref.mounted || generation != _loadGeneration) return;
    final hasCatalog = catalogIndex != null && !catalogIndex.isEmpty;
    final weakToTypes = hasCatalog ? null : await _resolveWeakToTypes(filters);
    if (!ref.mounted || generation != _loadGeneration) return;
    final sortedIds = await _resolveCandidateIds(
      filters,
      catalogIndex: catalogIndex,
    );

    if (!ref.mounted || generation != _loadGeneration) return;

    if (sortedIds.isEmpty) {
      state = const PokemonListState(hasMore: false);
      return;
    }

    final batch = sortedIds.take(_catalogBatchSize).toList();

    await _loadBatchProgressive(
      ids: batch,
      generation: generation,
      lockedItems: const [],
      hasMore: sortedIds.length > batch.length,
      nextOffset: 0,
      filters: hasCatalog ? null : filters,
      weakToTypes: weakToTypes,
      catalogIds: sortedIds,
      catalogCursor: batch.length,
      skipFormFilter: hasCatalog,
    );
  }

  Future<void> _loadCatalogMore(
    PokemonListFilters filters,
    int generation,
  ) async {
    final catalogIndex = await _loadCatalogIndexOrNull();
    if (!ref.mounted || generation != _loadGeneration) return;
    final hasCatalog = catalogIndex != null && !catalogIndex.isEmpty;
    final weakToTypes = hasCatalog ? null : await _resolveWeakToTypes(filters);
    if (!ref.mounted || generation != _loadGeneration) return;
    final remaining = state.catalogIds.skip(state.catalogCursor).toList();
    final batch = remaining.take(_catalogBatchSize).toList();

    if (batch.isEmpty) {
      state = state.copyWith(isLoadingMore: false, hasMore: false);
      return;
    }

    await _loadBatchProgressive(
      ids: batch,
      generation: generation,
      lockedItems: state.items,
      hasMore: state.catalogCursor + batch.length < state.catalogIds.length,
      nextOffset: state.nextOffset,
      filters: hasCatalog ? null : filters,
      weakToTypes: weakToTypes,
      catalogIds: state.catalogIds,
      catalogCursor: state.catalogCursor + batch.length,
      skipFormFilter: hasCatalog,
    );
  }

  Future<void> _loadBatchProgressive({
    required List<int> ids,
    required int generation,
    required List<PokemonSummary> lockedItems,
    required bool hasMore,
    required int nextOffset,
    required PokemonListFilters? filters,
    required Set<PokemonType>? weakToTypes,
    required List<int> catalogIds,
    required int catalogCursor,
    bool isOfflineMode = false,
    bool skipFormFilter = false,
  }) async {
    if (ids.isEmpty) {
      state = PokemonListState(
        items: lockedItems,
        hasMore: hasMore,
        nextOffset: nextOffset,
        catalogIds: catalogIds,
        catalogCursor: catalogCursor,
        isOfflineMode: isOfflineMode,
      );
      return;
    }

    state = PokemonListState(
      items: lockedItems,
      isLoadingSummaries: true,
      hasMore: hasMore,
      nextOffset: nextOffset,
      lockedItemCount: lockedItems.length,
      batchTarget: ids.length,
      catalogIds: catalogIds,
      catalogCursor: catalogCursor,
      isOfflineMode: isOfflineMode,
    );

    final processed = <int, PokemonSummary?>{};
    var nextIndex = 0;
    var visibleInBatch = 0;

    void publishNow() {
      if (generation != _loadGeneration) return;

      final batchVisible = _visibleFromBatch(
        ids: ids,
        processed: processed,
        filters: filters,
        weakToTypes: weakToTypes,
      );

      final processedCount = ids.where(processed.containsKey).length;
      final batchComplete = processedCount >= ids.length;

      if (!batchComplete &&
          batchVisible.length == visibleInBatch &&
          state.isLoadingSummaries) {
        return;
      }

      visibleInBatch = batchVisible.length;
      state = PokemonListState(
        items: [...lockedItems, ...batchVisible],
        isLoadingSummaries: !batchComplete,
        hasMore: hasMore,
        nextOffset: nextOffset,
        lockedItemCount: lockedItems.length,
        batchTarget: ids.length,
        catalogIds: catalogIds,
        catalogCursor: catalogCursor,
        isOfflineMode: isOfflineMode,
      );
    }

    void publish() => publishNow();

    Future<void> worker() async {
      while (true) {
        final index = nextIndex++;
        if (index >= ids.length) return;

        final id = ids[index];
        try {
          final summary = await _repository.getSummaryById(id);
          if ((!skipFormFilter &&
                  !PokemonFormVisibility.matchesListFormFilterSummary(
                    summary: summary,
                    formCategories: _formCategories,
                  )) ||
              (filters != null &&
                  !PokemonListFilterUtils.apply(
                    items: [summary],
                    filters: filters,
                    weakToTypes: weakToTypes,
                  ).contains(summary))) {
            processed[id] = null;
          } else {
            processed[id] = summary;
          }
        } on Object catch (_) {
          processed[id] = null;
        }

        publish();
      }
    }

    await Future.wait(List.generate(_concurrency, (_) => worker()));

    if (generation != _loadGeneration) return;

    publishNow();

    final batchVisible = _visibleFromBatch(
      ids: ids,
      processed: processed,
      filters: filters,
      weakToTypes: weakToTypes,
    );

    state = PokemonListState(
      items: [...lockedItems, ...batchVisible],
      hasMore: hasMore,
      nextOffset: nextOffset,
      catalogIds: catalogIds,
      catalogCursor: catalogCursor,
      isOfflineMode: isOfflineMode,
    );
  }

  List<PokemonSummary> _visibleFromBatch({
    required List<int> ids,
    required Map<int, PokemonSummary?> processed,
    required PokemonListFilters? filters,
    required Set<PokemonType>? weakToTypes,
  }) {
    final visible = <PokemonSummary>[];
    for (final id in ids) {
      if (!processed.containsKey(id)) break;
      final summary = processed[id];
      if (summary != null) visible.add(summary);
    }
    return visible;
  }

  Future<PokedexCatalogIndex?> _loadCatalogIndexOrNull() async {
    if (!ref.mounted) return null;
    try {
      return await ref.read(pokedexCatalogIndexProvider.future);
    } on Object catch (_) {
      return null;
    }
  }

  Future<List<int>> _resolveSearchOnlyIds(PokemonListFilters filters) async {
    final catalogIndex = await _loadCatalogIndexOrNull();
    final numericQuery = PokemonSearchMatcher.parseNumericQuery(
      filters.searchQuery,
    );

    if (catalogIndex != null && !catalogIndex.isEmpty) {
      final indexedRefs = await _repository.getIndexedPokemonRefs();
      final localizedById = {
        for (final r in indexedRefs)
          if (r.name.isNotEmpty) r.id: r.name,
      };
      final candidates = catalogIndex.entries
          .where(
            (e) => PokemonFormVisibility.matchesListFormFilter(
              apiName: e.slug,
              formCategories: _formCategories,
              isDefault: e.isDefault,
              isMega: e.isMega,
            ),
          )
          .map(
            (e) => PokemonSearchCandidate(
              pokemonId: e.id,
              slug: e.slug,
              localizedName: localizedById[e.id] ?? '',
            ),
          )
          .toList(growable: false);

      final matches = PokemonSearchMatcher.match(
        candidates: candidates,
        query: filters.searchQuery,
      );
      if (filters.sort == PokemonSortOption.numberAsc) {
        return matches.map((c) => c.pokemonId).toList(growable: false);
      }
      final nameById = {for (final c in matches) c.pokemonId: c.displayName};
      return _sortIds(
        matches.map((c) => c.pokemonId).toList(growable: false),
        filters.sort,
        nameById,
        catalogIndex: catalogIndex,
      );
    }

    final refs = await _repository.searchPokemonRefsByName(filters.searchQuery);
    final visibleRefs = refs
        .where(
          (ref) => PokemonFormVisibility.matchesListFormFilter(
            apiName: ref.name,
            formCategories: _formCategories,
          ),
        )
        .toList();
    if (numericQuery != null &&
        visibleRefs.every((r) => r.id != numericQuery)) {
      visibleRefs.insert(0, PokemonRef(id: numericQuery, name: '#$numericQuery'));
    }
    final nameById = {for (final ref in visibleRefs) ref.id: ref.name};
    final ids = visibleRefs.map((ref) => ref.id).toList();
    return _sortIds(ids, filters.sort, nameById);
  }

  Future<Set<int>?> _resolveMoveAndItemAllowedIds(
    PokemonListFilters filters,
  ) async {
    if (filters.moveSlug == null && filters.itemSlug == null) {
      return null;
    }

    final repository = ref.read(referenceDexRepositoryProvider);
    Set<int>? allowed;

    if (filters.moveSlug != null) {
      final detail = await repository.getMoveDetail(filters.moveSlug!);
      if (!ref.mounted) return const <int>{};
      allowed = detail.learnedByPokemon.map((p) => p.id).toSet();
    }

    if (filters.itemSlug != null) {
      final detail = await repository.getItemDetail(filters.itemSlug!);
      if (!ref.mounted) return const <int>{};
      final heldIds = detail.heldByPokemon.map((p) => p.id).toSet();
      allowed = allowed == null ? heldIds : allowed.intersection(heldIds);
    }

    return allowed;
  }

  Future<List<int>> _resolveCandidateIds(
    PokemonListFilters filters, {
    PokedexCatalogIndex? catalogIndex,
  }) async {
    final allowedIds = await _resolveMoveAndItemAllowedIds(filters);
    if (!ref.mounted) return const [];
    if (allowedIds != null && allowedIds.isEmpty) return const [];

    if (catalogIndex != null && !catalogIndex.isEmpty) {
      var entries = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: filters.toCatalogQuery(),
      );

      if (allowedIds != null) {
        entries = entries
            .where((e) => allowedIds.contains(e.id))
            .toList(growable: false);
      }

      final localizedById = <int, String>{};
      if (filters.hasSearch) {
        final indexedRefs = await _repository.getIndexedPokemonRefs();
        for (final r in indexedRefs) {
          if (r.name.isNotEmpty) {
            localizedById[r.id] = r.name;
          }
        }
        final candidates = entries
            .map(
              (e) => PokemonSearchCandidate(
                pokemonId: e.id,
                slug: e.slug,
                localizedName: localizedById[e.id] ?? '',
              ),
            )
            .toList(growable: false);
        final matchedIds = PokemonSearchMatcher.match(
          candidates: candidates,
          query: filters.searchQuery,
        ).map((c) => c.pokemonId).toList(growable: false);
        final byId = {for (final e in entries) e.id: e};
        entries = [for (final id in matchedIds) ?byId[id]];
      }

      final nameById = {
        for (final e in entries) e.id: localizedById[e.id] ?? e.slug,
      };
      return _sortIds(
        entries.map((e) => e.id).toList(growable: false),
        filters.sort,
        nameById,
        catalogIndex: catalogIndex,
      );
    }

    final allRefs = await _repository.getAllPokemonRefs();
    final nameById = {for (final ref in allRefs) ref.id: ref.name};

    List<int> ids;
    if (filters.generationId != null) {
      ids = await _repository.getPokemonIdsForGeneration(filters.generationId!);
    } else if (filters.typeFilter != null) {
      ids = await _repository.getPokemonIdsForTypes([filters.typeFilter!]);
    } else {
      ids = allRefs.map((ref) => ref.id).toList();
    }

    if (allowedIds != null) {
      ids = ids.where(allowedIds.contains).toList();
    }

    if (filters.hasSearch) {
      final searchRefs = await _repository.searchPokemonRefsByName(
        filters.searchQuery,
      );
      final matchingIds = searchRefs.map((ref) => ref.id).toSet();
      ids = ids.where(matchingIds.contains).toList();
    }

    return _sortIds(_filterIdsByForm(ids, nameById), filters.sort, nameById);
  }

  Future<Map<int, String>> _nameByIdMap() async {
    final refs = await _repository.getAllPokemonRefs();
    return {for (final ref in refs) ref.id: ref.name};
  }

  List<int> _filterIdsByForm(List<int> ids, Map<int, String> nameById) {
    final categories = _formCategories;
    return ids
        .where(
          (id) => PokemonFormVisibility.matchesListFormFilter(
            apiName: nameById[id] ?? '',
            formCategories: categories,
          ),
        )
        .toList();
  }

  List<int> _sortIds(
    List<int> ids,
    PokemonSortOption sort,
    Map<int, String> nameById, {
    PokedexCatalogIndex? catalogIndex,
  }) {
    final statKey = sort.statSortKey;
    if (statKey != null && catalogIndex != null && !catalogIndex.isEmpty) {
      return PokedexStatSorter.sortIdsByStat(
        ids: ids,
        sortKey: statKey,
        index: catalogIndex,
      );
    }

    final sorted = List<int>.from(ids);
    switch (sort) {
      case PokemonSortOption.numberAsc:
        sorted.sort();
      case PokemonSortOption.numberDesc:
        sorted.sort((a, b) => b.compareTo(a));
      case PokemonSortOption.nameAsc:
        sorted.sort((a, b) => (nameById[a] ?? '').compareTo(nameById[b] ?? ''));
      case PokemonSortOption.nameDesc:
        sorted.sort((a, b) => (nameById[b] ?? '').compareTo(nameById[a] ?? ''));
      case PokemonSortOption.bstDesc:
      case PokemonSortOption.bstAsc:
      case PokemonSortOption.hpDesc:
      case PokemonSortOption.attackDesc:
      case PokemonSortOption.defenseDesc:
      case PokemonSortOption.spAtkDesc:
      case PokemonSortOption.spDefDesc:
      case PokemonSortOption.speedDesc:
        sorted.sort();
    }
    return sorted;
  }

  bool get showingOfflineData => state.isOfflineMode;

  Future<Set<PokemonType>?> _resolveWeakToTypes(
    PokemonListFilters filters,
  ) async {
    if (filters.weakness == null) return null;

    if (_weakToTypesFor == filters.weakness && _weakToTypesCache != null) {
      return _weakToTypesCache;
    }

    _weakToTypesFor = filters.weakness;
    return _weakToTypesCache = await _repository.getTypesWeakTo(
      filters.weakness!,
    );
  }
}

final pokemonListProvider =
    NotifierProvider<PokemonListNotifier, PokemonListState>(
      PokemonListNotifier.new,
    );
