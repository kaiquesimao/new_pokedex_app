import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_weakness_section.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

Future<void> _pumpSection(
  WidgetTester tester, {
  required List<PokemonType> types,
  required ThemeData theme,
  AppLocale locale = AppLocale.en,
  TypeEffectivenessLabels? labels,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      locale: locale.materialLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: PokemonWeaknessSection(
            types: types,
            labels: labels,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    final mode = entry.key;
    final theme = entry.value;

    testWidgets(
      'renders all five multiplier buckets for Charizard in $mode mode',
      (tester) async {
        await _pumpSection(
          tester,
          types: const [PokemonType.fire, PokemonType.flying],
          theme: theme,
        );

        for (final badge in const ['4×', '2×', '0.5×', '0.25×', '0×']) {
          expect(find.text(badge), findsOneWidget);
          expect(
            find.byKey(ValueKey('type_effectiveness_bucket_$badge')),
            findsOneWidget,
          );
        }

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_4×')),
            matching: find.text('Rock'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_2×')),
            matching: find.text('Electric'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_2×')),
            matching: find.text('Water'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_0.25×')),
            matching: find.text('Bug'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_0.25×')),
            matching: find.text('Grass'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('type_effectiveness_bucket_0×')),
            matching: find.text('Ground'),
          ),
          findsOneWidget,
        );

        // Ice is neutral (0.5 * 2.0 = 1.0) and must not appear.
        expect(find.text('Ice'), findsNothing);
      },
    );
  }

  testWidgets('hides empty buckets for single-type Pokémon', (tester) async {
    await _pumpSection(
      tester,
      types: const [PokemonType.water],
      theme: AppTheme.light,
    );

    expect(find.text('4×'), findsNothing);
    expect(find.text('0.25×'), findsNothing);
    expect(find.text('0×'), findsNothing);
    expect(find.text('2×'), findsOneWidget);
    expect(find.text('0.5×'), findsOneWidget);
  });

  testWidgets('renders nothing when types list is empty', (tester) async {
    await _pumpSection(
      tester,
      types: const [],
      theme: AppTheme.light,
    );

    expect(find.text('4×'), findsNothing);
    expect(find.text('2×'), findsNothing);
    expect(find.text('0.5×'), findsNothing);
    expect(find.text('0.25×'), findsNothing);
    expect(find.text('0×'), findsNothing);
    expect(find.byType(SizedBox), findsWidgets);
  });

  testWidgets('uses custom TypeEffectivenessLabels when provided', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      types: const [PokemonType.fire, PokemonType.flying],
      theme: AppTheme.light,
      locale: AppLocale.pt,
      labels: const TypeEffectivenessLabels(
        title: 'Efetividade de tipos',
        quadWeak: 'Muito fraco',
        doubleWeak: 'Fraco',
        halfResist: 'Resistente',
        quarterResist: 'Muito resistente',
        immune: 'Imune',
      ),
    );

    expect(find.text('Efetividade de tipos'), findsOneWidget);
    expect(find.text('Muito fraco'), findsOneWidget);
    expect(find.text('Fraco'), findsOneWidget);
    expect(find.text('Resistente'), findsOneWidget);
    expect(find.text('Muito resistente'), findsOneWidget);
    expect(find.text('Imune'), findsOneWidget);
  });
}
