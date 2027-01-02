import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/ability_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/ability_pokemon_list_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/ability_detail_provider.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_skeleton.dart';
import 'package:riverpod/misc.dart';

import '../../../../helpers/l10n_test_helper.dart';

class _StubSummariesNotifier extends AbilityPokemonSummariesNotifier {
  new(super.abilitySlug, this._initialState);

  final AbilityPokemonSummariesState _initialState;

  @override
  AbilityPokemonSummariesState build() => _initialState;
}

Future<void> _pumpWithoutSettle(
  WidgetTester tester, {
  required Widget child,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileSettingsProvider.overrideWithBuild(
          (ref, notifier) => ProfileSettings(appLanguage: AppLocale.en.tag),
        ),
        ...overrides,
      ],
      child: MaterialApp(
        locale: AppLocale.en.materialLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: child,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders loading skeleton while ability detail is loading', (
    tester,
  ) async {
    final pendingCompleter = Completer<AbilityDetail>();

    await _pumpWithoutSettle(
      tester,
      overrides: [
        abilityDetailProvider('static').overrideWith(
          (ref) => pendingCompleter.future,
        ),
      ],
      child: const AbilityPokemonListPage(abilitySlug: 'static'),
    );

    expect(find.byType(PokemonListSkeleton), findsOneWidget);
    expect(find.text('Static'), findsOneWidget);
  });

  testWidgets('renders effect card, count, hidden badge, and handles tap', (
    tester,
  ) async {
    const detail = AbilityDetail(
      slug: 'solar-power',
      displayName: 'Solar Power',
      shortEffect: 'Boosts Special Attack in sunshine.',
      effect:
          'Increases Special Attack by 50% in strong sunlight, but damages the Pokémon each turn.',
      pokemon: [
        AbilityPokemonEntry(
          pokemonId: 4,
          slug: 'charmander',
          isHidden: true,
        ),
        AbilityPokemonEntry(
          pokemonId: 191,
          slug: 'sunkern',
          isHidden: false,
        ),
      ],
    );

    const summaries = AbilityPokemonSummariesState(
      byId: {
        4: PokemonSummary(
          id: 4,
          slug: 'charmander',
          name: 'Charmander',
          types: [PokemonType.fire],
        ),
        191: PokemonSummary(
          id: 191,
          slug: 'sunkern',
          name: 'Sunkern',
          types: [PokemonType.grass],
        ),
      },
      attemptedIds: {4, 191},
      requestedCount: 2,
      loadedCount: 2,
      totalCount: 2,
    );

    PokemonDetailPreview? tappedPreview;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        abilityDetailProvider('solar-power').overrideWith(
          (ref) async => detail,
        ),
        abilityPokemonSummariesProvider('solar-power').overrideWith(
          () => _StubSummariesNotifier('solar-power', summaries),
        ),
      ],
      child: AbilityPokemonListPage(
        abilitySlug: 'solar-power',
        onPokemonTap: (_, preview) => tappedPreview = preview,
      ),
    );

    expect(find.text('Solar Power'), findsOneWidget);
    expect(find.text('Boosts Special Attack in sunshine.'), findsOneWidget);
    expect(find.text('2 Pokémon'), findsOneWidget);
    expect(find.text('Charmander'), findsOneWidget);
    expect(find.text('Sunkern'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);

    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Increases Special Attack by 50%'),
      findsOneWidget,
    );

    await tester.tap(find.text('Charmander'));
    await tester.pumpAndSettle();
    expect(tappedPreview, isNotNull);
    expect(tappedPreview!.id, 4);
    expect(tappedPreview!.displayName, 'Charmander');
    expect(tappedPreview!.types, [PokemonType.fire]);
  });

  testWidgets('renders error state and retries on button tap', (tester) async {
    var attempts = 0;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        abilityDetailProvider('broken-ability').overrideWith((ref) async {
          attempts++;
          if (attempts == 1) {
            throw const NetworkException(loadTarget: ApiLoadTarget.ability);
          }
          return const AbilityDetail(
            slug: 'broken-ability',
            displayName: 'Broken Ability',
            shortEffect: 'Recovered successfully.',
          );
        }),
        abilityPokemonSummariesProvider('broken-ability').overrideWith(
          () => _StubSummariesNotifier(
            'broken-ability',
            const AbilityPokemonSummariesState(),
          ),
        ),
      ],
      child: const AbilityPokemonListPage(abilitySlug: 'broken-ability'),
    );

    expect(find.byType(OfflineEmptyState), findsOneWidget);
    expect(attempts, 1);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.byType(OfflineEmptyState), findsNothing);
    expect(find.text('Recovered successfully.'), findsOneWidget);
    expect(find.text('No Pokémon found for this ability.'), findsOneWidget);
  });
}
