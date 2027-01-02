import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/game_text_source.dart';
import 'package:pokedex_app/core/locale/resolved_game_text.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_ability_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_category_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_flavor_text_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_description_tts_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_about_section.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:riverpod/misc.dart';

import '../../../../helpers/l10n_test_helper.dart';

List<Override> _defaultGameTextOverrides() => [
  localizedCategoryProvider.overrideWith((ref, input) async => null),
  localizedAbilityProvider.overrideWith((ref, input) async {
    final slug = input.slug;
    if (slug.isEmpty) {
      return const ResolvedGameText(text: '—', source: GameTextSource.slug);
    }
    return ResolvedGameText(text: slug, source: GameTextSource.slug);
  }),
];

void main() {
  testWidgets('gender bar track renders with visible size', (tester) async {
    const pokemon = PokemonDetail(
      id: 1,
      name: 'bulbasaur',
      height: 7,
      weight: 69,
      types: [PokemonType.grass],
      stats: [PokemonStat(name: 'hp', baseStat: 45)],
      abilities: [PokemonAbility(name: 'overgrow', isHidden: false)],
      genderRate: 1,
      eggGroups: ['monster'],
    );

    await pumpLocalizedApp(
      tester,
      overrides: _defaultGameTextOverrides(),
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    expect(find.textContaining('87,5%'), findsOneWidget);
    expect(find.textContaining('12,5%'), findsOneWidget);

    final barSize = tester.getSize(find.byKey(const Key('gender_bar_track')));
    expect(barSize.height, 12);
    expect(barSize.width, greaterThan(100));
  });

  testWidgets('shows category genus instead of egg group', (tester) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [PokemonAbility(name: 'static', isHidden: false)],
      genderRate: 4,
      eggGroups: ['field'],
      category: 'Pokémon Rato',
    );

    await pumpLocalizedApp(
      tester,
      overrides: _defaultGameTextOverrides(),
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    expect(find.text('Pokémon Rato'), findsOneWidget);
    expect(find.text('field'), findsNothing);
  });

  testWidgets('hides English flavor text while MT is pending', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [PokemonAbility(name: 'static', isHidden: false)],
      genderRate: 4,
      eggGroups: ['field'],
      flavorText: 'When several electric Pokémon gather, a thunderstorm forms.',
    );
    final completer = Completer<ResolvedGameText?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ..._defaultGameTextOverrides(),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
          ),
          localizedFlavorTextProvider.overrideWith((ref, input) {
            return completer.future;
          }),
        ],
        child: MaterialApp(
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: PokemonDetailAboutSection(
                pokemon: pokemon,
                flavorTextEntries: [
                  {
                    'flavor_text':
                        'When several electric Pokémon gather, '
                        'a thunderstorm forms.',
                    'language': {'name': 'en'},
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('thunderstorm'), findsNothing);

    completer.complete(
      const ResolvedGameText(
        text:
            'Quando vários Pokémon elétricos se reúnem, formam-se tempestades.',
        source: GameTextSource.machineTranslated,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.textContaining('tempestades'),
      findsOneWidget,
    );
  });

  testWidgets('category and ability values wrap instead of ellipsizing', (
    tester,
  ) async {
    const longCategory = 'Super Extra Long Pokémon Category Name';
    const longAbility = 'super-extra-long-hidden-ability-name';
    const pokemon = PokemonDetail(
      id: 1,
      name: 'bulbasaur',
      height: 7,
      weight: 69,
      types: [PokemonType.grass],
      stats: [PokemonStat(name: 'hp', baseStat: 45)],
      abilities: [
        PokemonAbility(name: longAbility, isHidden: false),
      ],
      genderRate: 1,
      eggGroups: ['monster'],
      category: longCategory,
    );

    await pumpLocalizedApp(
      tester,
      overrides: _defaultGameTextOverrides(),
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    expect(find.text(longCategory), findsOneWidget);
    expect(find.text(longAbility), findsOneWidget);
    expect(find.textContaining('…'), findsNothing);
  });

  testWidgets('hides stale category while genus MT is pending', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [PokemonAbility(name: 'static', isHidden: false)],
      genderRate: 4,
      category: 'Mouse Pokémon',
      generaEntries: [
        {
          'genus': 'Mouse Pokémon',
          'language': {'name': 'en'},
        },
      ],
    );
    final completer = Completer<ResolvedGameText?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localizedAbilityProvider.overrideWith((ref, input) async {
            return const ResolvedGameText(
              text: '—',
              source: GameTextSource.slug,
            );
          }),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
          ),
          localizedCategoryProvider.overrideWith((ref, input) {
            return completer.future;
          }),
        ],
        child: MaterialApp(
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: PokemonDetailAboutSection(pokemon: pokemon),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Mouse Pokémon'), findsNothing);

    completer.complete(
      const ResolvedGameText(
        text: 'Pokémon Rato',
        source: GameTextSource.machineTranslated,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pokémon Rato'), findsOneWidget);
  });

  testWidgets('hides stale ability while resolving after locale change', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [
        PokemonAbility(name: 'Static', slug: 'static', isHidden: false),
      ],
      genderRate: 4,
      category: 'Mouse Pokémon',
    );
    final completer = Completer<ResolvedGameText>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localizedCategoryProvider.overrideWith((ref, input) async => null),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
          ),
          localizedAbilityProvider.overrideWith((ref, input) {
            return completer.future;
          }),
        ],
        child: MaterialApp(
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: PokemonDetailAboutSection(pokemon: pokemon),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Static'), findsNothing);

    completer.complete(
      const ResolvedGameText(
        text: 'Estaticidade',
        source: GameTextSource.official,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estaticidade'), findsOneWidget);
  });

  testWidgets('shows TTS button when flavor text is available', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 1,
      name: 'bulbasaur',
      height: 7,
      weight: 69,
      types: [PokemonType.grass],
      stats: [PokemonStat(name: 'hp', baseStat: 45)],
      abilities: [PokemonAbility(name: 'overgrow', isHidden: false)],
      genderRate: 1,
      eggGroups: ['monster'],
      flavorText: 'A strange seed was planted on its back at birth.',
    );

    await pumpLocalizedApp(
      tester,
      overrides: [
        ..._defaultGameTextOverrides(),
        localizedFlavorTextProvider.overrideWith((ref, input) async => null),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    expect(find.byKey(const Key('pokemon_description_tts_button')), findsOneWidget);
    expect(find.textContaining('strange seed'), findsOneWidget);
  });

  testWidgets('TTS button toggles play and stop via provider', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [PokemonAbility(name: 'static', isHidden: false)],
      genderRate: 4,
      eggGroups: ['field'],
      flavorText: 'When several electric Pokémon gather, a thunderstorm forms.',
    );

    final recorder = _RecordingDescriptionTtsForWidget();

    await pumpLocalizedApp(
      tester,
      overrides: [
        ..._defaultGameTextOverrides(),
        localizedFlavorTextProvider.overrideWith((ref, input) async => null),
        pokemonDescriptionTtsProvider.overrideWith(() => recorder),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('pokemon_description_tts_button')));
    await tester.pumpAndSettle();

    expect(recorder.speakCalls, hasLength(1));
    expect(recorder.speakCalls.single.text, pokemon.flavorText);

    await tester.tap(find.byKey(const Key('pokemon_description_tts_button')));
    await tester.pumpAndSettle();

    expect(recorder.stopCalls, hasLength(1));
  });

  testWidgets('renders single ability once inside titled abilities section', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 25,
      name: 'pikachu',
      height: 4,
      weight: 60,
      types: [PokemonType.electric],
      stats: [PokemonStat(name: 'hp', baseStat: 35)],
      abilities: [
        PokemonAbility(name: 'Static', slug: 'static', isHidden: false),
      ],
      genderRate: 4,
      category: 'Mouse Pokémon',
    );

    await pumpLocalizedApp(
      tester,
      overrides: _defaultGameTextOverrides(),
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(
            pokemon: pokemon,
            abilitiesTitle: 'Abilities',
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('pokemon_abilities_section')), findsOneWidget);
    expect(find.text('Abilities'), findsOneWidget);
    expect(find.byKey(const ValueKey('ability_chip_static')), findsOneWidget);
    expect(find.text('static'), findsOneWidget);
  });

  testWidgets('renders normal and hidden abilities once each without duplicates', (
    tester,
  ) async {
    const pokemon = PokemonDetail(
      id: 6,
      name: 'charizard',
      height: 17,
      weight: 905,
      types: [PokemonType.fire, PokemonType.flying],
      stats: [PokemonStat(name: 'hp', baseStat: 78)],
      abilities: [
        PokemonAbility(name: 'Blaze', slug: 'blaze', isHidden: false),
        PokemonAbility(
          name: 'Solar Power',
          slug: 'solar-power',
          isHidden: true,
        ),
      ],
      genderRate: 1,
      category: 'Flame Pokémon',
    );

    await pumpLocalizedApp(
      tester,
      overrides: _defaultGameTextOverrides(),
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonDetailAboutSection(pokemon: pokemon),
        ),
      ),
    );

    expect(find.byKey(const Key('pokemon_abilities_section')), findsOneWidget);
    expect(find.byKey(const ValueKey('ability_chip_blaze')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ability_chip_solar-power')),
      findsOneWidget,
    );
    expect(find.text('blaze'), findsOneWidget);
    expect(find.textContaining('solar-power'), findsOneWidget);
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}

class _RecordingDescriptionTtsForWidget extends PokemonDescriptionTtsNotifier {
  final List<({String text, AppLocale locale})> speakCalls = [];
  final List<void Function()> stopCalls = [];

  @override
  PokemonDescriptionTtsState build() => const PokemonDescriptionTtsState();

  @override
  Future<void> speak({
    required String text,
    required AppLocale locale,
  }) async {
    speakCalls.add((text: text, locale: locale));
    state = const PokemonDescriptionTtsState(
      status: PokemonDescriptionTtsStatus.speaking,
    );
  }

  @override
  Future<void> stop() async {
    stopCalls.add(() {});
    state = const PokemonDescriptionTtsState();
  }
}
