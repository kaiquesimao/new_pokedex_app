import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_stat_sorter.dart';
import 'package:pokedex_app/features/regions/domain/entities/regional_pokemon.dart';

PokedexCatalogEntry _entry({
  required int id,
  int? speciesId,
  String? slug,
  int hp = 50,
  int attack = 50,
  int defense = 50,
  int spAtk = 50,
  int spDef = 50,
  int speed = 50,
  bool isDefault = true,
}) {
  return PokedexCatalogEntry(
    id: id,
    speciesId: speciesId ?? id,
    slug: slug ?? 'pokemon-$id',
    types: const [PokemonType.normal],
    generationId: 1,
    hp: hp,
    attack: attack,
    defense: defense,
    spAtk: spAtk,
    spDef: spDef,
    speed: speed,
    height: 10,
    weight: 100,
    eggGroups: const [],
    abilities: const [],
    isLegendary: false,
    isMythical: false,
    isUltraBeast: false,
    isDefault: isDefault,
    isMega: false,
  );
}

RegionalPokemon _regional({
  required int regionalNumber,
  required int pokemonId,
  String? name,
}) {
  return RegionalPokemon(
    regionalNumber: regionalNumber,
    pokemonId: pokemonId,
    name: name ?? 'pokemon-$pokemonId',
    types: const [PokemonType.normal],
  );
}

