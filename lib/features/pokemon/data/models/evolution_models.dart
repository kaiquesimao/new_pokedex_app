import 'package:pokedex_app/features/pokemon/data/models/pokemon_models.dart';

class const EvolutionChainResponse({
  required final int id,
  required final ChainLinkResponse chain,
}) {
  factory fromJson(Map<String, dynamic> json) {
    return EvolutionChainResponse(
      id: json['id'] as int? ?? 0,
      chain: ChainLinkResponse.fromJson(
        json['chain'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chain': chain.toJson(),
    };
  }
}

class const ChainLinkResponse({
  required final NamedApiResource species,
  required final List<ChainLinkResponse> evolvesTo,
  required final List<EvolutionDetailResponse> evolutionDetails,
}) {
  factory fromJson(Map<String, dynamic> json) {
    return ChainLinkResponse(
      species: NamedApiResource.fromJson(
        json['species'] as Map<String, dynamic>? ?? {},
      ),
      evolvesTo: (json['evolves_to'] as List<dynamic>? ?? [])
          .map((e) => ChainLinkResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      evolutionDetails: (json['evolution_details'] as List<dynamic>? ?? [])
          .map(
            (e) => EvolutionDetailResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'species': species.toJson(),
      'evolves_to': evolvesTo.map((e) => e.toJson()).toList(),
      'evolution_details': evolutionDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class const EvolutionDetailResponse({
  final int? minLevel,
  final NamedApiResource? trigger,
  final NamedApiResource? item,
  final String? timeOfDay,
  final NamedApiResource? heldItem,
  final int? minHappiness,
  final int? minAffection,
  final int? minBeauty,
  final NamedApiResource? knownMove,
  final NamedApiResource? knownMoveType,
  final NamedApiResource? tradeSpecies,
  final NamedApiResource? location,
  final bool needsOverworldRain = false,
  final bool turnUpsideDown = false,
  final int? gender,
  final int? relativePhysicalStats,
  final NamedApiResource? partySpecies,
  final NamedApiResource? partyType,
}) {
  factory fromJson(Map<String, dynamic> json) {
    return EvolutionDetailResponse(
      minLevel: _parseInt(json['min_level']),
      trigger: _parseResource(json['trigger']),
      item: _parseResource(json['item']),
      timeOfDay: _parseString(json['time_of_day']),
      heldItem: _parseResource(json['held_item']),
      minHappiness: _parseInt(json['min_happiness']),
      minAffection: _parseInt(json['min_affection']),
      minBeauty: _parseInt(json['min_beauty']),
      knownMove: _parseResource(json['known_move']),
      knownMoveType: _parseResource(json['known_move_type']),
      tradeSpecies: _parseResource(json['trade_species']),
      location: _parseResource(json['location']),
      needsOverworldRain: _parseBool(json['needs_overworld_rain']),
      turnUpsideDown: _parseBool(json['turn_upside_down']),
      gender: _parseInt(json['gender']),
      relativePhysicalStats: _parseInt(json['relative_physical_stats']),
      partySpecies: _parseResource(json['party_species']),
      partyType: _parseResource(json['party_type']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min_level': minLevel,
      'trigger': trigger?.toJson(),
      'item': item?.toJson(),
      'time_of_day': timeOfDay,
      'held_item': heldItem?.toJson(),
      'min_happiness': minHappiness,
      'min_affection': minAffection,
      'min_beauty': minBeauty,
      'known_move': knownMove?.toJson(),
      'known_move_type': knownMoveType?.toJson(),
      'trade_species': tradeSpecies?.toJson(),
      'location': location?.toJson(),
      'needs_overworld_rain': needsOverworldRain,
      'turn_upside_down': turnUpsideDown,
      'gender': gender,
      'relative_physical_stats': relativePhysicalStats,
      'party_species': partySpecies?.toJson(),
      'party_type': partyType?.toJson(),
    };
  }

  static NamedApiResource? _parseResource(Object? value) {
    if (value is Map<String, dynamic>) {
      final resource = NamedApiResource.fromJson(value);
      if (resource.name.isEmpty && resource.url.isEmpty) return null;
      return resource;
    }
    return null;
  }

  static int? _parseInt(Object? value) => value is int ? value : null;

  static bool _parseBool(Object? value) => value is bool && value;

  static String? _parseString(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    return null;
  }
}
