import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';

class PokemonFiltersNotifier extends Notifier<PokemonListFilters> {
  @override
  PokemonListFilters build() => const PokemonListFilters();

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setTypeFilter(PokemonType? type) {
    state = state.copyWith(
      typeFilter: type,
      clearTypeFilter: type == null,
      clearSecondaryTypeFilter: type == null,
    );
  }

  /// Toggles [type] inside the up-to-2 type selection.
  void toggleTypeFilter(PokemonType type) {
    if (state.typeFilter == type) {
      final promoted = state.secondaryTypeFilter;
      state = state.copyWith(
        typeFilter: promoted,
        clearTypeFilter: promoted == null,
        clearSecondaryTypeFilter: true,
      );
      return;
    }
    if (state.secondaryTypeFilter == type) {
      state = state.copyWith(clearSecondaryTypeFilter: true);
      return;
    }
    if (state.typeFilter == null) {
      state = state.copyWith(typeFilter: type);
    } else {
      state = state.copyWith(secondaryTypeFilter: type);
    }
  }

  void clearTypeFilters() {
    state = state.copyWith(
      clearTypeFilter: true,
      clearSecondaryTypeFilter: true,
    );
  }

  void setEggGroup(String? eggGroup) {
    state = state.copyWith(eggGroup: eggGroup, clearEggGroup: eggGroup == null);
  }

  void setAbilitySlug(String? slug) {
    state = state.copyWith(abilitySlug: slug, clearAbilitySlug: slug == null);
  }

  void setMoveSlug(String? slug) {
    state = state.copyWith(moveSlug: slug, clearMoveSlug: slug == null);
  }

  void setItemSlug(String? slug) {
    state = state.copyWith(itemSlug: slug, clearItemSlug: slug == null);
  }

  void toggleSpecialCategory(PokemonSpecialCategory category) {
    final next = Set<PokemonSpecialCategory>.from(state.specialCategories);
    if (!next.add(category)) {
      next.remove(category);
    }
    state = state.copyWith(specialCategories: next);
  }

  void setWeakness(PokemonType? type) {
    state = state.copyWith(weakness: type, clearWeakness: type == null);
  }

  void setHeightBucket(PokemonHeightBucket? bucket) {
    state = state.copyWith(
      heightBucket: bucket,
      clearHeightBucket: bucket == null,
    );
  }

  void setWeightBucket(PokemonWeightBucket? bucket) {
    state = state.copyWith(
      weightBucket: bucket,
      clearWeightBucket: bucket == null,
    );
  }

  void setGeneration(int? generationId) {
    state = state.copyWith(
      generationId: generationId,
      clearGeneration: generationId == null,
    );
  }

  void setSort(PokemonSortOption sort) {
    state = state.copyWith(sort: sort);
  }

  void toggleFormCategory(PokemonFormCategory category) {
    final next = Set<PokemonFormCategory>.from(state.formCategories);
    if (!next.add(category)) {
      next.remove(category);
    }
    state = state.copyWith(formCategories: next);
  }

  void setShowShiny({required bool value}) {
    state = state.copyWith(showShiny: value);
  }

  void clearFormCategory(PokemonFormCategory category) {
    if (!state.formCategories.contains(category)) return;
    final next = Set<PokemonFormCategory>.from(state.formCategories)
      ..remove(category);
    state = state.copyWith(formCategories: next);
  }

  void clearFormCategories() {
    state = state.copyWith(
      clearFormCategories: true,
      showShiny: false,
    );
  }

  void clearSpecialCategories() {
    state = state.copyWith(clearSpecialCategories: true);
  }

  void clearAdvancedFilters() {
    state = state.copyWith(
      clearWeakness: true,
      clearHeightBucket: true,
      clearWeightBucket: true,
      clearEggGroup: true,
      clearAbilitySlug: true,
      clearMoveSlug: true,
      clearItemSlug: true,
    );
  }

  void clearAll() {
    state = const PokemonListFilters();
  }
}

final pokemonFiltersProvider =
    NotifierProvider<PokemonFiltersNotifier, PokemonListFilters>(
      PokemonFiltersNotifier.new,
    );
