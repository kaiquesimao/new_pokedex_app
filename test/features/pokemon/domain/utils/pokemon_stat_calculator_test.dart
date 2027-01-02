import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_stat_calculator.dart';

void main() {
  group('calculateStatRange', () {
    test('Pikachu stats match Gen 3+ neutral formula at Lv. 50', () {
      expect(
        calculateStatRange(statName: 'hp', baseStat: 35, level: 50),
        const CalculatedStatRange(min: 95, max: 142),
      );
      expect(
        calculateStatRange(statName: 'attack', baseStat: 55, level: 50),
        const CalculatedStatRange(min: 60, max: 107),
      );
      expect(
        calculateStatRange(statName: 'defense', baseStat: 40, level: 50),
        const CalculatedStatRange(min: 45, max: 92),
      );
      expect(
        calculateStatRange(statName: 'special-attack', baseStat: 50, level: 50),
        const CalculatedStatRange(min: 55, max: 102),
      );
      expect(
        calculateStatRange(
          statName: 'special-defense',
          baseStat: 50,
          level: 50,
        ),
        const CalculatedStatRange(min: 55, max: 102),
      );
      expect(
        calculateStatRange(statName: 'speed', baseStat: 90, level: 50),
        const CalculatedStatRange(min: 95, max: 142),
      );
    });

    test('Pikachu stats match Gen 3+ neutral formula at Lv. 100', () {
      expect(
        calculateStatRange(statName: 'hp', baseStat: 35, level: 100),
        const CalculatedStatRange(min: 180, max: 274),
      );
      expect(
        calculateStatRange(statName: 'attack', baseStat: 55, level: 100),
        const CalculatedStatRange(min: 115, max: 209),
      );
      expect(
        calculateStatRange(statName: 'defense', baseStat: 40, level: 100),
        const CalculatedStatRange(min: 85, max: 179),
      );
      expect(
        calculateStatRange(
          statName: 'special-attack',
          baseStat: 50,
          level: 100,
        ),
        const CalculatedStatRange(min: 105, max: 199),
      );
      expect(
        calculateStatRange(
          statName: 'special-defense',
          baseStat: 50,
          level: 100,
        ),
        const CalculatedStatRange(min: 105, max: 199),
      );
      expect(
        calculateStatRange(statName: 'speed', baseStat: 90, level: 100),
        const CalculatedStatRange(min: 185, max: 279),
      );
    });

    test('Blissey HP 255 matches official values at Lv. 50 and Lv. 100', () {
      // 0 IV, 0 EV vs 31 IV, 252 EV
      expect(
        calculateStatRange(statName: 'hp', baseStat: 255, level: 50),
        const CalculatedStatRange(min: 315, max: 362),
      );
      expect(
        calculateStatRange(statName: 'hp', baseStat: 255, level: 100),
        const CalculatedStatRange(min: 620, max: 714),
      );
      // 31 IV, 0 EV reference values
      expect(
        calculatePokemonStat(
          statName: 'hp',
          baseStat: 255,
          level: 50,
          iv: 31,
          ev: 0,
        ),
        330,
      );
      expect(
        calculatePokemonStat(
          statName: 'hp',
          baseStat: 255,
          level: 100,
          iv: 31,
          ev: 0,
        ),
        651,
      );
    });

    test('Shedinja HP 1 always resolves to 1 at Lv. 50 and Lv. 100', () {
      expect(
        calculateStatRange(statName: 'hp', baseStat: 1, level: 50),
        const CalculatedStatRange(min: 1, max: 1),
      );
      expect(
        calculateStatRange(statName: 'hp', baseStat: 1, level: 100),
        const CalculatedStatRange(min: 1, max: 1),
      );
      expect(
        calculateStatRange(statName: 'hp', baseStat: 1, level: 100).isSingleValue,
        isTrue,
      );
    });

    test('Garchomp Atk 130 and Spe 102 match exact values', () {
      expect(
        calculateStatRange(statName: 'attack', baseStat: 130, level: 50),
        const CalculatedStatRange(min: 135, max: 182),
      );
      expect(
        calculateStatRange(statName: 'attack', baseStat: 130, level: 100),
        const CalculatedStatRange(min: 265, max: 359),
      );
      expect(
        calculateStatRange(statName: 'speed', baseStat: 102, level: 50),
        const CalculatedStatRange(min: 107, max: 154),
      );
      expect(
        calculateStatRange(statName: 'speed', baseStat: 102, level: 100),
        const CalculatedStatRange(min: 209, max: 303),
      );
    });
  });

  group('helpers', () {
    test('statDisplayMaxForLevel returns canonical ceilings', () {
      expect(statDisplayMaxForLevel(PokemonStatLevelMode.base), 255);
      expect(statDisplayMaxForLevel(PokemonStatLevelMode.level50), 362);
      expect(statDisplayMaxForLevel(PokemonStatLevelMode.level100), 714);
    });

    test('calculateBst sums all base stats', () {
      const stats = [
        PokemonStat(name: 'hp', baseStat: 35),
        PokemonStat(name: 'attack', baseStat: 55),
        PokemonStat(name: 'defense', baseStat: 40),
        PokemonStat(name: 'special-attack', baseStat: 50),
        PokemonStat(name: 'special-defense', baseStat: 50),
        PokemonStat(name: 'speed', baseStat: 90),
      ];
      expect(calculateBst(stats), 320);
    });

    test('orderedCanonicalStats orders clockwise starting at HP', () {
      const input = [
        PokemonStat(name: 'speed', baseStat: 90),
        PokemonStat(name: 'special-attack', baseStat: 50),
        PokemonStat(name: 'hp', baseStat: 35),
        PokemonStat(name: 'defense', baseStat: 40),
        PokemonStat(name: 'special-defense', baseStat: 50),
        PokemonStat(name: 'attack', baseStat: 55),
      ];
      final ordered = orderedCanonicalStats(input);
      expect(
        ordered.map((s) => s.name).toList(),
        [
          'hp',
          'attack',
          'defense',
          'speed',
          'special-defense',
          'special-attack',
        ],
      );
    });

    test('orderedCanonicalStats preserves unknown stat names at the end', () {
      const input = [
        PokemonStat(name: 'mystery', baseStat: 10),
        PokemonStat(name: 'hp', baseStat: 35),
      ];
      final ordered = orderedCanonicalStats(input);
      expect(ordered.map((s) => s.name).toList(), ['hp', 'mystery']);
    });
  });
}
