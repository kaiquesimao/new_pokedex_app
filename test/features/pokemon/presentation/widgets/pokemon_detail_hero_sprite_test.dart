import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/game_text_source.dart';
import 'package:pokedex_app/core/locale/resolved_game_text.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_sprite_variant.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_sprite_variant_labels.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_ability_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_category_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_flavor_text_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_cry_player_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_detail_bundle_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_detail_sprite_variants_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_header.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_sprite_carousel.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/features/recent_pokemon/presentation/providers/recent_pokemon_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pokemon = PokemonDetail(
  id: 6,
  name: 'charizard',
  height: 17,
  weight: 905,
  types: [PokemonType.fire, PokemonType.flying],
  stats: [PokemonStat(name: 'attack', baseStat: 84)],
  abilities: [PokemonAbility(name: 'Blaze', slug: 'blaze', isHidden: false)],
  spriteUrl: 'https://example.com/6.png',
  cryUrl: 'https://example.com/6.ogg',
);

const _megaX = PokemonDetail(
  id: 10034,
  name: 'charizard-mega-x',
  height: 17,
  weight: 1105,
  types: [PokemonType.fire, PokemonType.dragon],
  stats: [PokemonStat(name: 'attack', baseStat: 130)],
  abilities: [
    PokemonAbility(name: 'Tough Claws', slug: 'tough-claws', isHidden: false),
  ],
  spriteUrl: 'https://example.com/10034.png',
  cryUrl: 'https://example.com/10034.ogg',
);

class _RecordingCryPlayerNotifier extends PokemonCryPlayerNotifier {
  final List<({String? cryUrl, String? legacyCryUrl, int? pokemonId})> calls =
      [];

  @override
  PokemonCryPlayerState build() => const PokemonCryPlayerState();

  @override
  Future<void> playCry({
    String? cryUrl,
    String? legacyCryUrl,
    int? pokemonId,
  }) async {
    calls.add((
      cryUrl: cryUrl,
      legacyCryUrl: legacyCryUrl,
      pokemonId: pokemonId,
    ));
  }
}

