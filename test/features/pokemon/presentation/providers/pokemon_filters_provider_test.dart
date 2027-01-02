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

  test('setMoveSlug and setItemSlug update filters and flags', () {
    final container = ProviderContainer.test();
    final notifier = container.read(pokemonFiltersProvider.notifier);

    expect(container.read(pokemonFiltersProvider).hasStructuralFilters, isFalse);
    expect(container.read(pokemonFiltersProvider).activeFilterCount, 0);

    notifier.setMoveSlug('thunderbolt');
    var state = container.read(pokemonFiltersProvider);
    expect(state.moveSlug, 'thunderbolt');
    expect(state.hasStructuralFilters, isTrue);
    expect(state.activeFilterCount, 1);

    notifier.setItemSlug('light-ball');
    state = container.read(pokemonFiltersProvider);
    expect(state.itemSlug, 'light-ball');
    expect(state.hasStructuralFilters, isTrue);
    expect(state.activeFilterCount, 2);

    notifier.setMoveSlug(null);
    state = container.read(pokemonFiltersProvider);
    expect(state.moveSlug, isNull);
    expect(state.itemSlug, 'light-ball');
    expect(state.hasStructuralFilters, isTrue);
    expect(state.activeFilterCount, 1);

    notifier.setItemSlug(null);
    state = container.read(pokemonFiltersProvider);
    expect(state.itemSlug, isNull);
    expect(state.hasStructuralFilters, isFalse);
    expect(state.activeFilterCount, 0);
  });

  test('clearAdvancedFilters clears moveSlug and itemSlug', () {
    final container = ProviderContainer.test();
    container.read(pokemonFiltersProvider.notifier)
      ..toggleSpecialCategory(PokemonSpecialCategory.legendary)
      ..setMoveSlug('thunderbolt')
      ..setItemSlug('light-ball')
      ..clearAdvancedFilters();

    final state = container.read(pokemonFiltersProvider);
    expect(state.moveSlug, isNull);
    expect(state.itemSlug, isNull);
    expect(state.specialCategories, {PokemonSpecialCategory.legendary});
  });
}
