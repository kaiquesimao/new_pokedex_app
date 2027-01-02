import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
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
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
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

    final hasLocalizedReferenceChip =
        filters.abilitySlug != null ||
        filters.moveSlug != null ||
        filters.itemSlug != null;
    final targetLang = hasLocalizedReferenceChip
        ? ref.watch(appLocaleProvider).pokeApiCode
        : 'en';
    final cachedTranslations = hasLocalizedReferenceChip
        ? (ref
                  .watch(cachedTranslationsMapProvider(targetLang))
                  .asData
                  ?.value ??
              const <String, String>{})
        : const <String, String>{};

    Widget localizedSlugChipLabel(String slug) {
      return LocalizedReferenceText(
        fallbackName: PokedexCatalogFilterEngine.formatSlugLabel(slug),
        targetLang: targetLang,
        cachedTranslations: cachedTranslations,
        shimmerWidth: 80,
        shimmerHeight: 13,
      );
    }

    final activeChips = <Widget>[
      if (filters.generationId != null)
        _ActiveFilterChip(
          label: _generationLabel(l10n, filters.generationId!),
          onClear: onGenerationClear,
        ),
      if (filters.eggGroup != null)
        _ActiveFilterChip(
          label: eggGroupDisplayLabel(context, filters.eggGroup!),
          onClear: () =>
              ref.read(pokemonFiltersProvider.notifier).setEggGroup(null),
        ),
      if (filters.abilitySlug != null)
        _ActiveFilterChip(
          labelWidget: localizedSlugChipLabel(filters.abilitySlug!),
          onClear: () =>
              ref.read(pokemonFiltersProvider.notifier).setAbilitySlug(null),
        ),
      if (filters.moveSlug != null)
        _ActiveFilterChip(
          labelWidget: localizedSlugChipLabel(filters.moveSlug!),
          onClear: () =>
              ref.read(pokemonFiltersProvider.notifier).setMoveSlug(null),
        ),
      if (filters.itemSlug != null)
        _ActiveFilterChip(
          labelWidget: localizedSlugChipLabel(filters.itemSlug!),
          onClear: () =>
              ref.read(pokemonFiltersProvider.notifier).setItemSlug(null),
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
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeTutorialTarget(
          step: HomeTutorialStepId.searchAndFilters,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: PokemonAutocompleteSearchBar(
                  initialValue: filters.searchQuery,
                  showSuggestionsOverlay: false,
                  suggestionsSource: suggestionCandidates,
                  scopeTrailing: _SearchScopeButton(
                    onTap: () =>
                        _showSearchScopeSheet(context, filters.searchQuery),
                  ),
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
                        label: l10n.filterGenerationLabel,
                        icon: Icons.layers_outlined,
                        badgeCount: filters.generationId != null ? 1 : 0,
                        onTap: () => showPokemonGenerationSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        key: const Key('pokedex_category_filter_chip'),
                        label: l10n.filterCategoryChipLabel,
                        icon: Icons.stars_rounded,
                        badgeCount: filters.specialCategories.length,
                        onTap: () => showPokemonCategorySheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        label: l10n.filterFormsLabel,
                        icon: Icons.auto_awesome_outlined,
                        badgeCount: _formsFilterCount(filters),
                        onTap: () => showPokemonFormsSheet(context),
                      ),
                      const SizedBox(width: 8),
                      _FilterPillChip(
                        key: const Key('pokedex_advanced_filter_chip'),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (filters.hasStructuralFilters || filters.showShiny) ...[
                TextButton.icon(
                  key: const Key('pokedex_clear_filters_button'),
                  onPressed: () =>
                      ref.read(pokemonFiltersProvider.notifier).clearAll(),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                  ),
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                  label: Text(
                    l10n.filterClearButton,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
                const SizedBox(width: 8),
              ] else
                const SizedBox.shrink(),
              Flexible(
                child: _SortControl(
                  sort: filters.sort,
                  onTap: () => showPokemonSortSheet(context),
                ),
              ),
            ],
          ),
        ),
        if (activeChips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (var i = 0; i < activeChips.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    activeChips[i],
                  ],
                ],
              ),
            ),
          ),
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
    if (filters.moveSlug != null) count++;
    if (filters.itemSlug != null) count++;
    return count;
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

Future<void> _showSearchScopeSheet(
  BuildContext context,
  String currentQuery,
) {
  final l10n = AppLocalizations.of(context);
  final trimmed = currentQuery.trim();
  final queryParam = trimmed.isEmpty
      ? ''
      : '?q=${Uri.encodeQueryComponent(trimmed)}';

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colorScheme = theme.colorScheme;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Text(
                l10n.searchScopeTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _SearchScopeOptionTile(
              tileKey: const Key('pokedex_scope_option_pokemon'),
              icon: Icons.catching_pokemon,
              tint: colorScheme.primary,
              label: l10n.searchScopePokemon,
              subtitle: l10n.searchScopePokemonSubtitle,
              selected: true,
              onTap: () => Navigator.pop(sheetContext),
            ),
            _SearchScopeOptionTile(
              tileKey: const Key('pokedex_scope_option_moves'),
              icon: Icons.flash_on_rounded,
              tint: Colors.amber.shade700,
              label: l10n.referenceDexMovesTitle,
              subtitle: l10n.searchScopeMovesSubtitle,
              onTap: () {
                Navigator.pop(sheetContext);
                if (context.mounted) {
                  unawaited(context.push('/moves$queryParam'));
                }
              },
            ),
            _SearchScopeOptionTile(
              tileKey: const Key('pokedex_scope_option_items'),
              icon: Icons.backpack_outlined,
              tint: Colors.teal.shade600,
              label: l10n.referenceDexItemsTitle,
              subtitle: l10n.searchScopeItemsSubtitle,
              onTap: () {
                Navigator.pop(sheetContext);
                if (context.mounted) {
                  unawaited(context.push('/items$queryParam'));
                }
              },
            ),
            _SearchScopeOptionTile(
              tileKey: const Key('pokedex_scope_option_abilities'),
              icon: Icons.bolt_rounded,
              tint: Colors.deepPurple.shade400,
              label: l10n.referenceDexAbilitiesTitle,
              subtitle: l10n.searchScopeAbilitiesSubtitle,
              onTap: () {
                Navigator.pop(sheetContext);
                if (context.mounted) {
                  unawaited(context.push('/abilities$queryParam'));
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

class const _SearchScopeButton({
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final semanticLabel = '${l10n.searchScopeTitle} ${l10n.searchScopePokemon}';

    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        key: const Key('pokedex_search_scope_button'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.catching_pokemon,
                      size: 15,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.searchScopePokemon,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _SearchScopeOptionTile({
  required final Key tileKey,
  required final IconData icon,
  required final Color tint,
  required final String label,
  required final VoidCallback onTap,
  final String? subtitle,
  final bool selected = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      key: tileKey,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: tint, size: 22),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: selected
          ? Icon(Icons.check_rounded, color: colorScheme.primary)
          : Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
      onTap: onTap,
    );
  }
}

class const _SortControl({
  required final PokemonSortOption sort,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final prefix = '${l10n.filterSortPrefix} ';

    return Material(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: StadiumBorder(
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('pokedex_sort_control'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_vert_rounded,
                size: 17,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                prefix,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Flexible(
                child: Text(
                  sort.label(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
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
  super.key,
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
  required final VoidCallback onClear,
  final String? label,
  final Widget? labelWidget,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: labelWidget ?? Text(label ?? ''),
      onDeleted: onClear,
    );
  }
}
