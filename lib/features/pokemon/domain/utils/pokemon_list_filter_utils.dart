import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_stat_sorter.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_form_visibility.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';

class PokemonListFilterUtils {
  static List<PokemonSummary> apply({
    required List<PokemonSummary> items,
    required PokemonListFilters filters,
    Set<PokemonType>? weakToTypes,
    PokedexCatalogIndex? catalogIndex,
  }) {
    final query = filters.searchQuery.trim();
    final numericQuery = PokemonSearchMatcher.parseNumericQuery(query);
    final queryLower = query.toLowerCase();
    final requiredTypes = filters.effectiveTypeFilters;
    final filtered = items.where((pokemon) {
      if (query.isNotEmpty) {
        final nameMatch = pokemon.name.toLowerCase().contains(queryLower);
        final slugMatch = pokemon.slug.toLowerCase().contains(queryLower);
        final numMatch =
            numericQuery != null &&
            (pokemon.id == numericQuery ||
                pokemon.id.toString().startsWith(numericQuery.toString()));
        if (!nameMatch && !slugMatch && !numMatch) {
          return false;
        }
      }

      if (requiredTypes.isNotEmpty &&
          !requiredTypes.every(pokemon.types.contains)) {
        return false;
      }

      if (filters.weakness != null) {
        final weakTypes = weakToTypes ?? const <PokemonType>{};
        if (!pokemon.types.any(weakTypes.contains)) {
          return false;
        }
      }

      if (filters.heightBucket != null) {
        final height = pokemon.height;
        if (height == null || !filters.heightBucket!.matches(height)) {
          return false;
        }
      }

      if (filters.weightBucket != null) {
        final weight = pokemon.weight;
        if (weight == null || !filters.weightBucket!.matches(weight)) {
          return false;
        }
      }

      if (!PokemonFormVisibility.matchesListFormFilterSummary(
        summary: pokemon,
        formCategories: filters.formCategories,
      )) {
        return false;
      }

      return true;
    }).toList();

    return sort(filtered, filters.sort, catalogIndex: catalogIndex);
  }

  static List<PokemonSummary> sort(
    List<PokemonSummary> items,
    PokemonSortOption sort, {
    PokedexCatalogIndex? catalogIndex,
  }) {
    final statKey = sort.statSortKey;
    if (statKey != null && catalogIndex != null) {
      final byId = {for (final item in items) item.id: item};
      final sortedIds = PokedexStatSorter.sortIdsByStat(
        ids: items.map((e) => e.id).toList(),
        sortKey: statKey,
        index: catalogIndex,
      );
      return [for (final id in sortedIds) ?byId[id]];
    }

    final sorted = List<PokemonSummary>.from(items);
    switch (sort) {
      case PokemonSortOption.numberAsc:
        sorted.sort((a, b) => a.id.compareTo(b.id));
      case PokemonSortOption.numberDesc:
        sorted.sort((a, b) => b.id.compareTo(a.id));
      case PokemonSortOption.nameAsc:
        sorted.sort((a, b) => a.name.compareTo(b.name));
      case PokemonSortOption.nameDesc:
        sorted.sort((a, b) => b.name.compareTo(a.name));
      case PokemonSortOption.bstDesc:
      case PokemonSortOption.bstAsc:
      case PokemonSortOption.hpDesc:
      case PokemonSortOption.attackDesc:
      case PokemonSortOption.defenseDesc:
      case PokemonSortOption.spAtkDesc:
      case PokemonSortOption.spDefDesc:
      case PokemonSortOption.speedDesc:
        sorted.sort((a, b) => a.id.compareTo(b.id));
    }
    return sorted;
  }
}
