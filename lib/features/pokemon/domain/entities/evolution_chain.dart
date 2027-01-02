import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

class const EvolutionTriggerLabels({
  final String friendship = 'Friendship',
  final String affection = 'Affection',
  final String beautyTemplate = 'Beauty {value}+',
  final String knowsMoveTemplate = 'Knows {move}',
  final String knowsMoveTypeTemplate = 'Knows {type} move',
  final String tradeForTemplate = 'Trade for {species}',
  final String nearLocationTemplate = 'Near {location}',
  final String rain = 'Rain',
  final String turnUpsideDown = 'Turn device upside down',
  final String female = 'Female',
  final String male = 'Male',
  final String atkGtDef = 'Atk > Def',
  final String atkEqDef = 'Atk = Def',
  final String atkLtDef = 'Atk < Def',
  final String partySpeciesTemplate = 'Party has {species}',
  final String partyTypeTemplate = 'Party has {type} type',
  final String atDusk = 'At dusk',
}) {
  static const EvolutionTriggerLabels defaults = EvolutionTriggerLabels();

  String formatBeauty(int value) =>
      beautyTemplate.replaceAll('{value}', '$value');

  String formatKnowsMove(String move) =>
      knowsMoveTemplate.replaceAll('{move}', move);

  String formatKnowsMoveType(String type) =>
      knowsMoveTypeTemplate.replaceAll('{type}', type);

  String formatTradeFor(String species) =>
      tradeForTemplate.replaceAll('{species}', species);

  String formatNearLocation(String location) =>
      nearLocationTemplate.replaceAll('{location}', location);

  String formatPartySpecies(String species) =>
      partySpeciesTemplate.replaceAll('{species}', species);

  String formatPartyType(String type) =>
      partyTypeTemplate.replaceAll('{type}', type);
}

