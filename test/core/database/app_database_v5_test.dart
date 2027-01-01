import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('uses schemaVersion 5', () {
    expect(db.schemaVersion, 5);
  });

  test('upsertSummaries inserts rows and preserves existing detailJson', () async {
    await db.upsertDetail(id: 25, detailJson: '{"id":25,"name":"pikachu"}');

    await db.upsertSummaries([
      (id: 1, name: 'bulbasaur', types: ['grass', 'poison'], spriteUrl: 'u1'),
      (id: 25, name: 'pikachu', types: ['electric'], spriteUrl: 'u25'),
    ]);

    expect(await db.countCachedEntries(), 2);
    expect(await db.countCachedDetails(), 1);
    expect(await db.getCachedDetailIds(), {25});

    final pikachu = await db.getEntry(25);
    expect(pikachu?.name, 'pikachu');
    expect(pikachu?.detailJson, '{"id":25,"name":"pikachu"}');

    await db.clearCachedPokemonEntries();
    expect(await db.countCachedEntries(), 0);
    expect(await db.countCachedDetails(), 0);
  });

  test('reference entries upsert, list, search, and count', () async {
    await db.upsertReferenceEntries([
      (
        category: 'moves',
        slug: 'thunderbolt',
        name: 'Thunderbolt',
        payloadJson: '{"name":"thunderbolt"}',
      ),
      (
        category: 'moves',
        slug: 'flamethrower',
        name: 'Flamethrower',
        payloadJson: '{"name":"flamethrower"}',
      ),
      (
        category: 'items',
        slug: 'poke-ball',
        name: 'Poké Ball',
        payloadJson: '{"name":"poke-ball"}',
      ),
    ]);

    expect(await db.countReferenceEntries('moves'), 2);
    expect(await db.countReferenceEntries('items'), 1);
    expect(await db.countReferenceEntries('abilities'), 0);

    final move = await db.getReferenceEntry(
      category: 'moves',
      slug: 'thunderbolt',
    );
    expect(move?.name, 'Thunderbolt');

    final listed = await db.listReferenceEntries('moves');
    expect(listed.map((e) => e.slug).toList(), ['flamethrower', 'thunderbolt']);

    final matched = await db.searchReferenceEntries(
      category: 'moves',
      query: 'thunder',
    );
    expect(matched.map((e) => e.slug).toList(), ['thunderbolt']);
  });
}
