import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon/data/mappers/evolution_mapper.dart';
import 'package:pokedex_app/features/pokemon/data/models/evolution_models.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_en.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_pt.dart';

ChainLinkResponse _chainLink({
  required String name,
  required int id,
  List<Map<String, dynamic>> evolutionDetails = const [],
  List<Map<String, dynamic>> evolvesTo = const [],
}) {
  return ChainLinkResponse.fromJson({
    'species': {
      'name': name,
      'url': 'https://pokeapi.co/api/v2/pokemon-species/$id/',
    },
    'evolution_details': evolutionDetails,
    'evolves_to': evolvesTo,
  });
}

void main() {
  final en = AppLocalizationsEn();
  final pt = AppLocalizationsPt();

  test('toNode maps bulbasaur evolution chain correctly', () async {
    final jsonString = await File(
      'test/fixtures/bulbasaur_evolution_chain.json',
    ).readAsString();
    final response = EvolutionChainResponse.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );

    final root = EvolutionMapper.toNode(response.chain);

    expect(root.speciesName, 'bulbasaur');
    expect(root.speciesId, 1);
    expect(root.evolvesTo, hasLength(1));

    final ivysaur = root.evolvesTo.first;
    expect(ivysaur.speciesName, 'ivysaur');
    expect(ivysaur.trigger?.minLevel, 16);
    expect(ivysaur.triggers, hasLength(1));
    expect(ivysaur.trigger?.displayLabel(pt), 'Nível 16');

    final venusaur = ivysaur.evolvesTo.first;
    expect(venusaur.speciesName, 'venusaur');
    expect(venusaur.trigger?.minLevel, 32);
    expect(venusaur.evolvesTo, isEmpty);
  });

  test('maps friendship and time of day for Umbreon and Espeon', () {
    final umbreon = EvolutionMapper.toNode(
      _chainLink(
        name: 'umbreon',
        id: 197,
        evolutionDetails: [
          {
            'min_happiness': 160,
            'time_of_day': 'night',
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );
    final espeon = EvolutionMapper.toNode(
      _chainLink(
        name: 'espeon',
        id: 196,
        evolutionDetails: [
          {
            'min_happiness': 160,
            'time_of_day': 'day',
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(umbreon.trigger?.minHappiness, 160);
    expect(umbreon.trigger?.timeOfDay, 'night');
    expect(umbreon.trigger?.displayLabel(en), 'Friendship · At night');
    expect(espeon.trigger?.displayLabel(en), 'Friendship · During the day');
  });

  test('maps affection and knownMoveType for Sylveon', () {
    final sylveon = EvolutionMapper.toNode(
      _chainLink(
        name: 'sylveon',
        id: 700,
        evolutionDetails: [
          {
            'min_affection': 2,
            'known_move_type': {'name': 'fairy'},
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(sylveon.trigger?.minAffection, 2);
    expect(sylveon.trigger?.knownMoveTypeSlug, 'fairy');
    expect(sylveon.trigger?.displayLabel(en), 'Affection · Knows Fairy move');
  });

  test('maps multiple evolution_details for Feebas to Milotic', () {
    final milotic = EvolutionMapper.toNode(
      _chainLink(
        name: 'milotic',
        id: 350,
        evolutionDetails: [
          {
            'held_item': {'name': 'prism-scale'},
            'trigger': {'name': 'trade'},
          },
          {
            'min_beauty': 170,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(milotic.triggers, hasLength(2));
    expect(milotic.trigger, same(milotic.triggers.first));
    expect(milotic.displayTriggerLabels(en), [
      'Trade · Holding Prism Scale',
      'Beauty 170+',
    ]);
    expect(
      milotic.displayTriggerLabel(en),
      'Trade · Holding Prism Scale / Beauty 170+',
    );
  });

  test('deduplicates structurally identical evolution_details', () {
    final node = EvolutionMapper.toNode(
      _chainLink(
        name: 'scizor',
        id: 212,
        evolutionDetails: [
          {
            'held_item': {'name': 'metal-coat'},
            'trigger': {'name': 'trade'},
          },
          {
            'held_item': {'name': 'metal-coat'},
            'trigger': {'name': 'trade'},
          },
        ],
      ),
    );

    expect(node.triggers, hasLength(1));
    expect(node.trigger?.displayLabel(en), 'Trade · Holding Metal Coat');
  });

  test('maps trade species for Karrablast to Escavalier', () {
    final escavalier = EvolutionMapper.toNode(
      _chainLink(
        name: 'escavalier',
        id: 589,
        evolutionDetails: [
          {
            'trade_species': {'name': 'shelmet'},
            'trigger': {'name': 'trade'},
          },
        ],
      ),
    );

    expect(escavalier.trigger?.tradeSpeciesSlug, 'shelmet');
    expect(escavalier.trigger?.displayLabel(en), 'Trade for Shelmet');
  });

  test('maps turn_upside_down for Inkay to Malamar', () {
    final malamar = EvolutionMapper.toNode(
      _chainLink(
        name: 'malamar',
        id: 687,
        evolutionDetails: [
          {
            'min_level': 30,
            'turn_upside_down': true,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(malamar.trigger?.turnUpsideDown, isTrue);
    expect(
      malamar.trigger?.displayLabel(en),
      'Level 30 · Turn device upside down',
    );
  });

  test('maps needs_overworld_rain for Goodra', () {
    final goodra = EvolutionMapper.toNode(
      _chainLink(
        name: 'goodra',
        id: 706,
        evolutionDetails: [
          {
            'min_level': 50,
            'needs_overworld_rain': true,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(goodra.trigger?.needsOverworldRain, isTrue);
    expect(goodra.trigger?.displayLabel(en), 'Level 50 · Rain');
  });

  test('maps gender for Salandit to Salazzle', () {
    final salazzle = EvolutionMapper.toNode(
      _chainLink(
        name: 'salazzle',
        id: 758,
        evolutionDetails: [
          {
            'gender': 1,
            'min_level': 33,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(salazzle.trigger?.gender, 1);
    expect(salazzle.trigger?.displayLabel(en), 'Female · Level 33');
  });

  test('maps relative_physical_stats for Tyrogue evolutions', () {
    final hitmonlee = EvolutionMapper.toNode(
      _chainLink(
        name: 'hitmonlee',
        id: 106,
        evolutionDetails: [
          {
            'min_level': 20,
            'relative_physical_stats': 1,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );
    final hitmonchan = EvolutionMapper.toNode(
      _chainLink(
        name: 'hitmonchan',
        id: 107,
        evolutionDetails: [
          {
            'min_level': 20,
            'relative_physical_stats': -1,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );
    final hitmontop = EvolutionMapper.toNode(
      _chainLink(
        name: 'hitmontop',
        id: 237,
        evolutionDetails: [
          {
            'min_level': 20,
            'relative_physical_stats': 0,
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(hitmonlee.trigger?.displayLabel(en), 'Level 20 · Atk > Def');
    expect(hitmonchan.trigger?.displayLabel(en), 'Level 20 · Atk < Def');
    expect(hitmontop.trigger?.displayLabel(en), 'Level 20 · Atk = Def');
  });

  test('maps party_species for Mantyke to Mantine', () {
    final mantine = EvolutionMapper.toNode(
      _chainLink(
        name: 'mantine',
        id: 226,
        evolutionDetails: [
          {
            'party_species': {'name': 'remoraid'},
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(mantine.trigger?.partySpeciesSlug, 'remoraid');
    expect(mantine.trigger?.displayLabel(en), 'Party has Remoraid');
  });

  test('maps party_type for Pancham to Pangoro', () {
    final pangoro = EvolutionMapper.toNode(
      _chainLink(
        name: 'pangoro',
        id: 675,
        evolutionDetails: [
          {
            'min_level': 32,
            'party_type': {'name': 'dark'},
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(pangoro.trigger?.partyTypeSlug, 'dark');
    expect(pangoro.trigger?.displayLabel(en), 'Level 32 · Party has Dark type');
  });

  test('maps known_move for Aipom to Ambipom', () {
    final ambipom = EvolutionMapper.toNode(
      _chainLink(
        name: 'ambipom',
        id: 424,
        evolutionDetails: [
          {
            'known_move': {'name': 'double-hit'},
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(ambipom.trigger?.knownMoveSlug, 'double-hit');
    expect(ambipom.trigger?.displayLabel(en), 'Knows Double Hit');
  });

  test('maps location for Leafeon', () {
    final leafeon = EvolutionMapper.toNode(
      _chainLink(
        name: 'leafeon',
        id: 470,
        evolutionDetails: [
          {
            'location': {'name': 'eterna-forest'},
            'trigger': {'name': 'level-up'},
          },
        ],
      ),
    );

    expect(leafeon.trigger?.locationSlug, 'eterna-forest');
    expect(leafeon.trigger?.displayLabel(en), 'Near Eterna Forest');
  });

  test('ignores empty evolution_details entries and supports custom labels', () {
    final emptyNode = EvolutionMapper.toNode(
      _chainLink(
        name: 'eevee',
        id: 133,
        evolutionDetails: [
          {'time_of_day': '', 'needs_overworld_rain': false},
        ],
      ),
    );
    expect(emptyNode.trigger, isNull);
    expect(emptyNode.triggers, isEmpty);
    expect(emptyNode.effectiveTriggers, isEmpty);

    const legacyNode = EvolutionChainNode(
      speciesId: 197,
      speciesName: 'umbreon',
      trigger: EvolutionTriggerInfo(minHappiness: 160, timeOfDay: 'night'),
    );
    expect(legacyNode.effectiveTriggers, hasLength(1));
    expect(
      legacyNode.displayTriggerLabel(
        pt,
        labels: const EvolutionTriggerLabels(friendship: 'Amizade'),
      ),
      'Amizade · À noite',
    );
  });
}
