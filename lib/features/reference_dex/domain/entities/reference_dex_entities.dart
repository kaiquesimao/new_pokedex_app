import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';

/// Formats a hyphenated PokéAPI slug (e.g. `thunder-punch` → `Thunder Punch`).
String formatReferenceSlug(String slug) {
  final trimmed = slug.trim();
  if (trimmed.isEmpty) return '';
  return trimmed
      .split('-')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

/// Categories supported by the Reference Dex browser.
enum ReferenceDexCategory {
  moves,
  items,
  abilities;

  /// Storage key used in `CachedReferenceEntries.category`.
  String get dbKey => switch (this) {
    ReferenceDexCategory.moves => 'moves',
    ReferenceDexCategory.items => 'items',
    ReferenceDexCategory.abilities => 'abilities',
  };
}

/// Lightweight list item displayed in Moves, Items, or Abilities index pages.
@immutable
class const ReferenceListItem({
  required final String slug,
  required final String displayName,
  final String? subtitle,
  final String? spriteUrl,
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ReferenceListItem &&
            other.slug == slug &&
            other.displayName == displayName &&
            other.subtitle == subtitle &&
            other.spriteUrl == spriteUrl);
  }

  @override
  int get hashCode => Object.hash(slug, displayName, subtitle, spriteUrl);

  @override
  String toString() =>
      'ReferenceListItem(slug: $slug, displayName: $displayName, '
      'subtitle: $subtitle, spriteUrl: $spriteUrl)';
}

/// Minimal reference to a Pokémon linked from a move or item detail payload.
@immutable
class const ReferencePokemonRef({
  required final int id,
  required final String slug,
}) {
  /// Formatted Pokémon name derived from [slug].
  String get displayName => formatReferenceSlug(slug);

  /// Default high-quality home sprite URL for this Pokémon.
  String get spriteUrl => PokemonSpriteUrls.homeSpriteForId(id);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ReferencePokemonRef && other.id == id && other.slug == slug);
  }

  @override
  int get hashCode => Object.hash(id, slug);

  @override
  String toString() => 'ReferencePokemonRef(id: $id, slug: $slug)';
}

/// Full Reference Dex detail entity for a Pokémon move (`/move/{slug}`).
@immutable
class const ReferenceMoveDetail({
  required final String slug,
  required final String name,
  final PokemonType? type,
  final MoveDamageClass? damageClass,
  final int? power,
  final int? accuracy,
  final int? pp,
  final int priority = 0,
  final String? effect,
  final String? shortEffect,
  final List<ReferencePokemonRef> learnedByPokemon = const [],
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ReferenceMoveDetail &&
            other.slug == slug &&
            other.name == name &&
            other.type == type &&
            other.damageClass == damageClass &&
            other.power == power &&
            other.accuracy == accuracy &&
            other.pp == pp &&
            other.priority == priority &&
            other.effect == effect &&
            other.shortEffect == shortEffect &&
            listEquals(other.learnedByPokemon, learnedByPokemon));
  }

  @override
  int get hashCode => Object.hash(
    slug,
    name,
    type,
    damageClass,
    power,
    accuracy,
    pp,
    priority,
    effect,
    shortEffect,
    Object.hashAll(learnedByPokemon),
  );

  @override
  String toString() =>
      'ReferenceMoveDetail(slug: $slug, name: $name, type: $type, '
      'damageClass: $damageClass, power: $power, accuracy: $accuracy, '
      'pp: $pp, priority: $priority, learnedBy: ${learnedByPokemon.length})';
}

/// Full Reference Dex detail entity for a Pokémon item (`/item/{slug}`).
@immutable
class const ReferenceItemDetail({
  required final String slug,
  required final String name,
  final String? spriteUrl,
  final String? category,
  final int cost = 0,
  final String? effect,
  final String? shortEffect,
  final List<ReferencePokemonRef> heldByPokemon = const [],
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ReferenceItemDetail &&
            other.slug == slug &&
            other.name == name &&
            other.spriteUrl == spriteUrl &&
            other.category == category &&
            other.cost == cost &&
            other.effect == effect &&
            other.shortEffect == shortEffect &&
            listEquals(other.heldByPokemon, heldByPokemon));
  }

  @override
  int get hashCode => Object.hash(
    slug,
    name,
    spriteUrl,
    category,
    cost,
    effect,
    shortEffect,
    Object.hashAll(heldByPokemon),
  );

  @override
  String toString() =>
      'ReferenceItemDetail(slug: $slug, name: $name, category: $category, '
      'cost: $cost, heldBy: ${heldByPokemon.length})';
}