void main() {
  group('PokedexStatSorter (synthetic)', () {
    late PokedexCatalogIndex index;

    setUp(() {
      index = PokedexCatalogIndex(
        entries: [
          _entry(
            id: 1,
            slug: 'tank',
            hp: 120,
            attack: 40,
            defense: 110,
            spAtk: 30,
            spDef: 130,
            speed: 20,
          ), // bst 450
          _entry(
            id: 2,
            slug: 'striker',
            hp: 70,
            attack: 140,
            defense: 60,
            spAtk: 80,
            spDef: 60,
            speed: 110,
          ), // bst 520
          _entry(
            id: 3,
            slug: 'mage',
            hp: 60,
            defense: 60,
            spAtk: 150,
            spDef: 90,
            speed: 110,
          ), // bst 520
          _entry(
            id: 4,
            slug: 'glass',
            hp: 40,
            attack: 90,
            defense: 30,
            spAtk: 60,
            spDef: 30,
            speed: 160,
          ), // bst 410
          _entry(
            id: 10050,
            speciesId: 50,
            slug: 'form-only',
            hp: 95,
            attack: 95,
            defense: 95,
            spAtk: 95,
            spDef: 95,
            speed: 95,
            isDefault: false,
          ), // bst 570
        ],
        eggGroups: const [],
        abilities: const [],
      );
    });

    test('isStatSort returns true for non-null keys and false for null', () {
      expect(PokedexStatSorter.isStatSort(null), isFalse);
      for (final key in PokedexStatSortKey.values) {
        expect(PokedexStatSorter.isStatSort(key), isTrue);
      }
    });

    test('statValueFor returns exact stat or BST for every key', () {
      final entry = index.byId(2)!;
      expect(entry.statValueFor(PokedexStatSortKey.bstDesc), 520);
      expect(entry.statValueFor(PokedexStatSortKey.bstAsc), 520);
      expect(entry.statValueFor(PokedexStatSortKey.hpDesc), 70);
      expect(entry.statValueFor(PokedexStatSortKey.attackDesc), 140);
      expect(entry.statValueFor(PokedexStatSortKey.defenseDesc), 60);
      expect(entry.statValueFor(PokedexStatSortKey.spAtkDesc), 80);
      expect(entry.statValueFor(PokedexStatSortKey.spDefDesc), 60);
      expect(entry.statValueFor(PokedexStatSortKey.speedDesc), 110);
    });

    test('sorts IDs by every stat key and breaks ties by id ascending', () {
      final ids = [4, 3, 2, 1];

      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.bstDesc,
          index: index,
        ),
        [2, 3, 1, 4], // 520 (id 2 < id 3), 450, 410
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.bstAsc,
          index: index,
        ),
        [4, 1, 2, 3], // 410, 450, 520 (id 2 < id 3)
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.hpDesc,
          index: index,
        ),
        [1, 2, 3, 4],
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.attackDesc,
          index: index,
        ),
        [2, 4, 3, 1],
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.defenseDesc,
          index: index,
        ),
        [1, 2, 3, 4], // 110, 60 (id 2 < id 3), 30
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.spAtkDesc,
          index: index,
        ),
        [3, 2, 4, 1],
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.spDefDesc,
          index: index,
        ),
        [1, 3, 2, 4],
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.speedDesc,
          index: index,
        ),
        [4, 2, 3, 1], // 160, 110 (id 2 < id 3), 20
      );

      // Original list must not be mutated.
      expect(ids, [4, 3, 2, 1]);
    });

    test('missing IDs always sink to the end even on bstAsc', () {
      final ids = [999, 4, 777, 1, 888, 2];

      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.bstDesc,
          index: index,
        ),
        [2, 1, 4, 777, 888, 999],
      );
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: ids,
          sortKey: PokedexStatSortKey.bstAsc,
          index: index,
        ),
        [4, 1, 2, 777, 888, 999],
      );
    });

    test('metricValue resolves by id, falls back to speciesId, else null', () {
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 1,
          sortKey: PokedexStatSortKey.hpDesc,
          index: index,
        ),
        120,
      );
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 50,
          sortKey: PokedexStatSortKey.bstDesc,
          index: index,
        ),
        570,
      );
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 99999,
          sortKey: PokedexStatSortKey.speedDesc,
          index: index,
        ),
        isNull,
      );
    });

    test(
      'sortRegionalByStat resolves byId/bySpeciesId and tie-breaks by regionalNumber',
      () {
        final items = [
          _regional(regionalNumber: 30, pokemonId: 999), // missing
          _regional(regionalNumber: 20, pokemonId: 2), // bst 520
          _regional(regionalNumber: 10, pokemonId: 3), // bst 520
          _regional(regionalNumber: 25, pokemonId: 888), // missing
          _regional(regionalNumber: 40, pokemonId: 4), // bst 410
          _regional(regionalNumber: 5, pokemonId: 50), // speciesId -> 570
        ];

        final desc = PokedexStatSorter.sortRegionalByStat(
          items: items,
          sortKey: PokedexStatSortKey.bstDesc,
          index: index,
        );
        expect(desc.map((e) => e.pokemonId).toList(), [50, 3, 2, 4, 888, 999]);

        final asc = PokedexStatSorter.sortRegionalByStat(
          items: items,
          sortKey: PokedexStatSortKey.bstAsc,
          index: index,
        );
        expect(asc.map((e) => e.pokemonId).toList(), [4, 3, 2, 50, 888, 999]);

        // Input list must not be mutated.
        expect(items.first.pokemonId, 999);
      },
    );

    test(
      'sortRegionalByStat tie-breaks equal regionalNumber and stat by pokemonId',
      () {
        final tiedIndex = PokedexCatalogIndex(
          entries: [
            _entry(id: 10, hp: 80),
            _entry(id: 5, hp: 80),
          ],
          eggGroups: const [],
          abilities: const [],
        );
        final items = [
          _regional(regionalNumber: 1, pokemonId: 10),
          _regional(regionalNumber: 1, pokemonId: 5),
        ];

        final sorted = PokedexStatSorter.sortRegionalByStat(
          items: items,
          sortKey: PokedexStatSortKey.hpDesc,
          index: tiedIndex,
        );
        expect(sorted.map((e) => e.pokemonId).toList(), [5, 10]);
      },
    );

    test('handles empty inputs gracefully', () {
      expect(
        PokedexStatSorter.sortIdsByStat(
          ids: const [],
          sortKey: PokedexStatSortKey.bstDesc,
          index: index,
        ),
        isEmpty,
      );
      expect(
        PokedexStatSorter.sortRegionalByStat(
          items: const [],
          sortKey: PokedexStatSortKey.hpDesc,
          index: index,
        ),
        isEmpty,
      );
    });
  });

  group('PokedexStatSorter (real catalog_index.json)', () {
    late PokedexCatalogIndex index;
    late List<int> allIds;

    setUpAll(() {
      final raw = File(kPokedexCatalogIndexAsset).readAsStringSync();
      index = PokedexCatalogIndexDataSource.parseJson(raw);
      allIds = index.entries.map((e) => e.id).toList(growable: false);
    });

    test('every sort key orders the entire catalog monotonically', () {
      for (final key in PokedexStatSortKey.values) {
        final sorted = PokedexStatSorter.sortIdsByStat(
          ids: allIds,
          sortKey: key,
          index: index,
        );
        expect(sorted.length, allIds.length);

        for (var i = 1; i < sorted.length; i++) {
          final prev = index.byId(sorted[i - 1])!.statValueFor(key);
          final curr = index.byId(sorted[i])!.statValueFor(key);
          if (key.isAscending) {
            expect(curr, greaterThanOrEqualTo(prev));
          } else {
            expect(curr, lessThanOrEqualTo(prev));
          }
          if (prev == curr) {
            expect(sorted[i], greaterThan(sorted[i - 1]));
          }
        }
      }
    });

    test('known iconic leaders and lows appear at the expected ends', () {
      final byHp = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.hpDesc,
        index: index,
      );
      // Blissey (#242, HP 255) leads all Pokémon in base HP.
      expect(byHp.first, 242);
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 242,
          sortKey: PokedexStatSortKey.hpDesc,
          index: index,
        ),
        255,
      );
      // Shedinja (#292, HP 1) is the lowest HP Pokémon.
      expect(byHp.last, 292);
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 292,
          sortKey: PokedexStatSortKey.hpDesc,
          index: index,
        ),
        1,
      );

      final byDefense = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.defenseDesc,
        index: index,
      );
      // Eternatus Eternamax (Defense 250) leads, with Shuckle (#213, 230) in top 5.
      expect(index.byId(byDefense.first)!.defense, greaterThanOrEqualTo(230));
      final topDefenseSlugs = byDefense
          .take(5)
          .map((id) => index.byId(id)!.slug)
          .toList();
      expect(topDefenseSlugs, contains('shuckle'));

      final bySpDef = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.spDefDesc,
        index: index,
      );
      final topSpDefSlugs = bySpDef
          .take(5)
          .map((id) => index.byId(id)!.slug)
          .toList();
      expect(topSpDefSlugs, contains('shuckle'));

      final bySpeed = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.speedDesc,
        index: index,
      );
      // Regieleki (#894, Speed 200) leads all Pokémon in base Speed.
      expect(bySpeed.first, 894);
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 894,
          sortKey: PokedexStatSortKey.speedDesc,
          index: index,
        ),
        200,
      );

      final byBstDesc = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.bstDesc,
        index: index,
      );
      final byBstAsc = PokedexStatSorter.sortIdsByStat(
        ids: allIds,
        sortKey: PokedexStatSortKey.bstAsc,
        index: index,
      );
      expect(
        index.byId(byBstDesc.first)!.bst,
        greaterThanOrEqualTo(720),
      );
      // Wishiwashi Solo (#746, BST 175) is the lowest BST Pokémon.
      expect(byBstAsc.first, 746);
      expect(
        PokedexStatSorter.metricValue(
          pokemonId: 746,
          sortKey: PokedexStatSortKey.bstAsc,
          index: index,
        ),
        175,
      );
      // Missing ID still sorts after the highest BST entry on bstAsc.
      final withMissing = PokedexStatSorter.sortIdsByStat(
        ids: [999999, ...allIds],
        sortKey: PokedexStatSortKey.bstAsc,
        index: index,
      );
      expect(withMissing.first, 746);
      expect(withMissing.last, 999999);
    });
  });
}
