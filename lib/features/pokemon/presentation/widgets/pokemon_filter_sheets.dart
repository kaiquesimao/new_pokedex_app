import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/pokemon_filters_l10n.dart';
import 'package:pokedex_app/core/locale/pokemon_type_l10n.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/ability_picker_sheet.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/all_types_chip.dart';
import 'package:pokedex_app/shared/widgets/bottom_sheet_header.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';
import 'package:pokedex_app/shared/widgets/sort_option_chip.dart';

/// Localized label for PokéAPI egg-group slugs backed by [AppLocalizations].
String eggGroupDisplayLabel(BuildContext context, String slug) {
  return localizeEggGroupSlug(slug, AppLocalizations.of(context));
}

Future<void> showPokemonTypeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonTypeSheet(),
  );
}

Future<void> showPokemonFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonFilterSheet(),
  );
}

Future<void> showPokemonSortSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonSortSheet(),
  );
}

Future<void> showPokemonGenerationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonGenerationSheet(),
  );
}

Future<void> showPokemonCategorySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonCategorySheet(),
  );
}

Future<void> showPokemonFormsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PokemonFormsSheet(),
  );
}

class const _PokemonTypeSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);

    final l10n = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Semantics(
          label: l10n.filterTypeSemantics,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              BottomSheetHeader(
                title: l10n.filterTypesTitle,
                onClear: () {
                  notifier.clearTypeFilters();
                  ref.read(appAnalyticsProvider).filterType();
                  Navigator.pop(context);
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  l10n.filterTypesUpToTwoHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AllTypesChip(
                      selected: filters.effectiveTypeFilters.isEmpty,
                      onTap: () {
                        notifier.clearTypeFilters();
                        ref.read(appAnalyticsProvider).filterType();
                        Navigator.pop(context);
                      },
                    ),
                    ...PokemonType.values.map((type) {
                      final selected = filters.effectiveTypeFilters.contains(
                        type,
                      );
                      return PokemonTypeChip(
                        type: type,
                        selected: selected,
                        onTap: () {
                          notifier.toggleTypeFilter(type);
                          final updated = ref.read(pokemonFiltersProvider);
                          ref
                              .read(appAnalyticsProvider)
                              .filterType(
                                typeName: updated.effectiveTypeFilters
                                    .map((t) => t.label(l10n))
                                    .join('/'),
                              );
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class const _PokemonFilterSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final catalogIndex = ref.watch(pokedexCatalogIndexProvider).value;
    final l10n = AppLocalizations.of(context);
    final eggGroups = catalogIndex?.eggGroups ?? const <String>[];
    final abilities = catalogIndex?.abilities ?? const <String>[];
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final cachedTranslations =
        ref.watch(cachedTranslationsMapProvider(targetLang)).asData?.value ??
        const <String, String>{};
    final movesAsync = ref.watch(
      referenceDexListProvider(ReferenceDexCategory.moves),
    );
    final itemsAsync = ref.watch(
      referenceDexListProvider(ReferenceDexCategory.items),
    );
    final moveSlugs =
        movesAsync.asData?.value
            .map((item) => item.slug)
            .toList(growable: false) ??
        const <String>[];
    final itemSlugs =
        itemsAsync.asData?.value
            .map((item) => item.slug)
            .toList(growable: false) ??
        const <String>[];
    final isPt = Localizations.localeOf(context).languageCode == 'pt';

    String localizedSlug(String slug) {
      final formatted = PokedexCatalogFilterEngine.formatSlugLabel(slug);
      return cachedTranslations[formatted] ?? formatted;
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            BottomSheetHeader(
              title: l10n.filterAdvancedTitle,
              onClear: () {
                notifier.clearAdvancedFilters();
                Navigator.pop(context);
              },
            ),
            if (abilities.isNotEmpty) ...[
              _SectionTitle(title: l10n.filterAbilityTitle),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  leading: const Icon(Icons.bolt_rounded),
                  title: Text(
                    filters.abilitySlug != null
                        ? localizedSlug(filters.abilitySlug!)
                        : l10n.filterAbilityAny,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showAbilityPickerSheet(
                    context,
                    abilities: abilities,
                    selectedAbility: filters.abilitySlug,
                    localizedNames: cachedTranslations,
                    labels: AbilityPickerLabels(
                      title: l10n.filterAbilityTitle,
                      searchHint: l10n.filterAbilitySearchHint,
                      clearLabel: l10n.filterClearButton,
                      emptyMessage: l10n.filterAbilityEmpty,
                    ),
                    onSelected: notifier.setAbilitySlug,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _SectionTitle(title: isPt ? 'Golpe' : 'Move'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListTile(
                key: const Key('filter_move_tile'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                leading: const Icon(Icons.flash_on_rounded),
                title: Text(
                  filters.moveSlug != null
                      ? localizedSlug(filters.moveSlug!)
                      : (isPt ? 'Qualquer golpe' : 'Any move'),
                ),
                trailing: movesAsync.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => showAbilityPickerSheet(
                  context,
                  abilities: moveSlugs,
                  selectedAbility: filters.moveSlug,
                  localizedNames: cachedTranslations,
                  labels: AbilityPickerLabels(
                    title: isPt ? 'Golpe' : 'Move',
                    searchHint: isPt ? 'Buscar golpe...' : 'Search move...',
                    clearLabel: l10n.filterClearButton,
                    emptyMessage: isPt
                        ? 'Nenhum golpe encontrado'
                        : 'No moves found',
                  ),
                  onSelected: notifier.setMoveSlug,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _SectionTitle(title: 'Item'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListTile(
                key: const Key('filter_item_tile'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                leading: const Icon(Icons.backpack_outlined),
                title: Text(
                  filters.itemSlug != null
                      ? localizedSlug(filters.itemSlug!)
                      : (isPt ? 'Qualquer item' : 'Any item'),
                ),
                trailing: itemsAsync.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => showAbilityPickerSheet(
                  context,
                  abilities: itemSlugs,
                  selectedAbility: filters.itemSlug,
                  localizedNames: cachedTranslations,
                  labels: AbilityPickerLabels(
                    title: 'Item',
                    searchHint: isPt ? 'Buscar item...' : 'Search item...',
                    clearLabel: l10n.filterClearButton,
                    emptyMessage: isPt
                        ? 'Nenhum item encontrado'
                        : 'No items found',
                  ),
                  onSelected: notifier.setItemSlug,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (eggGroups.isNotEmpty) ...[
              _SectionTitle(title: l10n.filterEggGroupTitle),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: eggGroups.map((group) {
                    final selected = filters.eggGroup == group;
                    return SortOptionChip(
                      label: eggGroupDisplayLabel(context, group),
                      selected: selected,
                      onTap: () => notifier.setEggGroup(selected ? null : group),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _SectionTitle(title: l10n.filterWeaknessTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PokemonType.values.map((type) {
                  final selected = filters.weakness == type;
                  return PokemonTypeChip(
                    type: type,
                    selected: selected,
                    onTap: () => notifier.setWeakness(selected ? null : type),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle(title: l10n.filterHeightTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PokemonHeightBucket.values.map((bucket) {
                  final selected = filters.heightBucket == bucket;
                  return SortOptionChip(
                    label: bucket.label(l10n),
                    selected: selected,
                    onTap: () =>
                        notifier.setHeightBucket(selected ? null : bucket),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle(title: l10n.filterWeightTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PokemonWeightBucket.values.map((bucket) {
                  final selected = filters.weightBucket == bucket;
                  return SortOptionChip(
                    label: bucket.label(l10n),
                    selected: selected,
                    onTap: () =>
                        notifier.setWeightBucket(selected ? null : bucket),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class const _PokemonCategorySheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.filterSpecialCategoryTitle,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BottomSheetHeader(
              title: l10n.filterSpecialCategoryTitle,
              onClear: () {
                notifier.clearSpecialCategories();
                Navigator.pop(context);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PokemonSpecialCategory.values.map((category) {
                  final selected = filters.specialCategories.contains(category);
                  return SortOptionChip(
                    label: category.label(l10n),
                    selected: selected,
                    onTap: () => notifier.toggleSpecialCategory(category),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _PokemonFormsSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.filterFormsSemantics,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BottomSheetHeader(
              title: l10n.filterFormsTitle,
              onClear: () {
                notifier.clearFormCategories();
                Navigator.pop(context);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PokemonFormCategory.values.map((category) {
                  final selected = filters.formCategories.contains(category);
                  return SortOptionChip(
                    label: category.label(l10n),
                    selected: selected,
                    onTap: () => notifier.toggleFormCategory(category),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(l10n.filterShowShinyLabel),
              value: filters.showShiny,
              onChanged: (value) => notifier.setShowShiny(value: value),
            ),
          ],
        ),
      ),
    );
  }
}

class const _PokemonSortSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.filterSortSemantics,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              BottomSheetHeader(title: l10n.filterSortTitle),
              ...PokemonSortOption.values.map((option) {
                final selected = filters.sort == option;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: _SortPill(
                      label: option.label(l10n),
                      selected: selected,
                      onTap: () {
                        notifier.setSort(option);
                        ref
                            .read(appAnalyticsProvider)
                            .sortChanged(sortLabel: option.label(l10n));
                        Navigator.pop(context);
                      },
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class const _SortPill({
  required final String label,
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColorsLight.primary
                : AppColorsLight.sortPillDark,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class const _PokemonGenerationSheet() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final l10n = AppLocalizations.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            BottomSheetHeader(
              title: l10n.filterGenerationLabel,
              onClear: () {
                notifier.setGeneration(null);
                Navigator.pop(context);
              },
            ),
            ...kPokemonGenerationIds.map((generationId) {
              final selected = filters.generationId == generationId;
              return ListTile(
                title: Text(l10n.generationPickerLabel(generationId)),
                trailing: selected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  notifier.setGeneration(selected ? null : generationId);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        );
      },
    );
  }
}

class const _SectionTitle({required final String title})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
