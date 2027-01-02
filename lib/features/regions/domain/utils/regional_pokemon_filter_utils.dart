import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_stat_sorter.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/features/regions/domain/entities/regional_pokemon.dart';

class RegionalPokemonFilterUtils {
  static List<RegionalPokemon> apply({
    required List<RegionalPokemon> items,
    required PokemonListFilters filters,
    PokedexCatalogIndex? catalogIndex,
  }) {
    final query = filters.searchQuery.trim();
    final numericQuery = PokemonSearchMatcher.parseNumericQuery(query);
    final queryLower = query.toLowerCase();
    final requiredTypes = filters.effectiveTypeFilters;

    final filtered = items.where((pokemon) {
      if (query.isNotEmpty) {
        final nameMatch = PokemonSearchMatcher.normalizeText(
          pokemon.name,
        ).contains(PokemonSearchMatcher.normalizeText(queryLower));
        final numericMatch =
            numericQuery != null &&
            (pokemon.regionalNumber == numericQuery ||
                pokemon.pokemonId == numericQuery ||
                pokemon.regionalNumber.toString().startsWith(
                  numericQuery.toString(),
                ));
        if (!nameMatch && !numericMatch) {
          return false;
        }
      }

      if (requiredTypes.isNotEmpty &&
          !requiredTypes.every(pokemon.types.contains)) {
        return false;
      }

      return true;
    }).toList();

    return sort(filtered, filters.sort, catalogIndex: catalogIndex);
  }

  static List<RegionalPokemon> sort(
    List<RegionalPokemon> items,
    PokemonSortOption sort, {
    PokedexCatalogIndex? catalogIndex,
  }) {
    final statKey = sort.statSortKey;
    if (statKey != null && catalogIndex != null) {
      return PokedexStatSorter.sortRegionalByStat(
        items: items,
        sortKey: statKey,
        index: catalogIndex,
      );
    }

    final sorted = List<RegionalPokemon>.from(items);
    switch (sort) {
      case PokemonSortOption.numberAsc:
        sorted.sort((a, b) => a.regionalNumber.compareTo(b.regionalNumber));
      case PokemonSortOption.numberDesc:
        sorted.sort((a, b) => b.regionalNumber.compareTo(a.regionalNumber));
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
        sorted.sort((a, b) => a.regionalNumber.compareTo(b.regionalNumber));
    }
    return sorted;
  }
}
