import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/services/daily_challenge_picker.dart';

void main() {
  late List<GameCatalogEntry> catalog;

  setUpAll(() {
    final raw = File('assets/game/catalog-v1.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final entries = json['entries'] as List<dynamic>;
    catalog = entries.map((entry) {
      final value = entry as Map<String, dynamic>;
      final difficulty = switch (value['difficulty']) {
        'easy' => DifficultyBand.easy,
        'medium' => DifficultyBand.medium,
        _ => DifficultyBand.hard,
      };
      return GameCatalogEntry(
        speciesId: value['id'] as int,
        name: value['label'] as String,
        difficulty: difficulty,
        spriteUrl: value['spriteUrl'] as String?,
      );
    }).toList();
  });

  test('matches Cloudflare Worker chooseDailyChallenge fixtures exactly', () {
    final fixtures = <String, ({int targetId, String targetName, List<int> options})>{
      '2026-01-01': (
        targetId: 645,
        targetName: 'Landorus-Incarnate',
        options: [645, 406, 70, 798],
      ),
      '2026-09-17': (
        targetId: 468,
        targetName: 'Togekiss',
        options: [468, 825, 435, 427],
      ),
      '2026-10-10': (
        targetId: 319,
        targetName: 'Sharpedo',
        options: [449, 17, 319, 283],
      ),
      '2026-12-25': (
        targetId: 6,
        targetName: 'Charizard',
        options: [491, 137, 487, 6],
      ),
    };

    for (final entry in fixtures.entries) {
      final result = chooseDailyChallenge(entry.key, catalog);
      expect(
        result.target.speciesId,
        entry.value.targetId,
        reason: 'Target ID mismatch for ${entry.key}',
      );
      expect(
        result.target.name,
        entry.value.targetName,
        reason: 'Target name mismatch for ${entry.key}',
      );
      expect(
        result.options.map((o) => o.speciesId).toList(),
        entry.value.options,
        reason: 'Options order mismatch for ${entry.key}',
      );
    }
  });

  test('is deterministic for same dateKey and varies across dates', () {
    final a = chooseDailyChallenge('2026-10-10', catalog);
    final b = chooseDailyChallenge('2026-10-10', catalog);
    final c = chooseDailyChallenge('2026-10-11', catalog);

    expect(a.target.speciesId, b.target.speciesId);
    expect(
      a.options.map((o) => o.speciesId).toList(),
      b.options.map((o) => o.speciesId).toList(),
    );
    expect(a.options.map((o) => o.speciesId).toSet().length, 4);
    expect(a.options.any((o) => o.speciesId == a.target.speciesId), isTrue);
    expect(a.target.speciesId, isNot(equals(c.target.speciesId)));
  });

  test('differs from unsorted catalog input order', () {
    final reversed = catalog.reversed.toList();
    final normalResult = chooseDailyChallenge('2026-10-10', catalog);
    final reversedResult = chooseDailyChallenge('2026-10-10', reversed);
    expect(normalResult.target.speciesId, reversedResult.target.speciesId);
    expect(
      normalResult.options.map((o) => o.speciesId).toList(),
      reversedResult.options.map((o) => o.speciesId).toList(),
    );
  });
}
