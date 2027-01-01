import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';

/// Lightweight precomputed catalog entry bundled in
/// `assets/pokedex/catalog_index.json` for instant offline filtering,
/// stat/BST sorting, and number/name search.
@immutable
class const PokedexCatalogEntry({
  required final int id,
  required final int speciesId,
  required final String slug,
  required final List<PokemonType> types,
  required final int generationId,
  required final int hp,
  required final int attack,
  required final int defense,
  required final int spAtk,
  required final int spDef,
  required final int speed,
  required final int height,
  required final int weight,
  required final List<String> eggGroups,
  required final List<String> abilities,
  required final bool isLegendary,
  required final bool isMythical,
  required final bool isUltraBeast,
  required final bool isDefault,
  required final bool isMega,
}) {
  /// Base Stat Total (sum of all 6 base stats).
  int get bst => hp + attack + defense + spAtk + spDef + speed;

  /// Human-friendly fallback display name derived from [slug].
  String get displayName {
    if (slug.isEmpty) return '';
    return slug
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  /// True when the entry is flagged as legendary, mythical, or Ultra Beast.
  bool get hasSpecialCategory => isLegendary || isMythical || isUltraBeast;
}

/// Indexed view over all [PokedexCatalogEntry] items with O(1) lookup maps.
class PokedexCatalogIndex {
  new({
    required this.entries,
    required this.eggGroups,
    required this.abilities,
  }) : _byId = {for (final entry in entries) entry.id: entry},
       _bySpeciesId = _buildSpeciesMap(entries),
       _bySlug = {for (final entry in entries) entry.slug: entry};

  /// Empty index used as safe fallback before loading or in minimal tests.
  static final PokedexCatalogIndex empty = PokedexCatalogIndex(
    entries: const [],
    eggGroups: const [],
    abilities: const [],
  );

  final List<PokedexCatalogEntry> entries;

  /// Sorted list of all distinct PokéAPI egg group slugs.
  final List<String> eggGroups;

  /// Sorted list of all distinct PokéAPI ability slugs.
  final List<String> abilities;

  final Map<int, PokedexCatalogEntry> _byId;
  final Map<int, PokedexCatalogEntry> _bySpeciesId;
  final Map<String, PokedexCatalogEntry> _bySlug;

  bool get isEmpty => entries.isEmpty;

  PokedexCatalogEntry? byId(int id) => _byId[id];

  /// Returns the default entry for [speciesId] (or first matching entry).
  PokedexCatalogEntry? bySpeciesId(int speciesId) => _bySpeciesId[speciesId];

  PokedexCatalogEntry? bySlug(String slug) => _bySlug[slug.toLowerCase()];

  static Map<int, PokedexCatalogEntry> _buildSpeciesMap(
    List<PokedexCatalogEntry> entries,
  ) {
    final map = <int, PokedexCatalogEntry>{};
    for (final entry in entries) {
      final existing = map[entry.speciesId];
      if (existing == null || (entry.isDefault && !existing.isDefault)) {
        map[entry.speciesId] = entry;
      }
    }
    return map;
  }
}
