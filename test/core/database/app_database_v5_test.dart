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

  test('uses schemaVersion 6', () {
    expect(db.schemaVersion, 6);
  });

  test('cached translations upsert, get, overwrite, and list by pair', () async {
    expect(
      await db.getTranslation(
        fromLang: 'en',
        toLang: 'pt-br',
        sourceText: 'Thunderbolt',
      ),
      isNull,
    );

    await db.upsertTranslation(
      fromLang: 'en',
      toLang: 'pt-br',
      sourceText: 'Thunderbolt',
      translatedText: 'Choque do Trovão',
    );
    await db.upsertTranslation(
      fromLang: 'en',
      toLang: 'pt-br',
      sourceText: 'Blaze',
      translatedText: 'Chama',
    );
    await db.upsertTranslation(
      fromLang: 'en',
      toLang: 'es',
      sourceText: 'Blaze',
      translatedText: 'Mar Llamas',
    );

    expect(
      await db.getTranslation(
        fromLang: 'en',
        toLang: 'pt-br',
        sourceText: 'Thunderbolt',
      ),
      'Choque do Trovão',
    );

    // Overwrite on conflict.
    await db.upsertTranslation(
      fromLang: 'en',
      toLang: 'pt-br',
      sourceText: 'Thunderbolt',
      translatedText: 'Raio',
    );
    expect(
      await db.getTranslation(
        fromLang: 'en',
        toLang: 'pt-br',
        sourceText: 'Thunderbolt',
      ),
      'Raio',
    );

    final ptMap = await db.listTranslationsForPair(
      fromLang: 'en',
      toLang: 'pt-br',
    );
    expect(ptMap, {
      'Thunderbolt': 'Raio',
      'Blaze': 'Chama',
    });
  });

  test('migrates schema v5 to v6 creating cached_translations table', () async {
    await db.close();
    final migratedDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE cached_pokemon_entries (
              id INTEGER NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              types_json TEXT NOT NULL,
              sprite_url TEXT NULL,
              detail_json TEXT NULL,
              cached_at INTEGER NOT NULL
            );
            CREATE TABLE pokemon_name_index (
              id INTEGER NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              localized_name TEXT NOT NULL DEFAULT ''
            );
            CREATE TABLE cached_regional_pokedex_entries (
              region_name TEXT NOT NULL PRIMARY KEY,
              entries_json TEXT NOT NULL,
              cached_at INTEGER NOT NULL
            );
            CREATE TABLE cached_reference_entries (
              category TEXT NOT NULL,
              slug TEXT NOT NULL,
              name TEXT NOT NULL,
              payload_json TEXT NOT NULL,
              cached_at INTEGER NOT NULL,
              PRIMARY KEY (category, slug)
            );
            PRAGMA user_version = 5;
          ''');
        },
      ),
    );
    addTearDown(migratedDb.close);

    await migratedDb.upsertTranslation(
      fromLang: 'en',
      toLang: 'pt-br',
      sourceText: 'Potion',
      translatedText: 'Poção',
    );

    expect(
      await migratedDb.getTranslation(
        fromLang: 'en',
        toLang: 'pt-br',
        sourceText: 'Potion',
      ),
      'Poção',
    );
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
