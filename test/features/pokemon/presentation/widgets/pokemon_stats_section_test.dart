import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_stats_radar_chart.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_stats_section.dart';
import 'package:pokedex_app/shared/widgets/pokemon_stat_bar.dart';

const _pikachu = PokemonDetail(
  id: 25,
  name: 'pikachu',
  height: 4,
  weight: 60,
  types: [PokemonType.electric],
  abilities: [PokemonAbility(name: 'static', isHidden: false)],
  stats: [
    PokemonStat(name: 'hp', baseStat: 35),
    PokemonStat(name: 'attack', baseStat: 55),
    PokemonStat(name: 'defense', baseStat: 40),
    PokemonStat(name: 'special-attack', baseStat: 50),
    PokemonStat(name: 'special-defense', baseStat: 50),
    PokemonStat(name: 'speed', baseStat: 90),
  ],
);

const _shedinja = PokemonDetail(
  id: 292,
  name: 'shedinja',
  height: 8,
  weight: 12,
  types: [PokemonType.bug, PokemonType.ghost],
  abilities: [PokemonAbility(name: 'wonder-guard', isHidden: false)],
  stats: [
    PokemonStat(name: 'hp', baseStat: 1),
    PokemonStat(name: 'attack', baseStat: 90),
    PokemonStat(name: 'defense', baseStat: 45),
    PokemonStat(name: 'special-attack', baseStat: 30),
    PokemonStat(name: 'special-defense', baseStat: 30),
    PokemonStat(name: 'speed', baseStat: 40),
  ],
);

Future<void> _pumpSection(
  WidgetTester tester, {
  PokemonDetail pokemon = _pikachu,
  ThemeData? theme,
  double width = 360,
  Color? accentColor,
  PokemonStatsLabels? labels,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: PokemonStatsSection(
            pokemon: pokemon,
            accentColor: accentColor,
            labels: labels,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('collapses and expands stats section on header tap', (
    tester,
  ) async {
    await _pumpSection(tester);

    expect(find.byType(PokemonStatBar), findsNWidgets(6));
    expect(find.text('320'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pokemon_stats_header_toggle')));
    await tester.pumpAndSettle();

    expect(find.byType(PokemonStatBar), findsNothing);
    expect(find.byKey(const Key('pokemon_stats_view_radar')), findsNothing);

    await tester.tap(find.byKey(const Key('pokemon_stats_header_toggle')));
    await tester.pumpAndSettle();

    expect(find.byType(PokemonStatBar), findsNWidgets(6));
  });

  testWidgets('switches between Bars and Radar view modes', (tester) async {
    await _pumpSection(tester);

    expect(find.byType(PokemonStatBar), findsNWidgets(6));
    expect(find.byType(PokemonStatsRadarChart), findsNothing);

    await tester.tap(find.byKey(const Key('pokemon_stats_view_radar')));
    await tester.pumpAndSettle();

    expect(find.byType(PokemonStatsRadarChart), findsOneWidget);
    expect(find.byType(PokemonStatBar), findsNothing);

    await tester.tap(find.byKey(const Key('pokemon_stats_view_bars')));
    await tester.pumpAndSettle();

    expect(find.byType(PokemonStatBar), findsNWidgets(6));
    expect(find.byType(PokemonStatsRadarChart), findsNothing);
  });

  testWidgets(
    'switches Base / Lv. 50 / Lv. 100 and shows assumptions caption',
    (tester) async {
      await _pumpSection(tester);

      // Base mode hides assumptions caption.
      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsNothing,
      );

      // Lv. 50 displays exact range and caption.
      await tester.tap(find.byKey(const Key('pokemon_stats_level_50')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsOneWidget,
      );
      expect(
        find.text('Min: 0 IV, 0 EV · Max: 31 IV, 252 EV · Neutral nature'),
        findsOneWidget,
      );
      expect(find.text('95 – 142'), findsNWidgets(2)); // HP and Speed

      // Lv. 100 updates ranges and keeps caption visible.
      await tester.tap(find.byKey(const Key('pokemon_stats_level_100')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsOneWidget,
      );
      expect(find.text('180 – 274'), findsOneWidget);
      expect(find.text('185 – 279'), findsOneWidget);

      // Back to Base hides caption again.
      await tester.tap(find.byKey(const Key('pokemon_stats_level_base')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsNothing,
      );
    },
  );

  testWidgets('Shedinja HP renders single value 1 at Lv. 50', (tester) async {
    await _pumpSection(tester, pokemon: _shedinja);

    await tester.tap(find.byKey(const Key('pokemon_stats_level_50')));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('1 – 1'), findsNothing);
  });

  testWidgets('no overflow on 360px width in light and dark themes', (
    tester,
  ) async {
    const ptLabels = PokemonStatsLabels(
      title: 'Estatísticas',
      viewBars: 'Barras',
      level50: 'Nív. 50',
      level100: 'Nív. 100',
      assumptionsCaption:
          'Mín.: 0 IV, 0 EV · Máx.: 31 IV, 252 EV · Natureza neutra',
      attack: 'Ataque',
      defense: 'Defesa',
      specialAttack: 'Atq. Esp.',
      specialDefense: 'Def. Esp.',
      speed: 'Velocidade',
    );

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await _pumpSection(
        tester,
        theme: theme,
        accentColor: const Color(0xFFE5C531),
        labels: ptLabels,
      );

      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_level_100')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_view_radar')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_level_50')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
