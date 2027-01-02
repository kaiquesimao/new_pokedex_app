import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';
import 'package:pokedex_app/shared/widgets/evolution_chain_node.dart';

import '../../helpers/l10n_test_helper.dart';

void main() {
  testWidgets('evolution card shows name, number and level connector', (
    tester,
  ) async {
    const root = EvolutionChainNode(
      speciesId: 1,
      speciesName: 'bulbasaur',
      types: [PokemonType.grass, PokemonType.poison],
      evolvesTo: [
        EvolutionChainNode(
          speciesId: 2,
          speciesName: 'ivysaur',
          types: [PokemonType.grass, PokemonType.poison],
          trigger: EvolutionTriggerInfo(minLevel: 16),
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      child: const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: EvolutionChainTree(
            root: root,
            currentSpeciesId: 1,
            embedded: true,
          ),
        ),
      ),
    );

    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('Nº001'), findsOneWidget);
    expect(find.text('Nível 16'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
  });

  testWidgets('renders compound trigger without overflow at 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const root = EvolutionChainNode(
      speciesId: 686,
      speciesName: 'inkay',
      types: [PokemonType.dark, PokemonType.psychic],
      evolvesTo: [
        EvolutionChainNode(
          speciesId: 687,
          speciesName: 'malamar',
          types: [PokemonType.dark, PokemonType.psychic],
          trigger: EvolutionTriggerInfo(
            minLevel: 30,
            turnUpsideDown: true,
            trigger: 'level-up',
          ),
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            width: 328,
            child: EvolutionChainTree(
              root: root,
              currentSpeciesId: 686,
              embedded: true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Level 30 · Turn device upside down'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders multiple alternate triggers joined by slash', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const root = EvolutionChainNode(
      speciesId: 349,
      speciesName: 'feebas',
      types: [PokemonType.water],
      evolvesTo: [
        EvolutionChainNode(
          speciesId: 350,
          speciesName: 'milotic',
          types: [PokemonType.water],
          triggers: [
            EvolutionTriggerInfo(trigger: 'trade', heldItemSlug: 'prism-scale'),
            EvolutionTriggerInfo(trigger: 'level-up', minBeauty: 170),
          ],
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            width: 328,
            child: EvolutionChainTree(
              root: root,
              currentSpeciesId: 349,
              embedded: true,
            ),
          ),
        ),
      ),
    );

    expect(
      find.text('Trade · Holding Prism Scale / Beauty 170+'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders branching Eevee-like tree without overflow at 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const root = EvolutionChainNode(
      speciesId: 133,
      speciesName: 'eevee',
      types: [PokemonType.normal],
      evolvesTo: [
        EvolutionChainNode(
          speciesId: 196,
          speciesName: 'espeon',
          types: [PokemonType.psychic],
          triggers: [
            EvolutionTriggerInfo(
              minHappiness: 160,
              timeOfDay: 'day',
              trigger: 'level-up',
            ),
          ],
        ),
        EvolutionChainNode(
          speciesId: 197,
          speciesName: 'umbreon',
          types: [PokemonType.dark],
          triggers: [
            EvolutionTriggerInfo(
              minHappiness: 160,
              timeOfDay: 'night',
              trigger: 'level-up',
            ),
          ],
        ),
        EvolutionChainNode(
          speciesId: 700,
          speciesName: 'sylveon',
          types: [PokemonType.fairy],
          triggers: [
            EvolutionTriggerInfo(
              minAffection: 2,
              knownMoveTypeSlug: 'fairy',
              trigger: 'level-up',
            ),
          ],
        ),
        EvolutionChainNode(
          speciesId: 470,
          speciesName: 'leafeon',
          types: [PokemonType.grass],
          triggers: [
            EvolutionTriggerInfo(
              locationSlug: 'eterna-forest',
              trigger: 'level-up',
            ),
            EvolutionTriggerInfo(itemSlug: 'leaf-stone', trigger: 'use-item'),
          ],
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(
        body: SizedBox(
          width: 360,
          child: EvolutionChainTree(root: root, currentSpeciesId: 133),
        ),
      ),
    );

    expect(find.text('Friendship · During the day'), findsOneWidget);
    expect(find.text('Friendship · At night'), findsOneWidget);
    expect(find.text('Affection · Knows Fairy move'), findsOneWidget);
    expect(find.text('Near Eterna Forest / Leaf Stone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EvolutionChainConnector keeps label parameter compatibility', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(
        body: EvolutionChainConnector(label: 'Trade for Shelmet'),
      ),
    );

    expect(find.text('Trade for Shelmet'), findsOneWidget);
  });
}
