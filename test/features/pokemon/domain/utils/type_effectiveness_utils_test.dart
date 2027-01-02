import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/type_effectiveness_utils.dart';

void main() {
  group('kDefensiveTypeMultipliers completeness', () {
    test('covers all 18x18 defender and attacker combinations', () {
      expect(kDefensiveTypeMultipliers.keys, hasLength(18));
      for (final defender in PokemonType.values) {
        final row = kDefensiveTypeMultipliers[defender];
        expect(row, isNotNull, reason: 'Missing defender row for $defender');
        expect(row!.keys, hasLength(18), reason: 'Incomplete row for $defender');
        for (final attacking in PokemonType.values) {
          final value = row[attacking];
          expect(
            value,
            isIn(const [0.0, 0.5, 1.0, 2.0]),
            reason: 'Invalid multiplier $value for $attacking -> $defender',
          );
        }
      }
    });
  });

  group('single-type Gen 6+ defensive matchups', () {
    const expectedNonNeutral = <
      PokemonType,
      ({Set<PokemonType> weak, Set<PokemonType> resist, Set<PokemonType> immune})
    >{
      PokemonType.normal: (
        weak: {PokemonType.fighting},
        resist: {},
        immune: {PokemonType.ghost},
      ),
      PokemonType.fire: (
        weak: {PokemonType.water, PokemonType.ground, PokemonType.rock},
        resist: {
          PokemonType.fire,
          PokemonType.grass,
          PokemonType.ice,
          PokemonType.bug,
          PokemonType.steel,
          PokemonType.fairy,
        },
        immune: {},
      ),
      PokemonType.water: (
        weak: {PokemonType.electric, PokemonType.grass},
        resist: {
          PokemonType.fire,
          PokemonType.water,
          PokemonType.ice,
          PokemonType.steel,
        },
        immune: {},
      ),
      PokemonType.grass: (
        weak: {
          PokemonType.fire,
          PokemonType.ice,
          PokemonType.poison,
          PokemonType.flying,
          PokemonType.bug,
        },
        resist: {
          PokemonType.water,
          PokemonType.grass,
          PokemonType.electric,
          PokemonType.ground,
        },
        immune: {},
      ),
      PokemonType.electric: (
        weak: {PokemonType.ground},
        resist: {PokemonType.electric, PokemonType.flying, PokemonType.steel},
        immune: {},
      ),
      PokemonType.ice: (
        weak: {
          PokemonType.fire,
          PokemonType.fighting,
          PokemonType.rock,
          PokemonType.steel,
        },
        resist: {PokemonType.ice},
        immune: {},
      ),
      PokemonType.fighting: (
        weak: {PokemonType.flying, PokemonType.psychic, PokemonType.fairy},
        resist: {PokemonType.bug, PokemonType.rock, PokemonType.dark},
        immune: {},
      ),
      PokemonType.poison: (
        weak: {PokemonType.ground, PokemonType.psychic},
        resist: {
          PokemonType.grass,
          PokemonType.fighting,
          PokemonType.poison,
          PokemonType.bug,
          PokemonType.fairy,
        },
        immune: {},
      ),
      PokemonType.ground: (
        weak: {PokemonType.water, PokemonType.grass, PokemonType.ice},
        resist: {PokemonType.poison, PokemonType.rock},
        immune: {PokemonType.electric},
      ),
      PokemonType.flying: (
        weak: {PokemonType.electric, PokemonType.ice, PokemonType.rock},
        resist: {PokemonType.grass, PokemonType.fighting, PokemonType.bug},
        immune: {PokemonType.ground},
      ),
      PokemonType.psychic: (
        weak: {PokemonType.bug, PokemonType.ghost, PokemonType.dark},
        resist: {PokemonType.fighting, PokemonType.psychic},
        immune: {},
      ),
      PokemonType.bug: (
        weak: {PokemonType.fire, PokemonType.flying, PokemonType.rock},
        resist: {PokemonType.grass, PokemonType.fighting, PokemonType.ground},
        immune: {},
      ),
      PokemonType.rock: (
        weak: {
          PokemonType.water,
          PokemonType.grass,
          PokemonType.fighting,
          PokemonType.ground,
          PokemonType.steel,
        },
        resist: {
          PokemonType.normal,
          PokemonType.fire,
          PokemonType.poison,
          PokemonType.flying,
        },
        immune: {},
      ),
      PokemonType.ghost: (
        weak: {PokemonType.ghost, PokemonType.dark},
        resist: {PokemonType.poison, PokemonType.bug},
        immune: {PokemonType.normal, PokemonType.fighting},
      ),
      PokemonType.dragon: (
        weak: {PokemonType.ice, PokemonType.dragon, PokemonType.fairy},
        resist: {
          PokemonType.fire,
          PokemonType.water,
          PokemonType.grass,
          PokemonType.electric,
        },
        immune: {},
      ),
      PokemonType.dark: (
        weak: {PokemonType.fighting, PokemonType.bug, PokemonType.fairy},
        resist: {PokemonType.ghost, PokemonType.dark},
        immune: {PokemonType.psychic},
      ),
      PokemonType.steel: (
        weak: {PokemonType.fire, PokemonType.fighting, PokemonType.ground},
        resist: {
          PokemonType.normal,
          PokemonType.grass,
          PokemonType.ice,
          PokemonType.flying,
          PokemonType.psychic,
          PokemonType.bug,
          PokemonType.rock,
          PokemonType.dragon,
          PokemonType.steel,
          PokemonType.fairy,
        },
        immune: {PokemonType.poison},
      ),
      PokemonType.fairy: (
        weak: {PokemonType.poison, PokemonType.steel},
        resist: {PokemonType.fighting, PokemonType.bug, PokemonType.dark},
        immune: {PokemonType.dragon},
      ),
    };

    for (final entry in expectedNonNeutral.entries) {
      final defender = entry.key;
      final expected = entry.value;

      test('matches official chart for $defender', () {
        final matrix = typeEffectivenessFor([defender]);

        expect(matrix.isEmpty, isFalse);
        expect(matrix.multipliers, hasLength(18));
        expect(matrix.quadWeak, isEmpty);
        expect(matrix.quarterResist, isEmpty);
        expect(matrix.doubleWeak.toSet(), expected.weak);
        expect(matrix.halfResist.toSet(), expected.resist);
        expect(matrix.immune.toSet(), expected.immune);

        for (final attacking in PokemonType.values) {
          final expectedMultiplier = expected.immune.contains(attacking)
              ? 0.0
              : expected.weak.contains(attacking)
              ? 2.0
              : expected.resist.contains(attacking)
              ? 0.5
              : 1.0;
          expect(
            matrix.multiplierFor(attacking),
            expectedMultiplier,
            reason: '$attacking -> $defender',
          );
        }
      });
    }

    test('verifies key immunities explicitly', () {
      expect(
        typeEffectivenessFor([PokemonType.ghost]).multiplierFor(
          PokemonType.normal,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.normal]).multiplierFor(
          PokemonType.ghost,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.ghost]).multiplierFor(
          PokemonType.fighting,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.flying]).multiplierFor(
          PokemonType.ground,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.ground]).multiplierFor(
          PokemonType.electric,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.dark]).multiplierFor(
          PokemonType.psychic,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.steel]).multiplierFor(
          PokemonType.poison,
        ),
        0.0,
      );
      expect(
        typeEffectivenessFor([PokemonType.fairy]).multiplierFor(
          PokemonType.dragon,
        ),
        0.0,
      );
    });
  });

  group('dual-type stacking and edge cases', () {
    test('Charizard (Fire/Flying)', () {
      final matrix = typeEffectivenessFor([
        PokemonType.fire,
        PokemonType.flying,
      ]);

      expect(matrix.quadWeak, [PokemonType.rock]);
      expect(matrix.doubleWeak.toSet(), {
        PokemonType.water,
        PokemonType.electric,
      });
      expect(matrix.halfResist.toSet(), {
        PokemonType.fire,
        PokemonType.fighting,
        PokemonType.steel,
        PokemonType.fairy,
      });
      expect(matrix.quarterResist.toSet(), {
        PokemonType.grass,
        PokemonType.bug,
      });
      expect(matrix.immune, [PokemonType.ground]);
      expect(matrix.multiplierFor(PokemonType.ice), 1.0);
    });

    test('Scizor (Bug/Steel)', () {
      final matrix = typeEffectivenessFor([
        PokemonType.bug,
        PokemonType.steel,
      ]);

      expect(matrix.quadWeak, [PokemonType.fire]);
      expect(matrix.doubleWeak, isEmpty);
      expect(matrix.quarterResist, [PokemonType.grass]);
      expect(matrix.immune, [PokemonType.poison]);
      expect(matrix.multiplierFor(PokemonType.fighting), 1.0);
      expect(matrix.multiplierFor(PokemonType.ground), 1.0);
      expect(matrix.multiplierFor(PokemonType.ghost), 1.0);
      expect(matrix.multiplierFor(PokemonType.dark), 1.0);
    });

    test('Gengar (Ghost/Poison)', () {
      final matrix = typeEffectivenessFor([
        PokemonType.ghost,
        PokemonType.poison,
      ]);

      expect(matrix.immune.toSet(), {
        PokemonType.normal,
        PokemonType.fighting,
      });
      expect(matrix.doubleWeak.toSet(), {
        PokemonType.ground,
        PokemonType.psychic,
        PokemonType.ghost,
        PokemonType.dark,
      });
      expect(matrix.quarterResist.toSet(), {
        PokemonType.poison,
        PokemonType.bug,
      });
      expect(matrix.halfResist.toSet(), {
        PokemonType.grass,
        PokemonType.fairy,
      });
    });

    test('Swampert (Water/Ground)', () {
      final matrix = typeEffectivenessFor([
        PokemonType.water,
        PokemonType.ground,
      ]);

      expect(matrix.multiplierFor(PokemonType.fire), 0.5);
      expect(matrix.multiplierFor(PokemonType.electric), 0.0);
      expect(matrix.multiplierFor(PokemonType.grass), 4.0);
      expect(matrix.quadWeak, [PokemonType.grass]);
      expect(matrix.doubleWeak, isEmpty);
      expect(matrix.immune, [PokemonType.electric]);
      expect(matrix.multiplierFor(PokemonType.water), 1.0);
      expect(matrix.multiplierFor(PokemonType.ice), 1.0);
    });

    test('deduplicates identical defender types', () {
      final single = typeEffectivenessFor([PokemonType.fire]);
      final duplicate = typeEffectivenessFor([
        PokemonType.fire,
        PokemonType.fire,
      ]);

      expect(duplicate.multipliers, single.multipliers);
      expect(duplicate.quadWeak, isEmpty);
      expect(duplicate.doubleWeak, single.doubleWeak);
      expect(duplicate.halfResist, single.halfResist);
      expect(duplicate.quarterResist, isEmpty);
      expect(duplicate.immune, single.immune);
    });

    test('returns empty matrix for empty defender type list', () {
      final matrix = typeEffectivenessFor(const []);

      expect(matrix.isEmpty, isTrue);
      expect(matrix.hasNoModifiers, isTrue);
      expect(matrix.multiplierFor(PokemonType.fire), 1.0);
    });
  });
}
