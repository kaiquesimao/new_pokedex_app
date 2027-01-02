import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/regions/domain/entities/regional_pokemon.dart';

/// Sort keys backed by precomputed base stats and BST in
/// [PokedexCatalogIndex].
///
/// Designed to map 1:1 onto stat-based `PokemonSortOption` enum values.
enum PokedexStatSortKey {
  bstDesc,
  bstAsc,
  hpDesc,
  attackDesc,
  defenseDesc,
  spAtkDesc,
  spDefDesc,
  speedDesc;

  /// True when entries should be ordered from lowest value to highest.
  bool get isAscending => this == PokedexStatSortKey.bstAsc;
}

/// Convenience accessor for reading a [PokedexCatalogEntry]'s value for a
/// given [PokedexStatSortKey].
extension PokedexCatalogEntryStatValue on PokedexCatalogEntry {
  /// Returns the base stat (or BST) corresponding to [key].
  int statValueFor(PokedexStatSortKey key) => switch (key) {
    PokedexStatSortKey.bstDesc || PokedexStatSortKey.bstAsc => bst,
    PokedexStatSortKey.hpDesc => hp,
    PokedexStatSortKey.attackDesc => attack,
    PokedexStatSortKey.defenseDesc => defense,
    PokedexStatSortKey.spAtkDesc => spAtk,
    PokedexStatSortKey.spDefDesc => spDef,
    PokedexStatSortKey.speedDesc => speed,
  };
}

/// Deterministic offline sorters for Pokémon IDs and [RegionalPokemon] lists
/// using precomputed stats in [PokedexCatalogIndex].
class PokedexStatSorter {
  const new _();

  /// Returns a new list containing [ids] ordered by [sortKey].
  ///
  /// Ties are broken deterministically by `id` ascending. IDs absent from
  /// [index] always sort to the end (even for ascending sorts), also
  /// tie-broken by `id` ascending.
  static List<int> sortIdsByStat({
    required List<int> ids,
    required PokedexStatSortKey sortKey,
    required PokedexCatalogIndex index,
  }) {
    return List<int>.from(ids)..sort((a, b) {
      final aEntry = index.byId(a);
      final bEntry = index.byId(b);
      final compared = _compareEntries(aEntry, bEntry, sortKey);
      if (compared != 0) return compared;
      return a.compareTo(b);
    });
  }

  /// Returns a new list containing [items] ordered by [sortKey].
  ///
  /// Each item is resolved via `index.byId(item.pokemonId) ??
  /// index.bySpeciesId(item.pokemonId)`. Ties are broken deterministically by
  /// [RegionalPokemon.regionalNumber] ascending (then
  /// [RegionalPokemon.pokemonId] ascending). Items missing from [index]
  /// always sort to the end (even for ascending sorts).
  static List<RegionalPokemon> sortRegionalByStat({
    required List<RegionalPokemon> items,
    required PokedexStatSortKey sortKey,
    required PokedexCatalogIndex index,
  }) {
    return List<RegionalPokemon>.from(items)..sort((a, b) {
      final aEntry = _resolveEntry(a.pokemonId, index);
      final bEntry = _resolveEntry(b.pokemonId, index);
      final compared = _compareEntries(aEntry, bEntry, sortKey);
      if (compared != 0) return compared;
      final regionalCompare = a.regionalNumber.compareTo(b.regionalNumber);
      if (regionalCompare != 0) return regionalCompare;
      return a.pokemonId.compareTo(b.pokemonId);
    });
  }

  /// Returns the stat or BST value for [pokemonId] under [sortKey], or `null`
  /// if no matching entry exists in [index].
  ///
  /// Resolves via `index.byId(pokemonId) ?? index.bySpeciesId(pokemonId)`.
  static int? metricValue({
    required int pokemonId,
    required PokedexStatSortKey sortKey,
    required PokedexCatalogIndex index,
  }) {
    return _resolveEntry(pokemonId, index)?.statValueFor(sortKey);
  }

  /// Returns `true` when [key] represents a stat/BST sort option.
  static bool isStatSort(PokedexStatSortKey? key) => key != null;

  static PokedexCatalogEntry? _resolveEntry(
    int pokemonId,
    PokedexCatalogIndex index,
  ) {
    return index.byId(pokemonId) ?? index.bySpeciesId(pokemonId);
  }

  static int _compareEntries(
    PokedexCatalogEntry? aEntry,
    PokedexCatalogEntry? bEntry,
    PokedexStatSortKey sortKey,
  ) {
    if (aEntry == null && bEntry == null) return 0;
    if (aEntry == null) return 1;
    if (bEntry == null) return -1;

    final aValue = aEntry.statValueFor(sortKey);
    final bValue = bEntry.statValueFor(sortKey);
    return sortKey.isAscending
        ? aValue.compareTo(bValue)
        : bValue.compareTo(aValue);
  }
}
