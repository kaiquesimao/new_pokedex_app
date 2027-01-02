import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';

PokedexCatalogEntry _synthetic({
  required int id,
  required String slug,
  required List<PokemonType> types,
  int generationId = 1,
  int height = 10,
  int weight = 200,
  List<String> eggGroups = const ['monster'],
  List<String> abilities = const ['blaze'],
  bool isLegendary = false,
  bool isMythical = false,
  bool isUltraBeast = false,
  bool isDefault = true,
  bool isMega = false,
}) {
  return PokedexCatalogEntry(
    id: id,
    speciesId: id,
    slug: slug,
    types: types,
    generationId: generationId,
    hp: 50,
    attack: 50,
    defense: 50,
    spAtk: 50,
    spDef: 50,
    speed: 50,
    height: height,
    weight: weight,
    eggGroups: eggGroups,
    abilities: abilities,
    isLegendary: isLegendary,
    isMythical: isMythical,
    isUltraBeast: isUltraBeast,
    isDefault: isDefault,
    isMega: isMega,
  );
}

void main() {
  late PokedexCatalogIndex catalogIndex;

  setUpAll(() {
    final raw = File(kPokedexCatalogIndexAsset).readAsStringSync();
    catalogIndex = PokedexCatalogIndexDataSource.parseJson(raw);
  });

  group('PokedexCatalogFilterEngine.formatSlugLabel', () {
    test('formats PokéAPI slugs into title case labels', () {
      expect(PokedexCatalogFilterEngine.formatSlugLabel('field'), 'Field');
      expect(PokedexCatalogFilterEngine.formatSlugLabel('water-1'), 'Water 1');
      expect(
        PokedexCatalogFilterEngine.formatSlugLabel('solar-power'),
        'Solar Power',
      );
      expect(PokedexCatalogFilterEngine.formatSlugLabel('  '), '');
      expect(
        PokedexCatalogFilterEngine.formatSlugLabel('no--eggs'),
        'No Eggs',
      );
    });
  });

  group('PokemonSpecialCategory', () {
    test('matches corresponding flags on PokedexCatalogEntry', () {
      final legendary = _synthetic(
        id: 1,
        slug: 'leg',
        types: const [PokemonType.psychic],
        isLegendary: true,
      );
      final mythical = _synthetic(
        id: 2,
        slug: 'myth',
        types: const [PokemonType.psychic],
        isMythical: true,
      );
      final ultraBeast = _synthetic(
        id: 3,
        slug: 'ub',
        types: const [PokemonType.rock],
        isUltraBeast: true,
      );

      expect(PokemonSpecialCategory.legendary.matches(legendary), isTrue);
      expect(PokemonSpecialCategory.legendary.matches(mythical), isFalse);
      expect(PokemonSpecialCategory.mythical.matches(mythical), isTrue);
      expect(PokemonSpecialCategory.ultraBeast.matches(ultraBeast), isTrue);
    });
  });

  group('PokedexCatalogFilterEngine (synthetic entries)', () {
    final entries = [
      _synthetic(
        id: 4,
        slug: 'charmander',
        types: const [PokemonType.fire],
        height: 6,
        weight: 85,
        eggGroups: const ['monster', 'dragon'],
        abilities: const ['blaze', 'solar-power'],
      ),
      _synthetic(
        id: 6,
        slug: 'charizard',
        types: const [PokemonType.fire, PokemonType.flying],
        height: 17,
        weight: 905,
        eggGroups: const ['monster', 'dragon'],
        abilities: const ['blaze', 'solar-power'],
      ),
      _synthetic(
        id: 260,
        slug: 'swampert',
        types: const [PokemonType.water, PokemonType.ground],
        generationId: 3,
        height: 15,
        weight: 819,
        eggGroups: const ['monster', 'water1'],
        abilities: const ['torrent', 'damp'],
      ),
      _synthetic(
        id: 143,
        slug: 'snorlax',
        types: const [PokemonType.normal],
        height: 21,
        weight: 4600,
        abilities: const ['immunity', 'thick-fat'],
      ),
      _synthetic(
        id: 150,
        slug: 'mewtwo',
        types: const [PokemonType.psychic],
        height: 20,
        weight: 1220,
        eggGroups: const ['no-eggs'],
        abilities: const ['pressure', 'unnerve'],
        isLegendary: true,
      ),
      _synthetic(
        id: 151,
        slug: 'mew',
        types: const [PokemonType.psychic],
        height: 4,
        weight: 40,
        eggGroups: const ['no-eggs'],
        abilities: const ['synchronize'],
        isMythical: true,
      ),
      _synthetic(
        id: 793,
        slug: 'nihilego',
        types: const [PokemonType.rock, PokemonType.poison],
        generationId: 7,
        height: 12,
        weight: 555,
        eggGroups: const ['no-eggs'],
        abilities: const ['beast-boost'],
        isUltraBeast: true,
      ),
      _synthetic(
        id: 10034,
        slug: 'charizard-mega-x',
        types: const [PokemonType.fire, PokemonType.dragon],
        height: 17,
        weight: 1105,
        eggGroups: const ['monster', 'dragon'],
        abilities: const ['tough-claws'],
        isDefault: false,
        isMega: true,
      ),
    ];

    test('empty query returns default forms only', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(),
      );
      final slugs = result.map((e) => e.slug).toList();
      expect(slugs, isNot(contains('charizard-mega-x')));
      expect(slugs.length, entries.length - 1);
    });

    test('typeFilters enforces AND across dual types', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(
          typeFilters: {PokemonType.fire, PokemonType.flying},
        ),
      );
      expect(result.map((e) => e.slug), ['charizard']);
    });

    test('height and weight buckets filter inclusively at boundaries', () {
      final smallLight = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(
          heightBucket: PokemonHeightBucket.small,
          weightBucket: PokemonWeightBucket.light,
        ),
      );
      expect(smallLight.map((e) => e.slug), ['charmander', 'mew']);

      final largeHeavy = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(
          heightBucket: PokemonHeightBucket.large,
          weightBucket: PokemonWeightBucket.heavy,
        ),
      );
      expect(largeHeavy.map((e) => e.slug), ['snorlax']);
    });

    test('eggGroup and abilitySlug match case-insensitively and trimmed', () {
      final byEggGroup = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(eggGroup: '  WATER1 '),
      );
      expect(byEggGroup.map((e) => e.slug), ['swampert']);

      final byAbility = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(abilitySlug: '  SOLAR-POWER '),
      );
      expect(byAbility.map((e) => e.slug), ['charmander', 'charizard']);
    });

    test('specialCategories uses OR within category group', () {
      final legendOrMyth = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(
          specialCategories: {
            PokemonSpecialCategory.legendary,
            PokemonSpecialCategory.mythical,
          },
        ),
      );
      expect(legendOrMyth.map((e) => e.slug), ['mewtwo', 'mew']);
    });

    test('formCategories returns matching alternate forms only', () {
      final megas = PokedexCatalogFilterEngine.filter(
        entries: entries,
        query: const PokedexCatalogFilterQuery(
          formCategories: {PokemonFormCategory.mega},
        ),
      );
      expect(megas.map((e) => e.slug), ['charizard-mega-x']);
    });
  });

  group('PokedexCatalogFilterEngine (real catalog_index.json)', () {
    test('dual type fire + flying includes Charizard and excludes Charmander', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          typeFilters: {PokemonType.fire, PokemonType.flying},
        ),
      );
      final slugs = result.map((e) => e.slug).toSet();
      expect(slugs, contains('charizard'));
      expect(slugs, contains('moltres'));
      expect(slugs, isNot(contains('charmander')));
    });

    test('generation filter returns only entries from that generation', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(generationId: 2),
      );
      expect(result, isNotEmpty);
      expect(result.every((e) => e.generationId == 2), isTrue);
      expect(result.map((e) => e.slug), contains('lugia'));
      expect(result.map((e) => e.slug), isNot(contains('charizard')));
    });

    test('egg group filter returns matching Pokémon', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(eggGroup: 'dragon'),
      );
      final slugs = result.map((e) => e.slug).toSet();
      expect(slugs, contains('charizard'));
      expect(slugs, contains('dragonite'));
      expect(slugs, isNot(contains('pikachu')));
    });

    test('ability filter returns matching Pokémon', () {
      final result = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(abilitySlug: 'solar-power'),
      );
      final slugs = result.map((e) => e.slug).toSet();
      expect(slugs, contains('charizard'));
      expect(slugs, isNot(contains('bulbasaur')));
    });

    test('special categories filter individually and combined with OR', () {
      final legendary = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          specialCategories: {PokemonSpecialCategory.legendary},
        ),
      );
      final mythical = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          specialCategories: {PokemonSpecialCategory.mythical},
        ),
      );
      final ultraBeast = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          specialCategories: {PokemonSpecialCategory.ultraBeast},
        ),
      );
      final combined = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          specialCategories: {
            PokemonSpecialCategory.legendary,
            PokemonSpecialCategory.mythical,
          },
        ),
      );

      expect(legendary.map((e) => e.slug), contains('mewtwo'));
      expect(legendary.map((e) => e.slug), isNot(contains('mew')));

      expect(mythical.map((e) => e.slug), contains('mew'));
      expect(mythical.map((e) => e.slug), isNot(contains('mewtwo')));

      expect(ultraBeast.map((e) => e.slug), contains('nihilego'));
      expect(ultraBeast.map((e) => e.slug), isNot(contains('mewtwo')));

      final combinedSlugs = combined.map((e) => e.slug).toSet();
      expect(combinedSlugs, containsAll(['mewtwo', 'mew']));
      expect(combinedSlugs, isNot(contains('nihilego')));
      expect(combinedSlugs, isNot(contains('charizard')));
    });

    test('weakness uses stacked defensive type effectiveness', () {
      final weakToGrass = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(weakness: PokemonType.grass),
      );
      final weakToElectric = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(weakness: PokemonType.electric),
      );

      // Swampert is Water/Ground: 4x weak to Grass, immune (0x) to Electric.
      expect(weakToGrass.map((e) => e.slug), contains('swampert'));
      expect(weakToElectric.map((e) => e.slug), isNot(contains('swampert')));
    });

    test('height and weight buckets filter real Pokémon correctly', () {
      final largeHeavy = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          heightBucket: PokemonHeightBucket.large,
          weightBucket: PokemonWeightBucket.heavy,
        ),
      );
      final slugs = largeHeavy.map((e) => e.slug).toSet();
      expect(slugs, contains('snorlax'));
      expect(slugs, isNot(contains('pikachu')));
    });

    test('combines multiple criteria with strict AND', () {
      // Gen 1 + Fire + Flying + Blaze excludes Moltres (no Blaze) and
      // Charmander (not Flying), leaving only Charizard.
      final result = PokedexCatalogFilterEngine.filter(
        entries: catalogIndex.entries,
        query: const PokedexCatalogFilterQuery(
          generationId: 1,
          typeFilters: {PokemonType.fire, PokemonType.flying},
          abilitySlug: 'blaze',
        ),
      );
      expect(result.map((e) => e.slug), ['charizard']);
    });
  });
}
