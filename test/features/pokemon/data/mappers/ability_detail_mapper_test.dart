import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon/data/mappers/ability_detail_mapper.dart';

void main() {
  group('mapAbilityDetailJson', () {
    test('selects localized name and falls back to formatted slug', () {
      final ptResult = mapAbilityDetailJson(
        {
          'name': 'solar-power',
          'names': [
            {
              'name': 'Solar Power',
              'language': {'name': 'en'},
            },
            {
              'name': 'Poder Solar',
              'language': {'name': 'pt-br'},
            },
          ],
          'effect_entries': const <Map<String, dynamic>>[],
          'pokemon': const <Map<String, dynamic>>[],
        },
        fallbackSlug: 'solar-power',
        targetLang: 'pt-br',
      );
      expect(ptResult.slug, 'solar-power');
      expect(ptResult.displayName, 'Poder Solar');

      final fallbackResult = mapAbilityDetailJson(
        {
          'names': const <Map<String, dynamic>>[],
          'effect_entries': const <Map<String, dynamic>>[],
          'pokemon': const <Map<String, dynamic>>[],
        },
        fallbackSlug: 'shield-dust',
        targetLang: 'pt-br',
      );
      expect(fallbackResult.slug, 'shield-dust');
      expect(fallbackResult.displayName, 'Shield Dust');
    });

    test('uses effect_entries with targetLang then en fallback', () {
      final result = mapAbilityDetailJson(
        {
          'name': 'static',
          'names': const <Map<String, dynamic>>[],
          'effect_entries': [
            {
              'short_effect': 'Has a 30% chance of\nparalyzing attackers.',
              'effect': 'Has a 30% chance\fof paralyzing on contact.',
              'language': {'name': 'en'},
            },
          ],
          'flavor_text_entries': [
            {
              'flavor_text': 'Contact may cause paralysis.',
              'language': {'name': 'en'},
            },
          ],
          'pokemon': const <Map<String, dynamic>>[],
        },
        fallbackSlug: 'static',
        targetLang: 'pt-br',
      );

      expect(result.shortEffect, 'Has a 30% chance of paralyzing attackers.');
      expect(result.effect, 'Has a 30% chance of paralyzing on contact.');
    });

    test('falls back to flavor_text_entries when effect_entries is empty', () {
      final result = mapAbilityDetailJson(
        {
          'name': 'intimidate',
          'names': const <Map<String, dynamic>>[],
          'effect_entries': const <Map<String, dynamic>>[],
          'flavor_text_entries': [
            {
              'flavor_text': 'Lowers the foe’s\nAttack stat.',
              'language': {'name': 'en'},
            },
          ],
          'pokemon': const <Map<String, dynamic>>[],
        },
        fallbackSlug: 'intimidate',
      );

      expect(result.shortEffect, 'Lowers the foe’s Attack stat.');
      expect(result.effect, 'Lowers the foe’s Attack stat.');
    });

    test('parses is_hidden, skips invalid URLs, deduplicates, and sorts by ID', () {
      final result = mapAbilityDetailJson(
        {
          'name': 'chlorophyll',
          'names': const <Map<String, dynamic>>[],
          'effect_entries': const <Map<String, dynamic>>[],
          'pokemon': [
            {
              'is_hidden': true,
              'pokemon': {
                'name': 'bulbasaur',
                'url': 'https://pokeapi.co/api/v2/pokemon/1/',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'odd-missing-id',
                'url': 'https://pokeapi.co/api/v2/pokemon/not-a-number/',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'empty-url',
                'url': '',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'missing-url',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'bulbasaur-dup',
                'url': 'https://pokeapi.co/api/v2/pokemon/1',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'tangrowth',
                'url': 'https://pokeapi.co/api/v2/pokemon/465/',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'oddish',
                'url': 'https://pokeapi.co/api/v2/pokemon/43/',
              },
            },
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'zero-id',
                'url': 'https://pokeapi.co/api/v2/pokemon/0/',
              },
            },
          ],
        },
        fallbackSlug: 'chlorophyll',
      );

      expect(result.pokemon.map((e) => e.pokemonId).toList(), [1, 43, 465]);
      expect(result.pokemon[0].slug, 'bulbasaur');
      expect(result.pokemon[0].isHidden, isTrue);
      expect(result.pokemon[1].slug, 'oddish');
      expect(result.pokemon[1].isHidden, isFalse);
      expect(result.pokemon[2].slug, 'tangrowth');
      expect(result.pokemon[2].displayName, 'Tangrowth');
    });

    test('formats hyphenated pokemon slugs nicely', () {
      final result = mapAbilityDetailJson(
        {
          'name': 'static',
          'names': const <Map<String, dynamic>>[],
          'effect_entries': const <Map<String, dynamic>>[],
          'pokemon': [
            {
              'is_hidden': false,
              'pokemon': {
                'name': 'pikachu-rock-star',
                'url': 'https://pokeapi.co/api/v2/pokemon/10080/',
              },
            },
          ],
        },
        fallbackSlug: 'static',
      );

      expect(result.pokemon.single.displayName, 'Pikachu Rock Star');
    });
  });
}
