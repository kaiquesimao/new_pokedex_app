import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_stat_sorter.dart';

enum PokemonFormCategory {
  mega,
  gigantamax,
  regional,
  otherSpecial,
}

enum PokemonSortOption {
  numberAsc,
  numberDesc,
  nameAsc,
  nameDesc,
  bstDesc,
  bstAsc,
  hpDesc,
  attackDesc,
  defenseDesc,
  spAtkDesc,
  spDefDesc,
  speedDesc;

  PokedexStatSortKey? get statSortKey => switch (this) {
    bstDesc => PokedexStatSortKey.bstDesc,
    bstAsc => PokedexStatSortKey.bstAsc,
    hpDesc => PokedexStatSortKey.hpDesc,
    attackDesc => PokedexStatSortKey.attackDesc,
    defenseDesc => PokedexStatSortKey.defenseDesc,
    spAtkDesc => PokedexStatSortKey.spAtkDesc,
    spDefDesc => PokedexStatSortKey.spDefDesc,
    speedDesc => PokedexStatSortKey.speedDesc,
    _ => null,
  };
}

enum PokemonHeightBucket {
  small,
  medium,
  large;

  bool matches(int heightDm) => switch (this) {
    small => heightDm < 10,
    medium => heightDm >= 10 && heightDm <= 20,
    large => heightDm > 20,
  };
}

enum PokemonWeightBucket {
  light,
  medium,
  heavy;

  bool matches(int weightHg) => switch (this) {
    light => weightHg < 100,
    medium => weightHg >= 100 && weightHg <= 1000,
    heavy => weightHg > 1000,
  };
}

class const PokemonListFilters({
  final String searchQuery = '',
  final PokemonType? typeFilter,
  final PokemonType? secondaryTypeFilter,
  final PokemonType? weakness,
  final PokemonHeightBucket? heightBucket,
  final PokemonWeightBucket? weightBucket,
  final int? generationId,
  final String? eggGroup,
  final String? abilitySlug,
  final String? moveSlug,
  final String? itemSlug,
  final Set<PokemonSpecialCategory> specialCategories = const {},
  final Set<PokemonFormCategory> formCategories = const {},
  final bool showShiny = false,
  final PokemonSortOption sort = PokemonSortOption.numberAsc,
}) {
  /// Combined set of 0, 1, or 2 selected Pokémon types.
  Set<PokemonType> get effectiveTypeFilters => {
    ?typeFilter,
    ?secondaryTypeFilter,
  };

  bool get hasSearch => searchQuery.trim().isNotEmpty;

  bool get hasStructuralFilters =>
      typeFilter != null ||
      secondaryTypeFilter != null ||
      weakness != null ||
      heightBucket != null ||
      weightBucket != null ||
      generationId != null ||
      eggGroup != null ||
      abilitySlug != null ||
      moveSlug != null ||
      itemSlug != null ||
      specialCategories.isNotEmpty ||
      formCategories.isNotEmpty;

  bool get usesSearchOnlyMode => hasSearch && !hasStructuralFilters;

  bool get hasActiveFilters =>
      hasSearch ||
      hasStructuralFilters ||
      showShiny ||
      sort != PokemonSortOption.numberAsc;

  bool get usesCatalogMode =>
      hasStructuralFilters || hasSearch || sort != PokemonSortOption.numberAsc;

  int get activeFilterCount {
    var count = 0;
    if (typeFilter != null) count++;
    if (secondaryTypeFilter != null) count++;
    if (weakness != null) count++;
    if (heightBucket != null) count++;
    if (weightBucket != null) count++;
    if (generationId != null) count++;
    if (eggGroup != null) count++;
    if (abilitySlug != null) count++;
    if (moveSlug != null) count++;
    if (itemSlug != null) count++;
    count += specialCategories.length;
    count += formCategories.length;
    if (showShiny) count++;
    if (sort != PokemonSortOption.numberAsc) count++;
    return count;
  }

  /// Converts structural criteria into a [PokedexCatalogFilterQuery].
  PokedexCatalogFilterQuery toCatalogQuery() {
    return PokedexCatalogFilterQuery(
      typeFilters: effectiveTypeFilters,
      generationId: generationId,
      eggGroup: eggGroup,
      abilitySlug: abilitySlug,
      specialCategories: specialCategories,
      weakness: weakness,
      heightBucket: heightBucket,
      weightBucket: weightBucket,
      formCategories: formCategories,
    );
  }

  PokemonListFilters copyWith({
    String? searchQuery,
    PokemonType? typeFilter,
    bool clearTypeFilter = false,
    PokemonType? secondaryTypeFilter,
    bool clearSecondaryTypeFilter = false,
    PokemonType? weakness,
    bool clearWeakness = false,
    PokemonHeightBucket? heightBucket,
    bool clearHeightBucket = false,
    PokemonWeightBucket? weightBucket,
    bool clearWeightBucket = false,
    int? generationId,
    bool clearGeneration = false,
    String? eggGroup,
    bool clearEggGroup = false,
    String? abilitySlug,
    bool clearAbilitySlug = false,
    String? moveSlug,
    bool clearMoveSlug = false,
    String? itemSlug,
    bool clearItemSlug = false,
    Set<PokemonSpecialCategory>? specialCategories,
    bool clearSpecialCategories = false,
    Set<PokemonFormCategory>? formCategories,
    bool clearFormCategories = false,
    bool? showShiny,
    PokemonSortOption? sort,
  }) {
    return PokemonListFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
      secondaryTypeFilter: clearSecondaryTypeFilter
          ? null
          : (secondaryTypeFilter ?? this.secondaryTypeFilter),
      weakness: clearWeakness ? null : (weakness ?? this.weakness),
      heightBucket: clearHeightBucket
          ? null
          : (heightBucket ?? this.heightBucket),
      weightBucket: clearWeightBucket
          ? null
          : (weightBucket ?? this.weightBucket),
      generationId: clearGeneration
          ? null
          : (generationId ?? this.generationId),
      eggGroup: clearEggGroup ? null : (eggGroup ?? this.eggGroup),
      abilitySlug: clearAbilitySlug ? null : (abilitySlug ?? this.abilitySlug),
      moveSlug: clearMoveSlug ? null : (moveSlug ?? this.moveSlug),
      itemSlug: clearItemSlug ? null : (itemSlug ?? this.itemSlug),
      specialCategories: clearSpecialCategories
          ? const {}
          : (specialCategories ?? this.specialCategories),
      formCategories: clearFormCategories
          ? const {}
          : (formCategories ?? this.formCategories),
      showShiny: showShiny ?? this.showShiny,
      sort: sort ?? this.sort,
    );
  }

  PokemonListFilters cleared() => const PokemonListFilters();
}

const kPokemonGenerationIds = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9];
