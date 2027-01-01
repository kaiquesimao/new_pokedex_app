import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';

void main() {
  group('PokedexCatalogIndexDataSource.parseJson', () {
    test('parses real bundled catalog_index.json asset', () {
      final raw = File(kPokedexCatalogIndexAsset).readAsStringSync();
      final index = PokedexCatalogIndexDataSource.parseJson(raw);

      expect(index.entries.length, greaterThanOrEqualTo(1025));
      expect(index.eggGroups.length, greaterThanOrEqualTo(15));
      expect(index.abilities.length, greaterThanOrEqualTo(300));

      final charizard = index.byId(6);
      expect(charizard, isNotNull);
      expect(charizard!.slug, 'charizard');
      expect(charizard.types, [PokemonType.fire, PokemonType.flying]);
      expect(charizard.bst, 534);
      expect(charizard.generationId, 1);
      expect(charizard.abilities, contains('blaze'));
      expect(charizard.isDefault, isTrue);
      expect(charizard.isMega, isFalse);

      final mewtwo = index.byId(150);
      expect(mewtwo?.isLegendary, isTrue);

      final mew = index.byId(151);
      expect(mew?.isMythical, isTrue);

      final nihilego = index.byId(793);
      expect(nihilego?.isUltraBeast, isTrue);

      final megaCount = index.entries.where((e) => e.isMega).length;
      expect(megaCount, greaterThan(40));

      final pikachu = index.bySlug('pikachu');
      expect(pikachu?.id, 25);
      expect(pikachu?.speciesId, 25);
      expect(index.bySpeciesId(25)?.id, 25);
    });

    test('throws FormatException on invalid JSON root', () {
      expect(
        () => PokedexCatalogIndexDataSource.parseJson('[]'),
        throwsFormatException,
      );
    });
  });
}
