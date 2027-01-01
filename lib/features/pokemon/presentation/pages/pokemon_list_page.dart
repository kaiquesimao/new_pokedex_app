import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/pokemon_filters_l10n.dart';
import 'package:pokedex_app/core/locale/pokemon_type_l10n.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/widgets/login_required_bottom_sheet.dart';
import 'package:pokedex_app/features/favorites/presentation/favorite_toggle.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:pokedex_app/features/offline_pack/presentation/widgets/offline_pack_banner.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_filter_sheets.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/providers/pokemon_discovery_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/widgets/pokemon_discovery_section.dart';
import 'package:pokedex_app/features/recent_pokemon/presentation/widgets/recent_pokemon_strip.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_autocomplete_search_bar.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_card.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_skeleton.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_skeleton.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const PokemonListPage({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends ConsumerState<PokemonListPage> {
  final _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  double _headerHeight = 120;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final state = ref.read(pokemonListProvider);
      if (state.items.isEmpty &&
          !state.isLoadingIds &&
          !state.isLoadingSummaries) {
        unawaited(ref.read(pokemonListProvider.notifier).loadInitial());
      }
      _measureHeader();
    });
  }

  void _measureHeader() {
    final box = _headerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final height = box.size.height;
    if ((height - _headerHeight).abs() > 0.5 && mounted) {
      setState(() => _headerHeight = height);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      unawaited(ref.read(pokemonListProvider.notifier).loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pokemonListProvider);
    final filters = ref.watch(pokemonFiltersProvider);
    final favorites = ref.watch(favoritesProvider);
    final l10n = AppLocalizations.of(context);

    final bottomInset = AppBottomNavBar.overlayHeight(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeader());

    return Scaffold(
      body: SafePageBody(
        bottom: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: _buildBody(
                l10n,
                state,
                favorites,
                filters: filters,
                topPadding: _headerHeight,
                bottomPadding: bottomInset,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _PokemonListHeader(
                key: _headerKey,
                filters: filters,
                l10n: l10n,
                onGenerationClear: () => ref
                    .read(pokemonFiltersProvider.notifier)
                    .setGeneration(null),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    PokemonListState state,
    Set<int> favorites, {
    required PokemonListFilters filters,
    required double topPadding,
    required double bottomPadding,
  }) {
    final edgePadding = EdgeInsets.fromLTRB(16, topPadding, 16, bottomPadding);

    if (state.showFullSkeleton) {
      // PokemonListSkeleton already applies content inset of 16; keep only
      // header / bottom-nav overlays to avoid double horizontal padding.
      return Padding(
        padding: EdgeInsets.only(top: topPadding, bottom: bottomPadding),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: RecentPokemonStrip(),
            ),
            Expanded(
              child: PokemonListSkeleton(),
            ),
          ],
        ),
      );
    }

    if (state.error != null &&
        state.items.isEmpty &&
        !state.isLoadingSummaries &&
        !state.isLoadingIds) {
      return Padding(
        padding: edgePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RecentPokemonStrip(),
            Expanded(
              child: OfflineEmptyState(
                message: state.error!,
                isConnectivityFailure: state.errorIsConnectivityFailure,
                onRetry: () =>
                    ref.read(pokemonListProvider.notifier).loadInitial(),
              ),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty &&
        !state.isLoadingSummaries &&
        !state.isLoadingIds) {
      return Padding(
        padding: edgePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RecentPokemonStrip(),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search_off, size: 48),
                    const SizedBox(height: 12),
                    Text(l10n.filterNoPokemonFound),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final skeletonCount =
        state.items.isNotEmpty &&
            (state.isLoadingSummaries || state.isLoadingMore)
        ? 2
        : 0;

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(pokemonOfTheDayPickProvider.notifier).refreshIfDayChanged();
        ref.invalidate(pokemonOfTheDaySummaryProvider);
        await ref.read(pokemonListProvider.notifier).loadInitial();
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, topPadding, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReferenceDexQuickChips(
                    labels: ReferenceDexLabels(
                      movesTitle: l10n.referenceDexMovesTitle,
                      itemsTitle: l10n.referenceDexItemsTitle,
                      abilitiesTitle: l10n.referenceDexAbilitiesTitle,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OfflinePackBanner(
                    labels: OfflinePackBannerLabels(
                      prompt: l10n.offlinePackBannerPrompt,
                      downloadingTemplate: l10n
                          .offlinePackBannerDownloading(0)
                          .replaceAll('0%', '{percent}%'),
                      downloadButton: l10n.offlinePackDownloadLabel,
                      dismissSemantics: l10n.offlinePackBannerDismissSemantics,
                    ),
                  ),
                  const HomeTutorialTarget(
                    step: HomeTutorialStepId.discovery,
                    child: PokemonDiscoverySection(),
                  ),
                  const RecentPokemonStrip(),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
            sliver: SliverList.separated(
              itemCount: state.items.length + skeletonCount,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  return const PokemonListRowSkeleton();
                }

                final pokemon = state.items[index];
                final spriteUrl = filters.showShiny
                    ? (pokemon.shinySpriteUrl ?? pokemon.spriteUrl)
                    : pokemon.spriteUrl;
                return PokemonListRowCard(
                  number: pokemon.id,
                  name: pokemon.displayName,
                  types: pokemon.types,
                  spriteUrl: spriteUrl,
                  isFavorite: favorites.contains(pokemon.id),
                  heroShellTabIndex: 0,
                  onTap: () => openPokemonDetail(
                    context,
                    PokemonDetailPreview(
                      id: pokemon.id,
                      displayName: pokemon.displayName,
                      spriteUrl: spriteUrl,
                      types: pokemon.types,
                    ),
                  ),
                  onFavoriteTap: () => _toggleFavorite(context, pokemon.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _toggleFavorite(BuildContext context, int pokemonId) {
    if (!ref.read(authProvider).isAuthenticated) {
      unawaited(showLoginRequiredBottomSheet(context));
      return;
    }

    toggleAuthenticatedFavorite(ref, pokemonId: pokemonId, context: context);
  }
}

class const _PokemonListHeader({
  required final PokemonListFilters filters,
  required final AppLocalizations l10n,
  required final VoidCallback onGenerationClear,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogIndex = ref.watch(pokedexCatalogIndexProvider).value;
    final suggestionCandidates = catalogIndex == null
        ? const <PokemonSearchCandidate>[]
        : catalogIndex.entries
              .map(
                (entry) => PokemonSearchCandidate(
                  pokemonId: entry.id,
                  slug: entry.slug,
                  spriteUrl: PokemonSpriteUrls.homeSpriteForId(entry.id),
                ),
              )
              .toList(growable: false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HomeTutorialTarget(
          step: HomeTutorialStepId.searchAndFilters,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: PokemonAutocompleteSearchBar(
                  initialValue: filters.searchQuery,
                  suggestionsSource: suggestionCandidates,
                  onChanged: ref
                      .read(pokemonFiltersProvider.notifier)
                      .setSearch,
                  onSuggestionSelected: (candidate) {
                    final entry = catalogIndex?.byId(candidate.pokemonId);
                    openPokemonDetail(
                      context,
                      PokemonDetailPreview(
                        id: candidate.pokemonId,
                        displayName: candidate.displayName,
                        spriteUrl: candidate.spriteUrl,
                        types: entry?.types ?? const [],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  // Badges on filter pills overhang the chip top edge; avoid
                  // clipping them (default is Clip.hardEdge).
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      _TypeFilterChip(
                        typeFilter: filters.typeFilter,
                        secondaryTypeFilter: filters.secondaryTypeFilter,
                        onTap: () => showPokemonTypeSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        label: l10n.filterFormsLabel,
                        icon: Icons.auto_awesome_outlined,
                        badgeCount: _formsFilterCount(filters),
                        onTap: () => showPokemonFormsSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _SortFilterChip(
                        sort: filters.sort,
                        onTap: () => showPokemonSortSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        label: l10n.filterGenerationLabel,
                        icon: Icons.layers_outlined,
                        onTap: () => showPokemonGenerationSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        label: l10n.filterAdvancedLabel,
                        icon: Icons.tune,
                        badgeCount: _advancedFilterCount(filters),
                        onTap: () => showPokemonFilterSheet(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (filters.generationId != null)
          _ActiveFilterChip(
            label: _generationLabel(l10n, filters.generationId!),
            onClear: onGenerationClear,
          ),
        if (filters.eggGroup != null)
          _ActiveFilterChip(
            label: PokedexCatalogFilterEngine.formatSlugLabel(
              filters.eggGroup!,
            ),
            onClear: () =>
                ref.read(pokemonFiltersProvider.notifier).setEggGroup(null),
          ),
        if (filters.abilitySlug != null)
          _ActiveFilterChip(
            label: PokedexCatalogFilterEngine.formatSlugLabel(
              filters.abilitySlug!,
            ),
            onClear: () =>
                ref.read(pokemonFiltersProvider.notifier).setAbilitySlug(null),
          ),
        for (final special in filters.specialCategories)
          _ActiveFilterChip(
            label: special.label(l10n),
            onClear: () => ref
                .read(pokemonFiltersProvider.notifier)
                .toggleSpecialCategory(special),
          ),
        for (final category in filters.formCategories)
          _ActiveFilterChip(
            label: category.label(l10n),
            onClear: () => ref
                .read(pokemonFiltersProvider.notifier)
                .clearFormCategory(category),
          ),
        if (filters.showShiny)
          _ActiveFilterChip(
            label: l10n.filterShowShinyLabel,
            onClear: () => ref
                .read(pokemonFiltersProvider.notifier)
                .setShowShiny(value: false),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  int _formsFilterCount(PokemonListFilters filters) {
    var count = filters.formCategories.length;
    if (filters.showShiny) count++;
    return count;
  }

  int _advancedFilterCount(PokemonListFilters filters) {
    var count = 0;
    if (filters.weakness != null) count++;
    if (filters.heightBucket != null) count++;
    if (filters.weightBucket != null) count++;
    if (filters.eggGroup != null) count++;
    if (filters.abilitySlug != null) count++;
    return count + filters.specialCategories.length;
  }

  String _generationLabel(AppLocalizations l10n, int id) {
    if (kPokemonGenerationIds.contains(id)) {
      return l10n.generationPickerLabel(id);
    }
    return l10n.generationFallbackLabel(id);
  }
}

class const _TypeFilterChip({
  required final PokemonType? typeFilter,
  required final VoidCallback onTap,
  final PokemonType? secondaryTypeFilter,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = switch ((typeFilter, secondaryTypeFilter)) {
      (final PokemonType primary, final PokemonType secondary) =>
        '${primary.label(l10n)} / ${secondary.label(l10n)}',
      (final PokemonType primary, null) => primary.label(l10n),
      (null, final PokemonType secondary) => secondary.label(l10n),
      (null, null) => l10n.filterTypeLabel,
    };
    final activeType = typeFilter ?? secondaryTypeFilter;
    final color = activeType != null
        ? PokemonTypeColors.forType(activeType, isDark: isDark)
        : AppColorsLight.sortPillDark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: activeType != null ? color : AppColorsLight.sortPillDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _SortFilterChip({
  required final PokemonSortOption sort,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColorsLight.sortPillDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                sort.label(l10n),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _FilterPillChip({
  required final String label,
  required final IconData icon,
  required final VoidCallback onTap,
  final int badgeCount = 0,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final chip = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColorsLight.sortPillDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (badgeCount <= 0) return chip;

    return Badge(label: Text('$badgeCount'), child: chip);
  }
}

class const _ActiveFilterChip({
  required final String label,
  required final VoidCallback onClear,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: InputChip(label: Text(label), onDeleted: onClear),
      ),
    );
  }
}
