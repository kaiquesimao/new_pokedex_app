import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/abilities_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/item_detail_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/items_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/move_detail_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/moves_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:riverpod/misc.dart';

import '../../helpers/l10n_test_helper.dart';

Future<void> _pumpDetailApp(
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
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('ReferenceDexQuickChips invokes callbacks for all 3 chips', (
    tester,
  ) async {
    var movesTapped = false;
    var itemsTapped = false;
    var abilitiesTapped = false;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: Scaffold(
        body: ReferenceDexQuickChips(
          onMovesTap: () => movesTapped = true,
          onItemsTap: () => itemsTapped = true,
          onAbilitiesTap: () => abilitiesTapped = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('reference_dex_chip_moves')));
    await tester.tap(find.byKey(const Key('reference_dex_chip_items')));
    await tester.tap(find.byKey(const Key('reference_dex_chip_abilities')));

    expect(movesTapped, isTrue);
    expect(itemsTapped, isTrue);
    expect(abilitiesTapped, isTrue);
  });

  testWidgets('MovesDexPage filters by search query and handles row tap', (
    tester,
  ) async {
    String? tappedSlug;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.moves).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'flamethrower', displayName: 'Flamethrower'),
            ReferenceListItem(slug: 'thunderbolt', displayName: 'Thunderbolt'),
          ],
        ),
      ],
      child: MovesDexPage(
        onItemTap: (slug) => tappedSlug = slug,
      ),
    );

    expect(find.text('Flamethrower'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('moves_dex_search_field')),
      'thunder',
    );
    await tester.pumpAndSettle();

    expect(find.text('Flamethrower'), findsNothing);
    expect(find.text('Thunderbolt'), findsOneWidget);

    await tester.tap(find.byKey(const Key('moves_dex_row_thunderbolt')));
    await tester.pumpAndSettle();
    expect(tappedSlug, 'thunderbolt');
  });

  testWidgets('MovesDexPage shows OfflineEmptyState and retries', (
    tester,
  ) async {
    var attempts = 0;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.moves).overrideWith((
          ref,
        ) async {
          attempts++;
          if (attempts == 1) {
            throw const NetworkException(loadTarget: ApiLoadTarget.move);
          }
          return const [
            ReferenceListItem(slug: 'tackle', displayName: 'Tackle'),
          ];
        }),
      ],
      child: const MovesDexPage(),
    );

    expect(find.byType(OfflineEmptyState), findsOneWidget);
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Tackle'), findsOneWidget);
  });

  testWidgets('MoveDetailPage displays stats, effect, and learner tap', (
    tester,
  ) async {
    ReferencePokemonRef? tappedPokemon;

    await _pumpDetailApp(
      tester,
      overrides: [
        referenceMoveDetailProvider('thunderbolt').overrideWith(
          (ref) async => const ReferenceMoveDetail(
            slug: 'thunderbolt',
            name: 'Thunderbolt',
            type: PokemonType.electric,
            damageClass: MoveDamageClass.special,
            power: 90,
            accuracy: 100,
            pp: 15,
            priority: 1,
            shortEffect: 'Has a 10% chance to paralyze.',
            effect:
                'Inflicts regular damage. Has a 10% chance to paralyze the target.',
            learnedByPokemon: [
              ReferencePokemonRef(id: 25, slug: 'pikachu'),
            ],
          ),
        ),
      ],
      child: MoveDetailPage(
        moveSlug: 'thunderbolt',
        onPokemonTap: (_, pokemon) => tappedPokemon = pokemon,
      ),
    );

    expect(find.text('Thunderbolt'), findsNWidgets(2));
    expect(find.text('Special'), findsOneWidget);
    expect(find.text('90'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Has a 10% chance to paralyze.'), findsOneWidget);

    await tester.tap(find.text('Show more'));
    await tester.pump();
    expect(
      find.textContaining('Inflicts regular damage.'),
      findsOneWidget,
    );

    final learnerFinder = find.byKey(const Key('move_detail_pokemon_25'));
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    await tester.tap(learnerFinder);
    await tester.pump();
    expect(tappedPokemon, const ReferencePokemonRef(id: 25, slug: 'pikachu'));
  });

  testWidgets('ItemsDexPage filters items and handles row tap', (tester) async {
    String? tappedSlug;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.items).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'leftovers', displayName: 'Leftovers'),
            ReferenceListItem(slug: 'potion', displayName: 'Potion'),
          ],
        ),
      ],
      child: ItemsDexPage(
        onItemTap: (slug) => tappedSlug = slug,
      ),
    );

    await tester.enterText(
      find.byKey(const Key('items_dex_search_field')),
      'left',
    );
    await tester.pumpAndSettle();

    expect(find.text('Potion'), findsNothing);
    await tester.tap(find.byKey(const Key('items_dex_row_leftovers')));
    await tester.pumpAndSettle();
    expect(tappedSlug, 'leftovers');
  });

  testWidgets('ItemDetailPage displays metadata, effect, and holder tap', (
    tester,
  ) async {
    ReferencePokemonRef? tappedPokemon;

    await _pumpDetailApp(
      tester,
      overrides: [
        referenceItemDetailProvider('leftovers').overrideWith(
          (ref) async => const ReferenceItemDetail(
            slug: 'leftovers',
            name: 'Leftovers',
            category: 'Held Items',
            cost: 4000,
            shortEffect: 'Restores 1/16 max HP each turn.',
            heldByPokemon: [
              ReferencePokemonRef(id: 143, slug: 'snorlax'),
            ],
          ),
        ),
      ],
      child: ItemDetailPage(
        itemSlug: 'leftovers',
        onPokemonTap: (_, pokemon) => tappedPokemon = pokemon,
      ),
    );

    expect(find.text('Leftovers'), findsNWidgets(2));
    expect(find.text('Held Items'), findsOneWidget);
    expect(find.text('Cost: 4000'), findsOneWidget);
    expect(find.text('Restores 1/16 max HP each turn.'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('item_detail_pokemon_143')),
    );
    await tester.tap(find.byKey(const Key('item_detail_pokemon_143')));
    await tester.pump();
    expect(tappedPokemon, const ReferencePokemonRef(id: 143, slug: 'snorlax'));
  });

  testWidgets('AbilitiesDexPage filters abilities and handles row tap', (
    tester,
  ) async {
    String? tappedSlug;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.abilities).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'overgrow', displayName: 'Overgrow'),
            ReferenceListItem(slug: 'solar-power', displayName: 'Solar Power'),
          ],
        ),
      ],
      child: AbilitiesDexPage(
        onItemTap: (slug) => tappedSlug = slug,
      ),
    );

    await tester.enterText(
      find.byKey(const Key('abilities_dex_search_field')),
      'solar',
    );
    await tester.pumpAndSettle();

    expect(find.text('Overgrow'), findsNothing);
    await tester.tap(find.byKey(const Key('abilities_dex_row_solar-power')));
    await tester.pumpAndSettle();
    expect(tappedSlug, 'solar-power');
  });

  testWidgets('MovesDexPage pre-filters results using initialQuery', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.moves).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'flamethrower', displayName: 'Flamethrower'),
            ReferenceListItem(slug: 'thunderbolt', displayName: 'Thunderbolt'),
          ],
        ),
      ],
      child: const MovesDexPage(initialQuery: 'flame'),
    );

    expect(find.text('Flamethrower'), findsWidgets);
    expect(find.text('Thunderbolt'), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('ItemsDexPage pre-filters results using initialQuery', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.items).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'leftovers', displayName: 'Leftovers'),
            ReferenceListItem(slug: 'potion', displayName: 'Potion'),
          ],
        ),
      ],
      child: const ItemsDexPage(initialQuery: 'pot'),
    );

    expect(find.text('Potion'), findsWidgets);
    expect(find.text('Leftovers'), findsNothing);
  });

  testWidgets('AbilitiesDexPage pre-filters results using initialQuery', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.abilities).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'overgrow', displayName: 'Overgrow'),
            ReferenceListItem(slug: 'solar-power', displayName: 'Solar Power'),
          ],
        ),
      ],
      child: const AbilitiesDexPage(initialQuery: 'solar'),
    );

    expect(find.text('Solar Power'), findsWidgets);
    expect(find.text('Overgrow'), findsNothing);
  });

  testWidgets('MovesDexPage filters by special move category chips', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        referenceDexListProvider(ReferenceDexCategory.moves).overrideWith(
          (ref) async => const [
            ReferenceListItem(slug: 'thunderbolt', displayName: 'Thunderbolt'),
            ReferenceListItem(
              slug: 'catastropika',
              displayName: 'Catastropika',
            ),
            ReferenceListItem(
              slug: 'g-max-wildfire',
              displayName: 'G-Max Wildfire',
            ),
            ReferenceListItem(slug: 'max-flare', displayName: 'Max Flare'),
          ],
        ),
      ],
      child: const MovesDexPage(),
    );

    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Catastropika'), findsOneWidget);
    expect(find.text('G-Max Wildfire'), findsOneWidget);
    expect(find.text('Max Flare'), findsOneWidget);

    await tester.tap(find.byKey(const Key('moves_dex_filter_z_move')));
    await tester.pumpAndSettle();
    expect(find.text('Catastropika'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsNothing);
    expect(find.text('G-Max Wildfire'), findsNothing);
    expect(find.text('Max Flare'), findsNothing);

    await tester.tap(find.byKey(const Key('moves_dex_filter_g_max')));
    await tester.pumpAndSettle();
    expect(find.text('G-Max Wildfire'), findsOneWidget);
    expect(find.text('Catastropika'), findsNothing);
    expect(find.text('Max Flare'), findsNothing);

    await tester.tap(find.byKey(const Key('moves_dex_filter_max_move')));
    await tester.pumpAndSettle();
    expect(find.text('Max Flare'), findsOneWidget);
    expect(find.text('G-Max Wildfire'), findsNothing);

    await tester.tap(find.byKey(const Key('moves_dex_filter_all')));
    await tester.pumpAndSettle();
    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Catastropika'), findsOneWidget);
    expect(find.text('G-Max Wildfire'), findsOneWidget);
    expect(find.text('Max Flare'), findsOneWidget);
  });
}
