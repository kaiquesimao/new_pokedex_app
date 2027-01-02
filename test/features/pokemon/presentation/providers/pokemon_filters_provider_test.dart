import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';

void main() {
  test('clearAdvancedFilters leaves specialCategories intact', () {
    final container = ProviderContainer.test();
    container.read(pokemonFiltersProvider.notifier)
      ..toggleSpecialCategory(PokemonSpecialCategory.legendary)
      ..toggleSpecialCategory(PokemonSpecialCategory.mythical)
      ..setWeakness(PokemonType.fire)
      ..setHeightBucket(PokemonHeightBucket.large)
      ..setWeightBucket(PokemonWeightBucket.heavy)
      ..setEggGroup('monster')
      ..setAbilitySlug('overgrow')
      ..clearAdvancedFilters();

    final state = container.read(pokemonFiltersProvider);
    expect(state.weakness, isNull);
    expect(state.heightBucket, isNull);
    expect(state.weightBucket, isNull);
    expect(state.eggGroup, isNull);
    expect(state.abilitySlug, isNull);
    expect(
      state.specialCategories,
      {PokemonSpecialCategory.legendary, PokemonSpecialCategory.mythical},
    );
  });

  test('clearSpecialCategories clears only specialCategories', () {
    final container = ProviderContainer.test();
    container.read(pokemonFiltersProvider.notifier)
      ..toggleSpecialCategory(PokemonSpecialCategory.ultraBeast)
      ..setEggGroup('dragon')
      ..setGeneration(7)
      ..clearSpecialCategories();

    final state = container.read(pokemonFiltersProvider);
    expect(state.specialCategories, isEmpty);
    expect(state.eggGroup, 'dragon');
    expect(state.generationId, 7);
  });
}
