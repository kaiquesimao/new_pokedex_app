import 'package:flutter/foundation.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';

/// Display mode for Pokémon base vs calculated stats.
enum PokemonStatLevelMode {
  base,
  level50,
  level100;

  /// Target Pokémon level for calculated modes, or `null` for raw base stats.
  int? get level => switch (this) {
    PokemonStatLevelMode.base => null,
    PokemonStatLevelMode.level50 => 50,
    PokemonStatLevelMode.level100 => 100,
  };
}

/// Inclusive range of a calculated stat at a given level (neutral nature).
@immutable
class const CalculatedStatRange({
  required final int min,
  required final int max,
}) {
  bool get isSingleValue => min == max;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalculatedStatRange && other.min == min && other.max == max;
  }

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => 'CalculatedStatRange(min: $min, max: $max)';
}

/// Canonical clockwise stat order matching the main-series Pokémon radar chart:
/// HP (top), Atk (top-right), Def (bottom-right), Spe (bottom),
/// Sp. Def (bottom-left), Sp. Atk (top-left).
const List<String> canonicalPokemonStatOrder = [
  'hp',
  'attack',
  'defense',
  'speed',
  'special-defense',
  'special-attack',
];

/// Calculates a single Gen 3+ main-series Pokémon stat with a neutral nature
/// (nature modifier = `1.0`).
///
/// - **HP** (`statName == 'hp'`):
///   - Special case Shedinja (`baseStat == 1`): always returns `1`.
///   - Otherwise: `((2 * baseStat + iv + ev ~/ 4) * level) ~/ 100 + level + 10`.
/// - **Other stats**:
///   - `((2 * baseStat + iv + ev ~/ 4) * level) ~/ 100 + 5`.
int calculatePokemonStat({
  required String statName,
  required int baseStat,
  required int level,
  required int iv,
  required int ev,
}) {
  if (statName == 'hp') {
    if (baseStat == 1) return 1;
    return ((2 * baseStat + iv + ev ~/ 4) * level) ~/ 100 + level + 10;
  }
  return ((2 * baseStat + iv + ev ~/ 4) * level) ~/ 100 + 5;
}

/// Calculates the minimum and maximum neutral-nature stat values at [level].
///
/// - `min`: IV = `0`, EV = `0`, neutral nature (`1.0`).
/// - `max`: IV = `31`, EV = `252`, neutral nature (`1.0`).
CalculatedStatRange calculateStatRange({
  required String statName,
  required int baseStat,
  required int level,
}) {
  return CalculatedStatRange(
    min: calculatePokemonStat(
      statName: statName,
      baseStat: baseStat,
      level: level,
      iv: 0,
      ev: 0,
    ),
    max: calculatePokemonStat(
      statName: statName,
      baseStat: baseStat,
      level: level,
      iv: 31,
      ev: 252,
    ),
  );
}

/// Fixed normalization ceiling for raw base stats (Blissey base HP).
const int kBaseStatDisplayMax = 255;

/// Fixed normalization ceiling for calculated level stats (Blissey Lv. 100 HP
/// at 31 IV / 252 EV, neutral nature). Keeping this ceiling fixed across
/// levels 1–100 lets both bars and the radar polygon visibly grow and shrink
/// as the user drags the level slider.
const int kLevelStatDisplayMax = 714;

/// Returns the shared normalization ceiling used for bar and radar scaling in
/// each [PokemonStatLevelMode]:
///
/// - [PokemonStatLevelMode.base]: `255` (Blissey base HP).
/// - [PokemonStatLevelMode.level50]: `362` (Blissey Lv. 50 HP at 31 IV / 252 EV;
///   highest neutral-nature stat at Lv. 50).
/// - [PokemonStatLevelMode.level100]: `714` (Blissey Lv. 100 HP at 31 IV / 252 EV;
///   highest neutral-nature stat at Lv. 100).
int statDisplayMaxForLevel(PokemonStatLevelMode mode) => switch (mode) {
  PokemonStatLevelMode.base => kBaseStatDisplayMax,
  PokemonStatLevelMode.level50 => 362,
  PokemonStatLevelMode.level100 => kLevelStatDisplayMax,
};

/// Sum of all base stats (Base Stat Total / BST).
int calculateBst(List<PokemonStat> stats) =>
    stats.fold<int>(0, (sum, stat) => sum + stat.baseStat);

/// Returns [stats] ordered clockwise in [canonicalPokemonStatOrder].
///
/// Any unrecognized stat names are preserved at the end in their original order.
List<PokemonStat> orderedCanonicalStats(List<PokemonStat> stats) {
  final byName = <String, PokemonStat>{
    for (final stat in stats) stat.name: stat,
  };
  final ordered = <PokemonStat>[];
  for (final name in canonicalPokemonStatOrder) {
    final stat = byName.remove(name);
    if (stat != null) {
      ordered.add(stat);
    }
  }
  for (final stat in stats) {
    if (byName.containsKey(stat.name)) {
      ordered.add(stat);
    }
  }
  return ordered;
}
