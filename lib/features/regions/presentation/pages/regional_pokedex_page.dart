import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/constants/region_labels.dart';
import 'package:pokedex_app/core/locale/pokemon_filters_l10n.dart';
import 'package:pokedex_app/core/locale/pokemon_type_l10n.dart';
import 'package:pokedex_app/core/router/navigation_helpers.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/regions/domain/utils/regional_pokemon_filter_utils.dart';
import 'package:pokedex_app/features/regions/presentation/providers/regional_pokedex_filters_provider.dart';
import 'package:pokedex_app/features/regions/presentation/providers/regional_pokedex_provider.dart';
import 'package:pokedex_app/features/regions/presentation/widgets/regional_filter_sheets.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_autocomplete_search_bar.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_card.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_skeleton.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_skeleton.dart';
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const RegionalPokedexPage({required final String regionName, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(regionalPokedexProvider(regionName));
    final filters = ref.watch(regionalPokedexFiltersProvider(regionName));
    final title = RegionLabels.label(regionName);

    return ResponsiveContentFrame(
      expandHeight: true,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => popOrGoHome(context),
          ),
          title: Text(title),
        ),
        body: SafePageBody.belowAppBar(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: PokemonAutocompleteSearchBar(
                  initialValue: filters.searchQuery,
                  showRegionalNumber: true,
                  suggestionsSource: state.items
                      .map(
                        (entry) => PokemonSearchCandidate(
                          pokemonId: entry.pokemonId,
                          slug: entry.name,
                          localizedName: entry.displayName,
                          regionalNumber: entry.regionalNumber,
                          spriteUrl: entry.spriteUrl,
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (query) => ref
                      .read(regionalPokedexFiltersProvider(regionName).notifier)
                      .update(
                        (current) => current.copyWith(searchQuery: query),
                      ),
                  onSuggestionSelected: (candidate) {
                    final match = state.items
                        .where((e) => e.pokemonId == candidate.pokemonId)
                        .firstOrNull;
                    openPokemonDetail(
                      context,
                      PokemonDetailPreview(
                        id: candidate.pokemonId,
                        displayName: candidate.displayName,
                        spriteUrl: candidate.spriteUrl,
                        types: match?.types ?? const [],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    _TypeFilterChip(
                      typeFilter: filters.typeFilter,
                      onTap: () => showRegionalTypeSheet(context, regionName),
                    ),
                    const SizedBox(width: 8),
                    _SortFilterChip(
                      sort: filters.sort,
                      onTap: () => showRegionalSortSheet(context, regionName),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody(context, ref, state, filters)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    RegionalPokedexState state,
    PokemonListFilters filters,
  ) {
    final l10n = AppLocalizations.of(context);
    if (state.showFullSkeleton) {
      return const PokemonListSkeleton();
    }

    if (state.error != null && state.items.isEmpty) {
      return OfflineEmptyState(
        message: state.error!,
        isConnectivityFailure: state.errorIsConnectivityFailure,
        onRetry: () => ref
            .read(regionalPokedexProvider(regionName).notifier)
            .load(regionName),
      );
    }

    final filtered = RegionalPokemonFilterUtils.apply(
      items: state.items,
      filters: filters,
      catalogIndex: ref.watch(pokedexCatalogIndexProvider).value,
    );

    if (filtered.isEmpty && !state.isLoadingSummaries) {
      return Center(child: Text(l10n.filterNoPokemonFound));
    }

    final skeletonCount = state.items.isNotEmpty && state.isLoadingSummaries
        ? 2
        : 0;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: filtered.length + skeletonCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index >= filtered.length) {
          return const PokemonListRowSkeleton();
        }

        final entry = filtered[index];
        return PokemonListRowCard(
          number: entry.regionalNumber,
          name: entry.displayName,
          types: entry.types,
          spriteUrl: entry.spriteUrl,
          heroPokemonId: entry.pokemonId,
          useHero: true,
          onTap: () => openPokemonDetail(
            context,
            PokemonDetailPreview(
              id: entry.pokemonId,
              displayName: entry.displayName,
              spriteUrl: entry.spriteUrl,
              types: entry.types,
            ),
          ),
        );
      },
    );
  }
}

class const _TypeFilterChip({
  required final PokemonType? typeFilter,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = typeFilter?.label(l10n) ?? l10n.filterTypeLabel;
    final color = typeFilter != null
        ? PokemonTypeColors.forType(typeFilter!, isDark: isDark)
        : AppColorsLight.sortPillDark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: typeFilter != null ? color : AppColorsLight.sortPillDark,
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
