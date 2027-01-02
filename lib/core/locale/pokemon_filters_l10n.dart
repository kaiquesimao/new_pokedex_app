import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_special_category.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

String generationRomanNumeral(int id) => switch (id) {
  1 => 'I',
  2 => 'II',
  3 => 'III',
  4 => 'IV',
  5 => 'V',
  6 => 'VI',
  7 => 'VII',
  8 => 'VIII',
  9 => 'IX',
  _ => '$id',
};

extension PokemonSortOptionL10n on PokemonSortOption {
  String label(AppLocalizations l10n) => switch (this) {
    PokemonSortOption.numberAsc => l10n.sortNumberAsc,
    PokemonSortOption.numberDesc => l10n.sortNumberDesc,
    PokemonSortOption.nameAsc => l10n.sortNameAsc,
    PokemonSortOption.nameDesc => l10n.sortNameDesc,
    PokemonSortOption.bstDesc => l10n.sortBstDesc,
    PokemonSortOption.bstAsc => l10n.sortBstAsc,
    PokemonSortOption.hpDesc => l10n.sortHpDesc,
    PokemonSortOption.attackDesc => l10n.sortAttackDesc,
    PokemonSortOption.defenseDesc => l10n.sortDefenseDesc,
    PokemonSortOption.spAtkDesc => l10n.sortSpAtkDesc,
    PokemonSortOption.spDefDesc => l10n.sortSpDefDesc,
    PokemonSortOption.speedDesc => l10n.sortSpeedDesc,
  };
}

extension PokemonSpecialCategoryL10n on PokemonSpecialCategory {
  String label(AppLocalizations l10n) => switch (this) {
    PokemonSpecialCategory.legendary => l10n.filterCategoryLegendary,
    PokemonSpecialCategory.mythical => l10n.filterCategoryMythical,
    PokemonSpecialCategory.ultraBeast => l10n.filterCategoryUltraBeast,
  };
}

extension PokemonHeightBucketL10n on PokemonHeightBucket {
  String label(AppLocalizations l10n) => switch (this) {
    PokemonHeightBucket.small => l10n.heightBucketSmall,
    PokemonHeightBucket.medium => l10n.heightBucketMedium,
    PokemonHeightBucket.large => l10n.heightBucketLarge,
  };
}

extension PokemonFormCategoryL10n on PokemonFormCategory {
  String label(AppLocalizations l10n) => switch (this) {
    PokemonFormCategory.mega => l10n.filterFormMega,
    PokemonFormCategory.gigantamax => l10n.filterFormGigantamax,
    PokemonFormCategory.regional => l10n.filterFormRegional,
    PokemonFormCategory.otherSpecial => l10n.filterFormOtherSpecial,
  };
}

extension PokemonWeightBucketL10n on PokemonWeightBucket {
  String label(AppLocalizations l10n) => switch (this) {
    PokemonWeightBucket.light => l10n.weightBucketLight,
    PokemonWeightBucket.medium => l10n.weightBucketMedium,
    PokemonWeightBucket.heavy => l10n.weightBucketHeavy,
  };
}

extension GenerationL10n on AppLocalizations {
  String generationPickerLabel(int id) =>
      generationPicker(generationRomanNumeral(id));

  String generationFallbackLabel(int id) => generationFallback(id);

  String regionGenerationBadgeLabel(int generationNumber) {
    final roman = generationRomanNumeral(generationNumber);
    return switch (localeName) {
      'pt' => regionGenerationBadgePt(generationNumber),
      _ => regionGenerationBadgeEn(roman),
    };
  }
}

/// Localizes a PokéAPI egg group slug using [AppLocalizations].
String localizeEggGroupSlug(String slug, AppLocalizations l10n) {
  final normalized = slug.trim().toLowerCase();
  return switch (normalized) {
    'monster' => l10n.eggGroupMonster,
    'water1' => l10n.eggGroupWater1,
    'bug' => l10n.eggGroupBug,
    'flying' => l10n.eggGroupFlying,
    'ground' => l10n.eggGroupGround,
    'fairy' => l10n.eggGroupFairy,
    'plant' => l10n.eggGroupPlant,
    'humanshape' => l10n.eggGroupHumanshape,
    'water3' => l10n.eggGroupWater3,
    'mineral' => l10n.eggGroupMineral,
    'indeterminate' => l10n.eggGroupIndeterminate,
    'water2' => l10n.eggGroupWater2,
    'ditto' => l10n.eggGroupDitto,
    'dragon' => l10n.eggGroupDragon,
    'no-eggs' => l10n.eggGroupNoEggs,
    _ => _formatUnknownSlug(normalized),
  };
}

/// Localizes a PokéAPI egg group slug in PT-BR or EN.
String localizeEggGroupLabel(String slug, {required String localeCode}) {
  final normalized = slug.trim().toLowerCase();
  final isPt = localeCode.trim().toLowerCase().startsWith('pt');

  final localized = switch (normalized) {
    'monster' => isPt ? 'Monstro' : 'Monster',
    'water1' => isPt ? 'Água 1' : 'Water 1',
    'bug' => isPt ? 'Inseto' : 'Bug',
    'flying' => isPt ? 'Voador' : 'Flying',
    'ground' => isPt ? 'Campo' : 'Field',
    'fairy' => isPt ? 'Fada' : 'Fairy',
    'plant' => isPt ? 'Planta' : 'Grass',
    'humanshape' => isPt ? 'Humanoide' : 'Human-Like',
    'water3' => isPt ? 'Água 3' : 'Water 3',
    'mineral' => 'Mineral',
    'indeterminate' => isPt ? 'Amorfo' : 'Amorphous',
    'water2' => isPt ? 'Água 2' : 'Water 2',
    'ditto' => 'Ditto',
    'dragon' => isPt ? 'Dragão' : 'Dragon',
    'no-eggs' => isPt ? 'Sem ovo' : 'No Eggs Discovered',
    _ => null,
  };
  return localized ?? _formatUnknownSlug(normalized);
}

String _formatUnknownSlug(String normalized) {
  final words = normalized
      .split(RegExp(r'[-_\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}');
  return words.join(' ');
}
