import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';

/// Special Pokémon classification flags used by catalog advanced filters.
enum PokemonSpecialCategory {
  legendary,
  mythical,
  ultraBeast;

  /// Returns `true` when [entry] belongs to this special category.
  bool matches(PokedexCatalogEntry entry) => switch (this) {
    legendary => entry.isLegendary,
    mythical => entry.isMythical,
    ultraBeast => entry.isUltraBeast,
  };
}
