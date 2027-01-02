import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_move_models.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';

Map<String, dynamic> _moveJson(
  String slug,
  List<Map<String, dynamic>> details,
) => {
  'move': {'name': slug, 'url': 'https://pokeapi.co/api/v2/move/$slug/'},
  'version_group_details': details,
};

Map<String, dynamic> _detailJson({
  required String method,
  required String versionGroup,
  int level = 0,
}) => {
  'level_learned_at': level,
  'move_learn_method': {'name': method},
  'version_group': {'name': versionGroup},
};

void main() {
  group('MoveLearnMethod & MoveDamageClass', () {
    test('maps PokéAPI learn method names', () {
      expect(MoveLearnMethod.fromApiName('level-up'), MoveLearnMethod.levelUp);
      expect(MoveLearnMethod.fromApiName('machine'), MoveLearnMethod.machine);
      expect(MoveLearnMethod.fromApiName('egg'), MoveLearnMethod.egg);
      expect(MoveLearnMethod.fromApiName('tutor'), MoveLearnMethod.tutor);
      expect(MoveLearnMethod.fromApiName('z-move'), MoveLearnMethod.zMove);
      expect(MoveLearnMethod.fromApiName('g-max'), MoveLearnMethod.gMax);
      expect(MoveLearnMethod.fromApiName('stadium-surfing-pikachu'), MoveLearnMethod.other);
    });

    test('maps PokéAPI damage class names', () {
      expect(MoveDamageClass.fromApiName('physical'), MoveDamageClass.physical);
      expect(MoveDamageClass.fromApiName('special'), MoveDamageClass.special);
      expect(MoveDamageClass.fromApiName('status'), MoveDamageClass.status);
      expect(MoveDamageClass.fromApiName('unknown'), isNull);
    });

    test('formats move slug into display name', () {
      const entry = PokemonMoveEntry(
        slug: 'thunder-punch',
        learnMethod: MoveLearnMethod.machine,
      );
      expect(entry.displayName, 'Thunder Punch');
    });
  });

  group('parsePokemonMovesJson', () {
    test('returns empty list for null or empty input', () {
      expect(parsePokemonMovesJson(null), isEmpty);
      expect(parsePokemonMovesJson(const []), isEmpty);
    });

    test('keeps latest known version group when deduplicating', () {
      final result = parsePokemonMovesJson([
        _moveJson('thunderbolt', [
          _detailJson(
            method: 'level-up',
            versionGroup: 'scarlet-violet',
            level: 36,
          ),
          _detailJson(
            method: 'level-up',
            versionGroup: 'red-blue',
            level: 26,
          ),
          _detailJson(
            method: 'machine',
            versionGroup: 'red-blue',
          ),
          _detailJson(
            method: 'machine',
            versionGroup: 'the-indigo-disk',
          ),
        ]),
      ]);

      expect(result, [
        const PokemonMoveEntry(
          slug: 'thunderbolt',
          learnMethod: MoveLearnMethod.levelUp,
          levelLearnedAt: 36,
          versionGroup: 'scarlet-violet',
        ),
        const PokemonMoveEntry(
          slug: 'thunderbolt',
          learnMethod: MoveLearnMethod.machine,
          versionGroup: 'the-indigo-disk',
        ),
      ]);
    });

    test('falls back to last entry when version group is unknown', () {
      final result = parsePokemonMovesJson([
        _moveJson('quick-attack', [
          _detailJson(
            method: 'level-up',
            versionGroup: 'scarlet-violet',
            level: 4,
          ),
          _detailJson(
            method: 'level-up',
            versionGroup: 'future-gen-10',
            level: 8,
          ),
        ]),
      ]);

      expect(result, [
        const PokemonMoveEntry(
          slug: 'quick-attack',
          learnMethod: MoveLearnMethod.levelUp,
          levelLearnedAt: 8,
          versionGroup: 'future-gen-10',
        ),
      ]);
    });

    test('sorts level-up moves by level asc then slug asc, others by slug asc', () {
      final result = parsePokemonMovesJson([
        _moveJson('zeta-tutor', [
          _detailJson(method: 'tutor', versionGroup: 'sword-shield'),
        ]),
        _moveJson('alpha-tutor', [
          _detailJson(method: 'tutor', versionGroup: 'sword-shield'),
        ]),
        _moveJson('tackle', [
          _detailJson(method: 'level-up', versionGroup: 'scarlet-violet', level: 1),
        ]),
        _moveJson('growl', [
          _detailJson(method: 'level-up', versionGroup: 'scarlet-violet', level: 1),
        ]),
        _moveJson('thunder-wave', [
          _detailJson(method: 'level-up', versionGroup: 'scarlet-violet', level: 12),
        ]),
        _moveJson('volt-tackle', [
          _detailJson(method: 'egg', versionGroup: 'scarlet-violet'),
        ]),
        _moveJson('agility', [
          _detailJson(method: 'machine', versionGroup: 'scarlet-violet'),
        ]),
      ]);

      expect(
        result.map((e) => (e.learnMethod, e.levelLearnedAt, e.slug)).toList(),
        [
          (MoveLearnMethod.levelUp, 1, 'growl'),
          (MoveLearnMethod.levelUp, 1, 'tackle'),
          (MoveLearnMethod.levelUp, 12, 'thunder-wave'),
          (MoveLearnMethod.machine, 0, 'agility'),
          (MoveLearnMethod.egg, 0, 'volt-tackle'),
          (MoveLearnMethod.tutor, 0, 'alpha-tutor'),
          (MoveLearnMethod.tutor, 0, 'zeta-tutor'),
        ],
      );
    });
  });

  group('parseMoveDetailJson', () {
    test('parses full move detail with localized name and effect_chance substitution', () {
      final summary = parseMoveDetailJson(
        {
          'name': 'thunderbolt',
          'type': {'name': 'electric'},
          'damage_class': {'name': 'special'},
          'power': 90,
          'accuracy': 100,
          'pp': 15,
          'effect_chance': 10,
          'names': [
            {
              'name': 'Thunderbolt',
              'language': {'name': 'en'},
            },
            {
              'name': 'Choque do Trovão',
              'language': {'name': 'pt-br'},
            },
          ],
          'effect_entries': [
            {
              'short_effect': 'Has a \$effect_chance% chance\nto paralyze the target.',
              'language': {'name': 'en'},
            },
          ],
        },
        targetLang: 'pt-br',
      );

      expect(summary.slug, 'thunderbolt');
      expect(summary.name, 'Choque do Trovão');
      expect(summary.type, PokemonType.electric);
      expect(summary.damageClass, MoveDamageClass.special);
      expect(summary.power, 90);
      expect(summary.accuracy, 100);
      expect(summary.pp, 15);
      expect(summary.shortEffect, 'Has a 10% chance to paralyze the target.');
    });

    test('handles null power/accuracy and falls back to formatted slug when names missing', () {
      final summary = parseMoveDetailJson({
        'name': 'swords-dance',
        'type': {'name': 'normal'},
        'damage_class': {'name': 'status'},
        'power': null,
        'accuracy': null,
        'pp': 20,
        'names': const <Map<String, dynamic>>[],
        'effect_entries': const <Map<String, dynamic>>[],
      });

      expect(summary.slug, 'swords-dance');
      expect(summary.name, 'Swords Dance');
      expect(summary.type, PokemonType.normal);
      expect(summary.damageClass, MoveDamageClass.status);
      expect(summary.power, isNull);
      expect(summary.accuracy, isNull);
      expect(summary.pp, 20);
      expect(summary.shortEffect, isNull);
    });
  });
}