void main() {
  testWidgets('shows mini loading while extra forms are fetched', (
    tester,
  ) async {
    final completer = Completer<List<PokemonSpriteVariant>>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
          ),
          pokemonDetailSpriteVariantsProvider.overrideWith(
            (ref, id) => completer.future,
          ),
        ],
        child: MaterialApp(
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: PokemonDetailHeroSprite(
              pokemonId: 6,
              pokemon: _pokemon,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Carregando formas'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.byType(PokemonDetailSpriteCarousel), findsNothing);

    completer.complete(const [
      PokemonSpriteVariant(
        imageUrl: 'https://example.com/6.png',
        pokemonId: 6,
        labelKey: PokemonSpriteVariantLabelKeys.normal,
      ),
      PokemonSpriteVariant(
        imageUrl: 'https://example.com/6-shiny.png',
        pokemonId: 6,
        labelKey: PokemonSpriteVariantLabelKeys.shiny,
        isShiny: true,
      ),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.bySemanticsLabel('Carregando formas'), findsNothing);
    expect(find.text('Normal · 1/2'), findsOneWidget);
    expect(find.byType(PokemonDetailSpriteCarousel), findsOneWidget);
  });

  testWidgets('single-variant sprite plays cry on tap without overlay button', (
    tester,
  ) async {
    final recorder = _RecordingCryPlayerNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
          ),
          pokemonCryPlayerProvider.overrideWith(() => recorder),
        ],
        child: MaterialApp(
          locale: AppLocale.pt.materialLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: PokemonDetailTappableSprite(
              pokemonId: 6,
              imageUrl: 'https://example.com/6.png',
              cryUrl: 'https://example.com/6.ogg',
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('pokemon_cry_play_button')), findsNothing);

    await tester.tap(find.byType(PokemonSpriteImage));
    await tester.pump();

    expect(recorder.calls, hasLength(1));
    expect(recorder.calls.single.pokemonId, 6);
    expect(recorder.calls.single.cryUrl, 'https://example.com/6.ogg');
  });

  testWidgets(
    'carousel arrows navigate pages, show X/Y counter, and fire onVariantChanged',
    (tester) async {
      final recorder = _RecordingCryPlayerNotifier();
      final changed = <PokemonSpriteVariant>[];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileSettingsProvider.overrideWithBuild(
              (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
            ),
            pokemonCryPlayerProvider.overrideWith(() => recorder),
          ],
          child: MaterialApp(
            locale: AppLocale.pt.materialLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationDelegates,
            home: Scaffold(
              body: PokemonDetailSpriteCarousel(
                routePokemonId: 6,
                fallbackCryUrl: 'https://example.com/6.ogg',
                onVariantChanged: changed.add,
                variants: const [
                  PokemonSpriteVariant(
                    imageUrl: 'https://example.com/6.png',
                    pokemonId: 6,
                    labelKey: PokemonSpriteVariantLabelKeys.normal,
                  ),
                  PokemonSpriteVariant(
                    imageUrl: 'https://example.com/6-shiny.png',
                    pokemonId: 6,
                    labelKey: PokemonSpriteVariantLabelKeys.shiny,
                    isShiny: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Cry button moved to identity card trailing slot.
      expect(find.byKey(const Key('pokemon_cry_play_button')), findsNothing);
      expect(find.text('Normal · 1/2'), findsOneWidget);

      final prevButton = find.byKey(const Key('sprite_carousel_prev'));
      final nextButton = find.byKey(const Key('sprite_carousel_next'));
      expect(prevButton, findsOneWidget);
      expect(nextButton, findsOneWidget);

      // Prev is disabled at first page.
      expect(
        tester
            .widget<IconButton>(
              find.descendant(of: prevButton, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );

      // Next advances to second variant and notifies listener.
      await tester.tap(nextButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Shiny · 2/2'), findsOneWidget);
      expect(changed, hasLength(1));
      expect(changed.single.isShiny, isTrue);

      // Next is disabled at last page.
      expect(
        tester
            .widget<IconButton>(
              find.descendant(of: nextButton, matching: find.byType(IconButton)),
            )
            .onPressed,
        isNull,
      );

      // Prev returns to first variant.
      await tester.tap(prevButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Normal · 1/2'), findsOneWidget);
      expect(changed, hasLength(2));
      expect(changed.last.isShiny, isFalse);

      // Tapping sprite still plays cry.
      await tester.tap(find.byType(PokemonSpriteImage));
      await tester.pump();
      expect(recorder.calls, hasLength(1));
    },
  );

  testWidgets(
    'PokemonDetailIdentityCard renders trailing cry button and loading bar',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: PokemonDetailIdentityCard(
              displayName: 'Charizard',
              pokemonId: 6,
              types: [PokemonType.fire, PokemonType.flying],
              isLoadingForm: true,
              trailing: Icon(
                Icons.volume_up_rounded,
                key: Key('test_trailing_cry'),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('test_trailing_cry')), findsOneWidget);
      expect(
        find.byKey(const Key('pokemon_form_loading_indicator')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'detail page dynamically updates identity, stats, and cry on form change',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final recorder = _RecordingCryPlayerNotifier();
      final megaBundleCompleter = Completer<PokemonDetailBundle>();
      const emptyEvolution = EvolutionChain(
        root: EvolutionChainNode(
          speciesName: 'charizard',
          speciesId: 6,
          pokemonId: 6,
        ),
        currentPokemonId: 6,
        currentSpeciesId: 6,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appAnalyticsProvider.overrideWithValue(const NoOpAppAnalytics()),
            supportPromptControllerProvider.overrideWithValue(
              SupportPromptController(
                prefs: prefs,
                analytics: const NoOpAppAnalytics(),
              ),
            ),
            favoritesProvider.overrideWithBuild((ref, notifier) => const {}),
            recentPokemonProvider.overrideWithBuild(
              (ref, notifier) => const [],
            ),
            profileSettingsProvider.overrideWithBuild(
              (ref, notifier) => ProfileSettings(appLanguage: AppLocale.en.tag),
            ),
            pokemonCryPlayerProvider.overrideWith(() => recorder),
            localizedFlavorTextProvider.overrideWith((ref, input) async => null),
            localizedCategoryProvider.overrideWith((ref, input) async => null),
            localizedAbilityProvider.overrideWith(
              (ref, input) async => ResolvedGameText(
                text: input.slug,
                source: GameTextSource.slug,
              ),
            ),
            pokemonDetailSpriteVariantsProvider.overrideWith(
              (ref, id) async => const [
                PokemonSpriteVariant(
                  imageUrl: 'https://example.com/6.png',
                  pokemonId: 6,
                  labelKey: PokemonSpriteVariantLabelKeys.normal,
                ),
                PokemonSpriteVariant(
                  imageUrl: 'https://example.com/10034.png',
                  pokemonId: 10034,
                  labelKey: PokemonSpriteVariantLabelKeys.megaX,
                ),
              ],
            ),
            pokemonDetailBundleProvider.overrideWith((ref, id) {
              if (id == 10034) return megaBundleCompleter.future;
              return Future.syncValue(
                const PokemonDetailBundle(
                  detail: _pokemon,
                  evolution: emptyEvolution,
                ),
              );
            }),
          ],
          child: MaterialApp(
            locale: AppLocale.en.materialLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationDelegates,
            home: const PokemonDetailPage(pokemonId: 6),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Cry button lives inside the identity card.
      final cryButton = find.byKey(const Key('pokemon_cry_play_button'));
      expect(
        find.ancestor(
          of: cryButton,
          matching: find.byType(PokemonDetailIdentityCard),
        ),
        findsOneWidget,
      );
      expect(find.text('Charizard'), findsWidgets);
      expect(find.text('Nº006'), findsOneWidget);

      // Navigate carousel to Mega Charizard X.
      await tester.tap(find.byKey(const Key('sprite_carousel_next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Shows loading bar while keeping base content visible (no skeleton flash).
      expect(
        find.byKey(const Key('pokemon_form_loading_indicator')),
        findsOneWidget,
      );
      expect(find.byType(PokemonDetailSpriteCarousel), findsOneWidget);

      // Resolve Mega Charizard X bundle.
      megaBundleCompleter.complete(
        const PokemonDetailBundle(
          detail: _megaX,
          evolution: emptyEvolution,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const Key('pokemon_form_loading_indicator')),
        findsNothing,
      );
      // Identity card updates name while keeping species number #006.
      expect(find.text(_megaX.displayName), findsOneWidget);
      expect(find.text('Nº006'), findsOneWidget);
      // Carousel stays on page 2/2 (not reset).
      expect(find.text('Mega X · 2/2'), findsOneWidget);

      // Cry button plays Mega X cry.
      await tester.tap(cryButton);
      await tester.pump();
      expect(recorder.calls.last.pokemonId, 10034);
      expect(recorder.calls.last.cryUrl, 'https://example.com/10034.ogg');
    },
  );
}
