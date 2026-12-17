import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/random_pokemon_picker.dart';

void main() {
  group('pickRandomPokemonId', () {
    test('picks from 1..1025 and avoids excludeId when unfiltered', () {
      final rng = Random(42);
      for (var i = 0; i < 50; i++) {
        final id = pickRandomPokemonId(excludeId: 25, random: rng);
        expect(id, inInclusiveRange(1, kNationalDexMaxId));
        expect(id, isNot(25));
      }
    });

    test('picks from candidateIds, deduplicates, and ignores non-positive', () {
      final picked = <int>{};
      final rng = Random(7);
      for (var i = 0; i < 40; i++) {
        final id = pickRandomPokemonId(
          candidateIds: const [-1, 0, 4, 4, 7, 25],
          excludeId: 4,
          random: rng,
        );
        expect(id, isIn([7, 25]));
        picked.add(id);
      }

      expect(picked, containsAll([7, 25]));
    });

    test('returns single candidate even if it matches excludeId', () {
      final id = pickRandomPokemonId(
        candidateIds: const [150],
        excludeId: 150,
        random: Random(1),
      );
      expect(id, 150);
    });
  });

  group('resolveRandomPokemonCandidates', () {
    const sampleItems = [
      PokemonSummary(
        id: 6,
        slug: 'charizard',
        name: 'Charizard',
        types: [PokemonType.fire, PokemonType.flying],
      ),
      PokemonSummary(
        id: 59,
        slug: 'arcanine',
        name: 'Arcanine',
        types: [PokemonType.fire],
      ),
    ];

    test('returns empty unfiltered pool when online without filters', () {
      final selection = resolveRandomPokemonCandidates(
        filters: const PokemonListFilters(),
        listState: const PokemonListState(items: sampleItems),
        isOnline: true,
      );

      expect(selection.isFiltered, isFalse);
      expect(selection.candidateIds, isEmpty);
    });

    test('falls back to loaded items when offline without filters', () {
      final selection = resolveRandomPokemonCandidates(
        filters: const PokemonListFilters(),
        listState: const PokemonListState(items: sampleItems),
        isOnline: false,
      );

      expect(selection.isFiltered, isFalse);
      expect(selection.candidateIds, [6, 59]);
    });

    test('uses catalogIds for catalog-level structural filters', () {
      final selection = resolveRandomPokemonCandidates(
        filters: const PokemonListFilters(typeFilter: PokemonType.fire),
        listState: const PokemonListState(
          items: sampleItems,
          catalogIds: [4, 5, 6, 37, 38, 58, 59],
        ),
        isOnline: true,
      );

      expect(selection.isFiltered, isTrue);
      expect(selection.candidateIds, [4, 5, 6, 37, 38, 58, 59]);
    });

    test('uses loaded items for summary-only filters like weakness', () {
      final selection = resolveRandomPokemonCandidates(
        filters: const PokemonListFilters(weakness: PokemonType.water),
        listState: const PokemonListState(
          items: sampleItems,
          catalogIds: [1, 2, 3, 4, 5, 6],
        ),
        isOnline: true,
      );

      expect(selection.isFiltered, isTrue);
      expect(selection.candidateIds, [6, 59]);
    });
  });
}
