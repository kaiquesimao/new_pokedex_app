import 'package:pokedex_app/features/pokemon/data/models/evolution_models.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';

class EvolutionMapper {
  static EvolutionChainNode toNode(ChainLinkResponse link) {
    final seenKeys = <String>{};
    final triggers = <EvolutionTriggerInfo>[];

    for (final detail in link.evolutionDetails) {
      final mapped = _mapTrigger(detail);
      if (mapped != null && seenKeys.add(mapped.structuralKey)) {
        triggers.add(mapped);
      }
    }

    return EvolutionChainNode(
      speciesId: link.species.id,
      speciesName: link.species.name,
      trigger: triggers.isEmpty ? null : triggers.first,
      triggers: triggers,
      evolvesTo: link.evolvesTo.map(toNode).toList(),
    );
  }

  static EvolutionTriggerInfo? _mapTrigger(EvolutionDetailResponse detail) {
    final trigger = EvolutionTriggerInfo(
      minLevel: detail.minLevel,
      trigger: detail.trigger?.name,
      itemSlug: detail.item?.name,
      timeOfDay: detail.timeOfDay,
      heldItemSlug: detail.heldItem?.name,
      minHappiness: detail.minHappiness,
      minAffection: detail.minAffection,
      minBeauty: detail.minBeauty,
      knownMoveSlug: detail.knownMove?.name,
      knownMoveTypeSlug: detail.knownMoveType?.name,
      tradeSpeciesSlug: detail.tradeSpecies?.name,
      locationSlug: detail.location?.name,
      needsOverworldRain: detail.needsOverworldRain,
      turnUpsideDown: detail.turnUpsideDown,
      gender: detail.gender,
      relativePhysicalStats: detail.relativePhysicalStats,
      partySpeciesSlug: detail.partySpecies?.name,
      partyTypeSlug: detail.partyType?.name,
    );

    return trigger.hasAnyCondition ? trigger : null;
  }
}
