import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_stat_calculator.dart';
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
    'switches Base / By level slider, presets, and shows assumptions card',
    (tester) async {
      await _pumpSection(tester);

      // Base mode hides slider and assumptions card.
      expect(find.byKey(const Key('pokemon_stats_level_slider')), findsNothing);
      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsNothing,
      );

      // Switch to By level -> defaults to Lv. 50.
      await tester.tap(find.byKey(const Key('pokemon_stats_level_custom')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('pokemon_stats_level_slider')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsOneWidget,
      );
      expect(find.text('Calculation parameters'), findsOneWidget);
      expect(find.text('Min: 0 IV · 0 EV'), findsOneWidget);
      expect(find.text('Max: 31 IV · 252 EV'), findsOneWidget);
      expect(find.text('Neutral nature (1.0×)'), findsOneWidget);
      expect(find.text('95 – 142'), findsNWidgets(2)); // HP and Speed

      // Preset Lv. 100 updates badge and stat ranges.
      await tester.tap(find.byKey(const Key('pokemon_stats_preset_100')));
      await tester.pumpAndSettle();

      expect(find.text('180 – 274'), findsOneWidget);
      expect(find.text('185 – 279'), findsOneWidget);

      // Preset Lv. 1 updates badge and stat ranges.
      await tester.tap(find.byKey(const Key('pokemon_stats_preset_1')));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Slider>(find.byKey(const Key('pokemon_stats_level_slider'))).value,
        1,
      );
      final lv1Range = calculateStatRange(
        statName: 'hp',
        baseStat: 35,
        level: 1,
      );
      expect(find.text('${lv1Range.min} – ${lv1Range.max}'), findsOneWidget);

      // Drag slider to update level dynamically.
      final slider = tester.widget<Slider>(
        find.byKey(const Key('pokemon_stats_level_slider')),
      );
      slider.onChanged!(50);
      await tester.pumpAndSettle();
      expect(find.text('95 – 142'), findsNWidgets(2));

      // Back to Base hides slider and assumptions card.
      await tester.tap(find.byKey(const Key('pokemon_stats_level_base')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pokemon_stats_level_slider')), findsNothing);
      expect(
        find.byKey(const Key('pokemon_stats_assumptions_caption')),
        findsNothing,
      );
    },
  );

  testWidgets('radar uses fixed 714 ceiling in level mode so polygon scales', (
    tester,
  ) async {
    await _pumpSection(tester);

    await tester.tap(find.byKey(const Key('pokemon_stats_view_radar')));
    await tester.pumpAndSettle();

    final baseChart = tester.widget<PokemonStatsRadarChart>(
      find.byKey(const Key('pokemon_stats_radar_chart')),
    );
    expect(baseChart.maxValue, kBaseStatDisplayMax);

    await tester.tap(find.byKey(const Key('pokemon_stats_level_custom')));
    await tester.pumpAndSettle();

    final lv50Chart = tester.widget<PokemonStatsRadarChart>(
      find.byKey(const Key('pokemon_stats_radar_chart')),
    );
    expect(lv50Chart.maxValue, kLevelStatDisplayMax);
    final lv50Hp = lv50Chart.entries.firstWhere((e) => e.apiName == 'hp').value;

    await tester.tap(find.byKey(const Key('pokemon_stats_preset_100')));
    await tester.pumpAndSettle();

    final lv100Chart = tester.widget<PokemonStatsRadarChart>(
      find.byKey(const Key('pokemon_stats_radar_chart')),
    );
    expect(lv100Chart.maxValue, kLevelStatDisplayMax);
    final lv100Hp = lv100Chart.entries
        .firstWhere((e) => e.apiName == 'hp')
        .value;

    expect(lv100Hp, greaterThan(lv50Hp));
  });

  testWidgets('Shedinja HP renders single value 1 at Lv. 50', (tester) async {
    await _pumpSection(tester, pokemon: _shedinja);

    await tester.tap(find.byKey(const Key('pokemon_stats_level_custom')));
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
      levelModeLabel: 'Por nível',
      levelShortPrefix: 'Nív.',
      assumptionsTitle: 'Parâmetros de cálculo',
      assumptionsMinLabel: 'Mín: 0 IV · 0 EV',
      assumptionsMaxLabel: 'Máx: 31 IV · 252 EV',
      assumptionsNatureLabel: 'Natureza neutra (1,0×)',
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

      await tester.tap(find.byKey(const Key('pokemon_stats_level_custom')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_preset_100')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_view_radar')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('pokemon_stats_preset_50')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
