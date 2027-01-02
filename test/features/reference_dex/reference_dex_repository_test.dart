import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/special_moves_catalog.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/reference_dex/data/reference_dex_repository.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('formatReferenceSlug', () {
    test('formats hyphenated slugs to title case', () {
      expect(formatReferenceSlug('thunder-punch'), 'Thunder Punch');
      expect(formatReferenceSlug('  solar-power  '), 'Solar Power');
      expect(formatReferenceSlug(''), '');
    });
  });

  group('ReferenceDexRepository caching', () {
    test('fetches list once and serves subsequent calls from Drift', () async {
      var fetchCount = 0;
      final repo = ReferenceDexRepository(db, (path) async {
        fetchCount++;
        expect(path, '/move?limit=1000');
        return {
          'results': [
            {'name': 'thunderbolt', 'url': 'https://pokeapi.co/api/v2/move/85/'},
            {'name': 'flamethrower', 'url': 'https://pokeapi.co/api/v2/move/53/'},
            {'name': 'thunderbolt', 'url': 'https://pokeapi.co/api/v2/move/85/'},
          ],
        };
      });

      final first = await repo.getList(ReferenceDexCategory.moves);
      final second = await repo.getList(ReferenceDexCategory.moves);

      expect(fetchCount, 1);
      final slugs = first.map((e) => e.slug).toSet();
      expect(slugs, containsAll(['flamethrower', 'thunderbolt']));
      expect(slugs, containsAll(allGMaxMoves.map((m) => m.slug)));
      expect(first.length, 2 + allGMaxMoves.length);
      expect(second, first);
    });

    test('uses correct PokéAPI paths for items and abilities', () async {
      final paths = <String>[];
      final repo = ReferenceDexRepository(db, (path) async {
        paths.add(path);
        return {
          'results': [
            {'name': 'sample', 'url': 'https://pokeapi.co/api/v2/item/1/'},
          ],
        };
      });

      await repo.getList(ReferenceDexCategory.items);
      await repo.getList(ReferenceDexCategory.abilities);

      expect(paths, ['/item?limit=2500', '/ability?limit=500']);
    });

    test('falls back to stale cached list when offline', () async {
      final staleTime = DateTime.now().subtract(
        AppDatabase.cacheTtl + const Duration(days: 1),
      );
      await db
          .into(db.cachedReferenceEntries)
          .insert(
            CachedReferenceEntriesCompanion(
              category: const Value('moves'),
              slug: const Value('quick-attack'),
              name: const Value('Quick Attack'),
              payloadJson: const Value(
                '{"slug":"quick-attack","name":"Quick Attack"}',
              ),
              cachedAt: Value(staleTime),
            ),
          );

      final repo = ReferenceDexRepository(db, (_) async {
        throw const NetworkException(loadTarget: ApiLoadTarget.move);
      });

      final result = await repo.getList(ReferenceDexCategory.moves);
      expect(
        result,
        contains(
          const ReferenceListItem(
            slug: 'quick-attack',
            displayName: 'Quick Attack',
          ),
        ),
      );
      expect(
        result.map((e) => e.slug),
        containsAll(allGMaxMoves.map((m) => m.slug)),
      );
    });

    test('resolves G-Max move detail without network call', () async {
      var fetchCount = 0;
      final repo = ReferenceDexRepository(db, (_) async {
        fetchCount++;
        throw StateError('Should not fetch G-Max move from network');
      });

      final en = await repo.getMoveDetail('g-max-wildfire');
      final pt = await repo.getMoveDetail(
        'g-max-wildfire',
        targetLang: 'pt-br',
      );

      expect(fetchCount, 0);
      expect(en.name, 'G-Max Wildfire');
      expect(en.type, PokemonType.fire);
      expect(en.learnedByPokemon.single.id, 10196);
      expect(pt.name, 'Incêndio G-Max');
      expect(pt.learnedByPokemon.single.id, 10196);
    });

    test('enriches signature Z-Move learnedByPokemon and PT-BR copy', () async {
      final repo = ReferenceDexRepository(db, (path) async {
        expect(path, '/move/catastropika');
        return {
          'name': 'catastropika',
          'power': 210,
          'pp': 1,
          'priority': 0,
          'type': {'name': 'electric'},
          'damage_class': {'name': 'physical'},
          'names': [
            {
              'name': 'Catastropika',
              'language': {'name': 'en'},
            },
          ],
          'effect_entries': [
            {
              'short_effect': 'Pikachu Z-Move.',
              'effect': 'Pikachu Z-Move from Volt Tackle.',
              'language': {'name': 'en'},
            },
          ],
          'learned_by_pokemon': const <dynamic>[],
        };
      });

      final en = await repo.getMoveDetail('catastropika');
      expect(en.learnedByPokemon, const [
        ReferencePokemonRef(id: 25, slug: 'pikachu'),
      ]);

      final pt = await repo.getMoveDetail('catastropika', targetLang: 'pt-br');
      expect(pt.learnedByPokemon, const [
        ReferencePokemonRef(id: 25, slug: 'pikachu'),
      ]);
      expect(pt.shortEffect, signatureZMoveBySlug('catastropika')!.shortEffectPt);
      expect(pt.effect, signatureZMoveBySlug('catastropika')!.effectPt);
    });

    test('caches move detail and falls back to stale cache when offline', () async {
      var fetchCount = 0;
      final repo = ReferenceDexRepository(db, (path) async {
        fetchCount++;
        expect(path, '/move/thunderbolt');
        return {
          'name': 'thunderbolt',
          'power': 90,
          'accuracy': 100,
          'pp': 15,
          'priority': 0,
          'effect_chance': 10,
          'type': {'name': 'electric'},
          'damage_class': {'name': 'special'},
          'names': [
            {
              'name': 'Thunderbolt',
              'language': {'name': 'en'},
            },
          ],
          'effect_entries': [
            {
              'effect':
                  r'Inflicts regular damage. Has a $effect_chance% chance to paralyze.',
              'short_effect': r'Has a $effect_chance% chance to paralyze.',
              'language': {'name': 'en'},
            },
          ],
          'learned_by_pokemon': [
            {'name': 'raichu', 'url': 'https://pokeapi.co/api/v2/pokemon/26/'},
            {'name': 'pikachu', 'url': 'https://pokeapi.co/api/v2/pokemon/25/'},
          ],
        };
      });

      final first = await repo.getMoveDetail('thunderbolt');
      final second = await repo.getMoveDetail('thunderbolt');

      expect(fetchCount, 1);
      expect(first.name, 'Thunderbolt');
      expect(second, first);

      // Mark cached entry stale and simulate offline failure.
      final staleTime = DateTime.now().subtract(
        AppDatabase.cacheTtl + const Duration(days: 2),
      );
      await (db.update(db.cachedReferenceEntries)
            ..where(
              (t) =>
                  t.category.equals(ReferenceDexRepository.moveDetailCategory),
            ))
          .write(CachedReferenceEntriesCompanion(cachedAt: Value(staleTime)));

      final offlineRepo = ReferenceDexRepository(db, (_) async {
        throw const NetworkException(loadTarget: ApiLoadTarget.move);
      });

      final fallback = await offlineRepo.getMoveDetail('thunderbolt');
      expect(fallback.name, 'Thunderbolt');
      expect(fallback.power, 90);
    });

    test('caches item detail and rethrows when offline with no cache', () async {
      final offlineRepo = ReferenceDexRepository(db, (_) async {
        throw const NetworkException(loadTarget: ApiLoadTarget.item);
      });

      await expectLater(
        () => offlineRepo.getItemDetail('potion'),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('parseMoveDetailPayload', () {
    test(
      'substitutes effect_chance and deduplicates/sorts learned_by_pokemon',
      () {
        final detail = ReferenceDexRepository.parseMoveDetailPayload({
          'name': 'flamethrower',
          'type': {'name': 'fire'},
          'damage_class': {'name': 'special'},
          'power': 90,
          'accuracy': 100,
          'pp': 15,
          'priority': 1,
          'effect_chance': 10,
          'names': [
            {
              'name': 'Flamethrower',
              'language': {'name': 'en'},
            },
          ],
          'effect_entries': [
            {
              'effect':
                  'Inflicts damage.\nHas a \$effect_chance% chance to burn.',
              'short_effect': r'Has a $effect_chance% chance to burn.',
              'language': {'name': 'en'},
            },
          ],
          'learned_by_pokemon': [
            {'name': 'charizard', 'url': 'https://pokeapi.co/api/v2/pokemon/6/'},
            {'name': 'charmander', 'url': 'https://pokeapi.co/api/v2/pokemon/4/'},
            {'name': 'charizard', 'url': 'https://pokeapi.co/api/v2/pokemon/6/'},
            {'name': 'invalid', 'url': 'https://pokeapi.co/api/v2/pokemon/abc/'},
          ],
        });

        expect(detail.slug, 'flamethrower');
        expect(detail.name, 'Flamethrower');
        expect(detail.type, PokemonType.fire);
        expect(detail.damageClass, MoveDamageClass.special);
        expect(detail.power, 90);
        expect(detail.accuracy, 100);
        expect(detail.pp, 15);
        expect(detail.priority, 1);
        expect(detail.shortEffect, 'Has a 10% chance to burn.');
        expect(detail.effect, 'Inflicts damage. Has a 10% chance to burn.');
        expect(detail.learnedByPokemon, const [
          ReferencePokemonRef(id: 4, slug: 'charmander'),
          ReferencePokemonRef(id: 6, slug: 'charizard'),
        ]);
      },
    );

    test('falls back to flavor_text_entries when effect_entries is empty', () {
      final detail = ReferenceDexRepository.parseMoveDetailPayload({
        'name': 'splash',
        'effect_entries': const <dynamic>[],
        'flavor_text_entries': [
          {
            'flavor_text': 'The user just flops\nand splashes around.',
            'language': {'name': 'en'},
          },
        ],
      });

      expect(detail.slug, 'splash');
      expect(detail.name, 'Splash');
      expect(detail.shortEffect, 'The user just flops and splashes around.');
      expect(detail.effect, 'The user just flops and splashes around.');
    });
  });

  group('parseItemDetailPayload', () {
    test('parses sprite, category, cost, effect, and held_by_pokemon', () {
      final detail = ReferenceDexRepository.parseItemDetailPayload({
        'name': 'leftovers',
        'cost': 4000,
        'category': {'name': 'held-items'},
        'sprites': {
          'default':
              'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/leftovers.png',
        },
        'names': [
          {
            'name': 'Leftovers',
            'language': {'name': 'en'},
          },
        ],
        'effect_entries': [
          {
            'short_effect': 'Restores 1/16 max HP each turn.',
            'effect': 'Held: Restores 1/16 max HP at the end of each turn.',
            'language': {'name': 'en'},
          },
        ],
        'held_by_pokemon': [
          {
            'pokemon': {
              'name': 'snorlax',
              'url': 'https://pokeapi.co/api/v2/pokemon/143/',
            },
          },
          {
            'pokemon': {
              'name': 'munchlax',
              'url': 'https://pokeapi.co/api/v2/pokemon/446/',
            },
          },
          {
            'pokemon': {
              'name': 'snorlax',
              'url': 'https://pokeapi.co/api/v2/pokemon/143/',
            },
          },
        ],
      });

      expect(detail.slug, 'leftovers');
      expect(detail.name, 'Leftovers');
      expect(detail.category, 'Held Items');
      expect(detail.cost, 4000);
      expect(
        detail.spriteUrl,
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/leftovers.png',
      );
      expect(detail.shortEffect, 'Restores 1/16 max HP each turn.');
      expect(detail.heldByPokemon, const [
        ReferencePokemonRef(id: 143, slug: 'snorlax'),
        ReferencePokemonRef(id: 446, slug: 'munchlax'),
      ]);
    });

    test('falls back to flavor_text_entries when effect_entries is absent', () {
      final detail = ReferenceDexRepository.parseItemDetailPayload({
        'name': 'potion',
        'cost': 200,
        'category': {'name': 'healing'},
        'flavor_text_entries': [
          {
            'flavor_text': 'A spray-type medicine\fthat restores 20 HP.',
            'language': {'name': 'en'},
          },
        ],
      });

      expect(detail.name, 'Potion');
      expect(detail.shortEffect, 'A spray-type medicine that restores 20 HP.');
      expect(detail.effect, 'A spray-type medicine that restores 20 HP.');
      expect(detail.heldByPokemon, isEmpty);
    });
  });

  group('ReferenceDexRepository machine translation', () {
    test('translates move name and effects in pt-br when no official entry', () async {
      final translations = <String, String>{
        'Thunderbolt': 'Choque do Trovão',
        'Has a 10% chance to paralyze.': 'Tem 10% de chance de paralisar.',
        'Inflicts damage. Has a 10% chance to paralyze.':
            'Causa dano. Tem 10% de chance de paralisar.',
      };
      final mt = DriftMachineTranslationBackend(
        db,
        translateFn: (text, from, to) async => translations[text] ?? text,
      );
      final repo = ReferenceDexRepository(
        db,
        (_) async => {
          'name': 'thunderbolt',
          'effect_chance': 10,
          'names': [
            {
              'name': 'Thunderbolt',
              'language': {'name': 'en'},
            },
          ],
          'effect_entries': [
            {
              'effect':
                  r'Inflicts damage. Has a $effect_chance% chance to paralyze.',
              'short_effect': r'Has a $effect_chance% chance to paralyze.',
              'language': {'name': 'en'},
            },
          ],
        },
        machineTranslation: mt,
      );

      final detail = await repo.getMoveDetail('thunderbolt', targetLang: 'pt-br');
      expect(detail.name, 'Choque do Trovão');
      expect(detail.shortEffect, 'Tem 10% de chance de paralisar.');
      expect(detail.effect, 'Causa dano. Tem 10% de chance de paralisar.');
      expect(
        await db.getTranslation(
          fromLang: 'en',
          toLang: 'pt-br',
          sourceText: 'Thunderbolt',
        ),
        'Choque do Trovão',
      );
    });

    test('translates cached EN item detail into pt-br including category', () async {
      var fetches = 0;
      final translations = <String, String>{
        'Potion': 'Poção',
        'Healing': 'Cura',
        'Restores 20 HP.': 'Restaura 20 HP.',
      };
      final mt = DriftMachineTranslationBackend(
        db,
        translateFn: (text, from, to) async => translations[text] ?? text,
      );
      final repo = ReferenceDexRepository(
        db,
        (_) async {
          fetches++;
          return {
            'name': 'potion',
            'cost': 200,
            'category': {'name': 'healing'},
            'names': [
              {
                'name': 'Potion',
                'language': {'name': 'en'},
              },
            ],
            'effect_entries': [
              {
                'short_effect': 'Restores 20 HP.',
                'effect': 'Restores 20 HP.',
                'language': {'name': 'en'},
              },
            ],
          };
        },
        machineTranslation: mt,
      );

      // First call populates Drift cache in EN.
      final en = await repo.getItemDetail('potion');
      expect(en.name, 'Potion');
      expect(fetches, 1);

      // Second call in PT-BR reuses cached JSON and translates name, category, effects.
      final pt = await repo.getItemDetail('potion', targetLang: 'pt-br');
      expect(fetches, 1);
      expect(pt.name, 'Poção');
      expect(pt.category, 'Cura');
      expect(pt.shortEffect, 'Restaura 20 HP.');
      expect(pt.effect, 'Restaura 20 HP.');
    });

    test('referenceLocalizedLabelProvider and cachedTranslationsMapProvider work', () async {
      final mt = DriftMachineTranslationBackend(
        db,
        translateFn: (text, from, to) async => 'MT:$text',
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          machineTranslationBackendProvider.overrideWithValue(mt),
        ],
      );
      addTearDown(container.dispose);

      final label = await container.read(
        referenceLocalizedLabelProvider((
          fallbackName: 'Rare Candy',
          targetLang: 'pt-br',
        )).future,
      );
      expect(label, 'MT:Rare Candy');

      final map = await container.read(
        cachedTranslationsMapProvider('pt-br').future,
      );
      expect(map['Rare Candy'], 'MT:Rare Candy');
    });
  });
}
