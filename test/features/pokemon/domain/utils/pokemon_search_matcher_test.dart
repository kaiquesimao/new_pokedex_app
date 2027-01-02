import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';

void main() {
  group('PokemonSearchCandidate', () {
    test('prefers localizedName over formatted slug', () {
      const withLocalized = PokemonSearchCandidate(
        pokemonId: 6,
        slug: 'charizard',
        localizedName: 'Charizard PT',
      );
      const withoutLocalized = PokemonSearchCandidate(
        pokemonId: 122,
        slug: 'mr-mime',
      );

      expect(withLocalized.displayName, 'Charizard PT');
      expect(withoutLocalized.displayName, 'Mr Mime');
    });

    test('displayNumber prefers regionalNumber when present', () {
      const regional = PokemonSearchCandidate(
        pokemonId: 152,
        slug: 'chikorita',
        regionalNumber: 1,
      );
      const nationalOnly = PokemonSearchCandidate(
        pokemonId: 25,
        slug: 'pikachu',
      );

      expect(regional.displayNumber, 1);
      expect(nationalOnly.displayNumber, 25);
    });
  });

  group('PokemonSearchMatcher.parseNumericQuery', () {
    test('parses valid positive numeric queries with optional # and padding', () {
      expect(PokemonSearchMatcher.parseNumericQuery('25'), 25);
      expect(PokemonSearchMatcher.parseNumericQuery('#25'), 25);
      expect(PokemonSearchMatcher.parseNumericQuery('#0025'), 25);
      expect(PokemonSearchMatcher.parseNumericQuery('0025'), 25);
      expect(PokemonSearchMatcher.parseNumericQuery(' 025 '), 25);
      expect(PokemonSearchMatcher.parseNumericQuery('# 007 '), 7);
    });

    test('returns null for empty, zero, negative, or non-numeric queries', () {
      expect(PokemonSearchMatcher.parseNumericQuery(''), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('   '), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('0'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('000'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('#0'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('-5'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('pika'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('25a'), isNull);
      expect(PokemonSearchMatcher.parseNumericQuery('##25'), isNull);
    });
  });

  group('PokemonSearchMatcher.match', () {
    test('ranks exact number > prefix number > exact name > prefix name > contains name', () {
      const candidates = [
        PokemonSearchCandidate(
          pokemonId: 901,
          slug: 'contains-25',
          localizedName: 'Mega25mon',
        ),
        PokemonSearchCandidate(
          pokemonId: 902,
          slug: 'prefix-25-name',
          localizedName: '25mon',
        ),
        PokemonSearchCandidate(
          pokemonId: 903,
          slug: 'exact-25-name',
          localizedName: '25',
        ),
        PokemonSearchCandidate(
          pokemonId: 251,
          slug: 'celebi',
          localizedName: 'Celebi',
        ),
        PokemonSearchCandidate(
          pokemonId: 250,
          slug: 'ho-oh',
          localizedName: 'Ho-Oh',
        ),
        PokemonSearchCandidate(
          pokemonId: 25,
          slug: 'pikachu',
          localizedName: 'Pikachu',
        ),
      ];

      final results = PokemonSearchMatcher.match(
        candidates: candidates,
        query: '25',
      );

      expect(
        results.map((c) => c.pokemonId).toList(),
        [25, 250, 251, 903, 902, 901],
      );
    });

    test('ranks exact name > prefix name > contains name with displayNumber tie-break', () {
      const candidates = [
        PokemonSearchCandidate(
          pokemonId: 172,
          slug: 'pichu',
          localizedName: 'Mega Pika',
        ),
        PokemonSearchCandidate(
          pokemonId: 50,
          slug: 'pikachu-rock-star',
          localizedName: 'Pikachu Rock Star',
        ),
        PokemonSearchCandidate(
          pokemonId: 25,
          slug: 'pikachu',
          localizedName: 'Pikachu',
        ),
        PokemonSearchCandidate(
          pokemonId: 26,
          slug: 'raichu-pika',
          localizedName: 'Raichu Pika',
        ),
      ];

      final results = PokemonSearchMatcher.match(
        candidates: candidates,
        query: 'pikachu',
      );

      expect(results.map((c) => c.pokemonId).toList(), [25, 50]);

      final broad = PokemonSearchMatcher.match(
        candidates: candidates,
        query: 'pika',
      );
      expect(broad.map((c) => c.pokemonId).toList(), [25, 50, 26, 172]);
    });

    test('matches regional numbers with # and leading zeros', () {
      const candidates = [
        PokemonSearchCandidate(
          pokemonId: 1,
          slug: 'bulbasaur',
          localizedName: 'Bulbasaur',
        ),
        PokemonSearchCandidate(
          pokemonId: 152,
          slug: 'chikorita',
          localizedName: 'Chikorita',
          regionalNumber: 1,
        ),
        PokemonSearchCandidate(
          pokemonId: 160,
          slug: 'feraligatr',
          localizedName: 'Feraligatr',
          regionalNumber: 10,
        ),
      ];

      final hashOne = PokemonSearchMatcher.match(
        candidates: candidates,
        query: '#1',
      );
      expect(hashOne.map((c) => c.pokemonId).toList(), [1, 152, 160]);

      final paddedOne = PokemonSearchMatcher.match(
        candidates: candidates,
        query: '001',
      );
      expect(paddedOne.map((c) => c.pokemonId).toList(), [1, 152, 160]);
    });

    test('supports localized names and accent-insensitive matching', () {
      const candidates = [
        PokemonSearchCandidate(
          pokemonId: 669,
          slug: 'flabebe',
          localizedName: 'Flabébé',
        ),
        PokemonSearchCandidate(
          pokemonId: 29,
          slug: 'nidoran-f',
          localizedName: 'Nidoran♀',
        ),
        PokemonSearchCandidate(
          pokemonId: 32,
          slug: 'nidoran-m',
          localizedName: 'Nidoran♂',
        ),
        PokemonSearchCandidate(
          pokemonId: 700,
          slug: 'sylveon',
          localizedName: 'Dragão Fada',
        ),
      ];

      expect(
        PokemonSearchMatcher.match(
          candidates: candidates,
          query: 'flabebe',
        ).map((c) => c.pokemonId),
        [669],
      );
      expect(
        PokemonSearchMatcher.match(
          candidates: candidates,
          query: 'dragao',
        ).map((c) => c.pokemonId),
        [700],
      );
      expect(
        PokemonSearchMatcher.match(
          candidates: candidates,
          query: 'nidoran f',
        ).map((c) => c.pokemonId),
        [29],
      );
      expect(
        PokemonSearchMatcher.match(
          candidates: candidates,
          query: 'nidoran m',
        ).map((c) => c.pokemonId),
        [32],
      );
    });

    test('returns empty list for blank query or non-positive limit', () {
      const candidates = [
        PokemonSearchCandidate(pokemonId: 25, slug: 'pikachu'),
      ];

      expect(
        PokemonSearchMatcher.match(candidates: candidates, query: '   '),
        isEmpty,
      );
      expect(
        PokemonSearchMatcher.match(
          candidates: candidates,
          query: 'pika',
          limit: 0,
        ),
        isEmpty,
      );
    });
  });

  group('PokemonSearchMatcher.suggest', () {
    test('caps results at maxSuggestions', () {
      final candidates = List.generate(
        20,
        (index) => PokemonSearchCandidate(
          pokemonId: index + 1,
          slug: 'mon-${index + 1}',
          localizedName: 'Pika ${index + 1}',
        ),
      );

      final defaultCap = PokemonSearchMatcher.suggest(
        candidates: candidates,
        query: 'pika',
      );
      expect(defaultCap, hasLength(8));

      final customCap = PokemonSearchMatcher.suggest(
        candidates: candidates,
        query: 'pika',
        maxSuggestions: 3,
      );
      expect(customCap, hasLength(3));
      expect(customCap.map((c) => c.pokemonId).toList(), [1, 2, 3]);
    });
  });
}