class const EvolutionTriggerInfo({
  final int? minLevel,
  final String? trigger,
  final String? itemSlug,
  final String? itemDisplayName,
  final String? timeOfDay,
  final String? heldItemSlug,
  final String? heldItemDisplayName,
  final int? minHappiness,
  final int? minAffection,
  final int? minBeauty,
  final String? knownMoveSlug,
  final String? knownMoveDisplayName,
  final String? knownMoveTypeSlug,
  final String? knownMoveTypeDisplayName,
  final String? tradeSpeciesSlug,
  final String? tradeSpeciesDisplayName,
  final String? locationSlug,
  final String? locationDisplayName,
  final bool needsOverworldRain = false,
  final bool turnUpsideDown = false,
  final int? gender,
  final int? relativePhysicalStats,
  final String? partySpeciesSlug,
  final String? partySpeciesDisplayName,
  final String? partyTypeSlug,
  final String? partyTypeDisplayName,
}) {
  bool get hasAnyCondition =>
      (minLevel != null && minLevel! > 0) ||
      _hasText(trigger) ||
      _hasText(itemSlug) ||
      _hasText(itemDisplayName) ||
      _hasText(timeOfDay) ||
      _hasText(heldItemSlug) ||
      _hasText(heldItemDisplayName) ||
      minHappiness != null ||
      minAffection != null ||
      minBeauty != null ||
      _hasText(knownMoveSlug) ||
      _hasText(knownMoveDisplayName) ||
      _hasText(knownMoveTypeSlug) ||
      _hasText(knownMoveTypeDisplayName) ||
      _hasText(tradeSpeciesSlug) ||
      _hasText(tradeSpeciesDisplayName) ||
      _hasText(locationSlug) ||
      _hasText(locationDisplayName) ||
      needsOverworldRain ||
      turnUpsideDown ||
      gender == 1 ||
      gender == 2 ||
      relativePhysicalStats != null ||
      _hasText(partySpeciesSlug) ||
      _hasText(partySpeciesDisplayName) ||
      _hasText(partyTypeSlug) ||
      _hasText(partyTypeDisplayName);

  String get structuralKey => [
    minLevel ?? '',
    trigger ?? '',
    itemSlug ?? '',
    timeOfDay ?? '',
    heldItemSlug ?? '',
    minHappiness ?? '',
    minAffection ?? '',
    minBeauty ?? '',
    knownMoveSlug ?? '',
    knownMoveTypeSlug ?? '',
    tradeSpeciesSlug ?? '',
    locationSlug ?? '',
    needsOverworldRain,
    turnUpsideDown,
    gender ?? '',
    relativePhysicalStats ?? '',
    partySpeciesSlug ?? '',
    partyTypeSlug ?? '',
  ].join('|');

  String displayLabel(
    AppLocalizations l10n, {
    EvolutionTriggerLabels? labels,
  }) {
    final t = labels ?? EvolutionTriggerLabels.defaults;
    final parts = <String>[];

    if (gender == 1) {
      parts.add(t.female);
    } else if (gender == 2) {
      parts.add(t.male);
    }

    final level = minLevel;
    if (level != null && level > 0) {
      parts.add(l10n.evolutionTriggerLevel(level));
    }

    final itemName = _resolveName(itemDisplayName, itemSlug);
    if (itemName != null) {
      parts.add(itemName);
    }

    final tradeSpeciesName = _resolveName(
      tradeSpeciesDisplayName,
      tradeSpeciesSlug,
    );
    if (tradeSpeciesName != null) {
      parts.add(t.formatTradeFor(tradeSpeciesName));
    } else if (trigger == 'trade') {
      parts.add(l10n.evolutionTriggerTrade);
    }

    if (minHappiness != null) {
      parts.add(t.friendship);
    }
    if (minAffection != null) {
      parts.add(t.affection);
    }
    final beauty = minBeauty;
    if (beauty != null) {
      parts.add(t.formatBeauty(beauty));
    }

    final heldItemName = _resolveName(heldItemDisplayName, heldItemSlug);
    if (heldItemName != null) {
      parts.add(l10n.evolutionTriggerHoldingItem(heldItemName));
    }

    final moveName = _resolveName(knownMoveDisplayName, knownMoveSlug);
    if (moveName != null) {
      parts.add(t.formatKnowsMove(moveName));
    }

    final moveTypeName = _resolveName(
      knownMoveTypeDisplayName,
      knownMoveTypeSlug,
    );
    if (moveTypeName != null) {
      parts.add(t.formatKnowsMoveType(moveTypeName));
    }

    final partySpeciesName = _resolveName(
      partySpeciesDisplayName,
      partySpeciesSlug,
    );
    if (partySpeciesName != null) {
      parts.add(t.formatPartySpecies(partySpeciesName));
    }

    final partyTypeName = _resolveName(partyTypeDisplayName, partyTypeSlug);
    if (partyTypeName != null) {
      parts.add(t.formatPartyType(partyTypeName));
    }

    final locationName = _resolveName(locationDisplayName, locationSlug);
    if (locationName != null) {
      parts.add(t.formatNearLocation(locationName));
    }

    final tod = timeOfDay;
    if (tod != null && tod.isNotEmpty) {
      parts.add(switch (tod) {
        'day' => l10n.evolutionTriggerDuringDay,
        'night' => l10n.evolutionTriggerAtNight,
        'dusk' => t.atDusk,
        _ => formatSlug(tod),
      });
    }

    if (needsOverworldRain) {
      parts.add(t.rain);
    }

    if (turnUpsideDown) {
      parts.add(t.turnUpsideDown);
    }

    final statComparison = switch (relativePhysicalStats) {
      1 => t.atkGtDef,
      0 => t.atkEqDef,
      -1 => t.atkLtDef,
      _ => null,
    };
    if (statComparison != null) {
      parts.add(statComparison);
    }

    if (parts.isNotEmpty) {
      return parts.join(' · ');
    }

    return switch (trigger) {
      'trade' => l10n.evolutionTriggerTrade,
      'use-item' => l10n.evolutionTriggerUseItem,
      'level-up' => l10n.evolutionTriggerLevelUp,
      'other' => l10n.evolutionTriggerOther,
      final String raw when raw.isNotEmpty => formatSlug(raw),
      _ => '',
    };
  }

  EvolutionTriggerInfo copyWith({
    String? itemDisplayName,
    String? heldItemDisplayName,
    String? knownMoveDisplayName,
    String? knownMoveTypeDisplayName,
    String? tradeSpeciesDisplayName,
    String? locationDisplayName,
    String? partySpeciesDisplayName,
    String? partyTypeDisplayName,
  }) {
    return EvolutionTriggerInfo(
      minLevel: minLevel,
      trigger: trigger,
      itemSlug: itemSlug,
      itemDisplayName: itemDisplayName ?? this.itemDisplayName,
      timeOfDay: timeOfDay,
      heldItemSlug: heldItemSlug,
      heldItemDisplayName: heldItemDisplayName ?? this.heldItemDisplayName,
      minHappiness: minHappiness,
      minAffection: minAffection,
      minBeauty: minBeauty,
      knownMoveSlug: knownMoveSlug,
      knownMoveDisplayName: knownMoveDisplayName ?? this.knownMoveDisplayName,
      knownMoveTypeSlug: knownMoveTypeSlug,
      knownMoveTypeDisplayName:
          knownMoveTypeDisplayName ?? this.knownMoveTypeDisplayName,
      tradeSpeciesSlug: tradeSpeciesSlug,
      tradeSpeciesDisplayName:
          tradeSpeciesDisplayName ?? this.tradeSpeciesDisplayName,
      locationSlug: locationSlug,
      locationDisplayName: locationDisplayName ?? this.locationDisplayName,
      needsOverworldRain: needsOverworldRain,
      turnUpsideDown: turnUpsideDown,
      gender: gender,
      relativePhysicalStats: relativePhysicalStats,
      partySpeciesSlug: partySpeciesSlug,
      partySpeciesDisplayName:
          partySpeciesDisplayName ?? this.partySpeciesDisplayName,
      partyTypeSlug: partyTypeSlug,
      partyTypeDisplayName: partyTypeDisplayName ?? this.partyTypeDisplayName,
    );
  }

  static String formatSlug(String slug) {
    final trimmed = slug.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  static bool _hasText(String? value) => value != null && value.isNotEmpty;

  static String? _resolveName(String? displayName, String? slug) {
    if (displayName != null && displayName.isNotEmpty) return displayName;
    if (slug != null && slug.isNotEmpty) return formatSlug(slug);
    return null;
  }
}

class const EvolutionChainNode({
  required final int? speciesId,
  required final String speciesName,
  final String? localizedDisplayName,
  final int? pokemonId,
  final String? spriteUrl,
  final List<PokemonType> types = const [],
  final EvolutionTriggerInfo? trigger,
  final List<EvolutionTriggerInfo> triggers = const [],
  final List<EvolutionChainNode> evolvesTo = const [],
}) {
  String get displayName {
    final localized = localizedDisplayName;
    if (localized != null && localized.isNotEmpty) return localized;
    return speciesName.isEmpty
        ? ''
        : speciesName[0].toUpperCase() + speciesName.substring(1);
  }

  List<EvolutionTriggerInfo> get effectiveTriggers =>
      triggers.isNotEmpty ? triggers : [?trigger];

  List<String> displayTriggerLabels(
    AppLocalizations l10n, {
    EvolutionTriggerLabels? labels,
  }) {
    final seen = <String>{};
    final result = <String>[];
    for (final info in effectiveTriggers) {
      final text = info.displayLabel(l10n, labels: labels);
      if (text.isNotEmpty && seen.add(text)) {
        result.add(text);
      }
    }
    return result;
  }

  String displayTriggerLabel(
    AppLocalizations l10n, {
    EvolutionTriggerLabels? labels,
  }) => displayTriggerLabels(l10n, labels: labels).join(' / ');

  EvolutionChainNode copyWith({
    int? speciesId,
    String? speciesName,
    String? localizedDisplayName,
    int? pokemonId,
    String? spriteUrl,
    List<PokemonType>? types,
    EvolutionTriggerInfo? trigger,
    List<EvolutionTriggerInfo>? triggers,
    List<EvolutionChainNode>? evolvesTo,
  }) {
    return EvolutionChainNode(
      speciesId: speciesId ?? this.speciesId,
      speciesName: speciesName ?? this.speciesName,
      localizedDisplayName: localizedDisplayName ?? this.localizedDisplayName,
      pokemonId: pokemonId ?? this.pokemonId,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      types: types ?? this.types,
      trigger: trigger ?? this.trigger,
      triggers: triggers ?? this.triggers,
      evolvesTo: evolvesTo ?? this.evolvesTo,
    );
  }

  bool get hasEvolution => evolvesTo.isNotEmpty;
}

class const EvolutionChain({
  required final EvolutionChainNode root,
  required final int currentPokemonId,
  required final int currentSpeciesId,
}) {
  bool get isSingleStage => !root.hasEvolution;
}
