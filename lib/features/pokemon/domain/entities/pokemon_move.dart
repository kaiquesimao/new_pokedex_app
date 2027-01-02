import 'package:flutter/foundation.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';

/// How a Pokémon learns a given move in PokéAPI (`version_group_details[].move_learn_method.name`).
enum MoveLearnMethod {
  levelUp,
  machine,
  egg,
  tutor,
  zMove,
  gMax,
  other;

  static MoveLearnMethod fromApiName(String name) {
    return switch (name.toLowerCase()) {
      'level-up' => MoveLearnMethod.levelUp,
      'machine' => MoveLearnMethod.machine,
      'egg' => MoveLearnMethod.egg,
      'tutor' => MoveLearnMethod.tutor,
      'z-move' => MoveLearnMethod.zMove,
      'g-max' => MoveLearnMethod.gMax,
      _ => MoveLearnMethod.other,
    };
  }

  /// Canonical PokéAPI `move_learn_method.name` slug.
  String get apiName => switch (this) {
    MoveLearnMethod.levelUp => 'level-up',
    MoveLearnMethod.machine => 'machine',
    MoveLearnMethod.egg => 'egg',
    MoveLearnMethod.tutor => 'tutor',
    MoveLearnMethod.zMove => 'z-move',
    MoveLearnMethod.gMax => 'g-max',
    MoveLearnMethod.other => 'other',
  };
}

/// Damage category of a Pokémon move (`damage_class.name`).
enum MoveDamageClass {
  physical,
  special,
  status;

  static MoveDamageClass? fromApiName(String name) {
    return switch (name.toLowerCase()) {
      'physical' => MoveDamageClass.physical,
      'special' => MoveDamageClass.special,
      'status' => MoveDamageClass.status,
      _ => null,
    };
  }
}

/// Formats a PokéAPI move slug (e.g. `thunder-punch` → `Thunder Punch`).
String formatMoveSlug(String slug) {
  final trimmed = slug.trim();
  if (trimmed.isEmpty) return '';
  return trimmed
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

/// A move entry attached to a Pokémon detail payload.
@immutable
class const PokemonMoveEntry({
  required final String slug,
  required final MoveLearnMethod learnMethod,
  final int levelLearnedAt = 0,
  final String versionGroup = '',
}) {
  String get displayName => formatMoveSlug(slug);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PokemonMoveEntry &&
            other.slug == slug &&
            other.learnMethod == learnMethod &&
            other.levelLearnedAt == levelLearnedAt &&
            other.versionGroup == versionGroup);
  }

  @override
  int get hashCode =>
      Object.hash(slug, learnMethod, levelLearnedAt, versionGroup);

  @override
  String toString() =>
      'PokemonMoveEntry(slug: $slug, learnMethod: $learnMethod, '
      'levelLearnedAt: $levelLearnedAt, versionGroup: $versionGroup)';
}

/// Parsed summary of a `/move/:slug` PokéAPI response.
@immutable
class const MoveDetailSummary({
  required final String slug,
  required final String name,
  final PokemonType? type,
  final MoveDamageClass? damageClass,
  final int? power,
  final int? accuracy,
  final int? pp,
  final String? shortEffect,
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MoveDetailSummary &&
            other.slug == slug &&
            other.name == name &&
            other.type == type &&
            other.damageClass == damageClass &&
            other.power == power &&
            other.accuracy == accuracy &&
            other.pp == pp &&
            other.shortEffect == shortEffect);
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
    shortEffect,
  );

  @override
  String toString() =>
      'MoveDetailSummary(slug: $slug, name: $name, type: $type, '
      'damageClass: $damageClass, power: $power, accuracy: $accuracy, pp: $pp)';
}
