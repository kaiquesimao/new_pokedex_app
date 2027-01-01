import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_form_visibility.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/type_effectiveness_utils.dart';

/// Combined filter criteria evaluated against [PokedexCatalogEntry] items.
///
/// Different filter fields are combined with strict **AND** semantics.
/// Within multi-select groups:
/// - [typeFilters]: Pokémon must have **ALL** selected types (supports single or
///   dual-type queries such as `fire` + `flying`).
/// - [specialCategories]: Pokémon must match **ANY** selected category (OR
///   within the category group, AND with all other criteria).
/// - [formCategories]: empty means default forms only; non-empty matches **ANY**
///   selected form category (delegated to [PokemonFormVisibility]).
@immutable
class const PokedexCatalogFilterQuery({
  final Set<PokemonType> typeFilters = const {},
  final int? generationId,
  final String? eggGroup,
  final String? abilitySlug,
  final Set<PokemonSpecialCategory> specialCategories = const {},
  final PokemonType? weakness,
  final PokemonHeightBucket? heightBucket,
  final PokemonWeightBucket? weightBucket,
  final Set<PokemonFormCategory> formCategories = const {},
});

/// Offline multi-criteria filter engine over [PokedexCatalogEntry] lists.
class PokedexCatalogFilterEngine {
  const new _();

  /// Returns all [entries] matching every active criterion in [query].
  static List<PokedexCatalogEntry> filter({
    required List<PokedexCatalogEntry> entries,
    required PokedexCatalogFilterQuery query,
  }) {
    final normalizedEggGroup = _normalizeSlug(query.eggGroup);
    final normalizedAbility = _normalizeSlug(query.abilitySlug);
    final typeFilters = query.typeFilters;
    final generationId = query.generationId;
    final specialCategories = query.specialCategories;
    final weakness = query.weakness;
    final heightBucket = query.heightBucket;
    final weightBucket = query.weightBucket;
    final formCategories = query.formCategories;

    return entries
        .where((entry) {
          if (typeFilters.isNotEmpty &&
              !typeFilters.every(entry.types.contains)) {
            return false;
          }

          if (generationId != null && entry.generationId != generationId) {
            return false;
          }

          if (normalizedEggGroup != null &&
              !entry.eggGroups.any(
                (group) => group.toLowerCase() == normalizedEggGroup,
              )) {
            return false;
          }

          if (normalizedAbility != null &&
              !entry.abilities.any(
                (ability) => ability.toLowerCase() == normalizedAbility,
              )) {
            return false;
          }

          if (specialCategories.isNotEmpty &&
              !specialCategories.any((category) => category.matches(entry))) {
            return false;
          }

          if (weakness != null &&
              typeEffectivenessFor(entry.types).multiplierFor(weakness) <=
                  1.0) {
            return false;
          }

          if (heightBucket != null && !heightBucket.matches(entry.height)) {
            return false;
          }

          if (weightBucket != null && !weightBucket.matches(entry.weight)) {
            return false;
          }

          if (!PokemonFormVisibility.matchesListFormFilter(
            formCategories: formCategories,
            apiName: entry.slug,
            isDefault: entry.isDefault,
            isMega: entry.isMega,
          )) {
            return false;
          }

          return true;
        })
        .toList(growable: false);
  }

  /// Formats a PokéAPI slug into a human-readable title-cased label.
  ///
  /// Examples:
  /// - `'field'` → `'Field'`
  /// - `'water-1'` → `'Water 1'`
  /// - `'solar-power'` → `'Solar Power'`
  static String formatSlugLabel(String slug) {
    final trimmed = slug.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase())
        .join(' ');
  }

  static String? _normalizeSlug(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toLowerCase();
    return normalized.isEmpty ? null : normalized;
  }
}
