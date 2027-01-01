/// Formats a hyphenated PokéAPI slug (e.g. `solar-power`) as title case (`Solar Power`).
String formatAbilitySlug(String slug) {
  final parts = slug
      .trim()
      .split('-')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty);
  return parts
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

/// Entry representing a Pokémon that can have a given ability.
class const AbilityPokemonEntry({
  required final int pokemonId,
  required final String slug,
  required final bool isHidden,
}) {
  /// User-facing Pokémon label formatted from [slug].
  String get displayName => formatAbilitySlug(slug);
}

/// Domain entity for a PokéAPI `/ability/{slug}` resource.
class const AbilityDetail({
  required final String slug,
  required final String displayName,
  final String? shortEffect,
  final String? effect,
  final List<AbilityPokemonEntry> pokemon = const [],
}) {
  /// Formats a hyphenated PokéAPI slug for display when no localized name exists.
  static String formatSlug(String slug) => formatAbilitySlug(slug);
}
