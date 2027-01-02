import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_moves_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_moveset_section.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';

import '../../../../helpers/l10n_test_helper.dart';

void main() {
  const sampleMoves = [
    PokemonMoveEntry(
      slug: 'thunder-shock',
      learnMethod: MoveLearnMethod.levelUp,
      levelLearnedAt: 1,
      versionGroup: 'scarlet-violet',
    ),
    PokemonMoveEntry(
      slug: 'thunderbolt',
      learnMethod: MoveLearnMethod.machine,
      versionGroup: 'scarlet-violet',
    ),
    PokemonMoveEntry(
      slug: 'volt-tackle',
      learnMethod: MoveLearnMethod.egg,
      versionGroup: 'scarlet-violet',
    ),
  ];

  Map<String, dynamic> fakeMovePayload(String slug) {
    return switch (slug) {
      'thunder-shock' => {
        'name': 'thunder-shock',
        'type': {'name': 'electric'},
        'damage_class': {'name': 'special'},
        'power': 40,
        'accuracy': 100,
        'pp': 30,
        'names': [
          {
            'name': 'Thunder Shock',
            'language': {'name': 'en'},
          },
        ],
      },
      'thunderbolt' => {
        'name': 'thunderbolt',
        'type': {'name': 'electric'},
        'damage_class': {'name': 'special'},
        'power': 90,
        'accuracy': 100,
        'pp': 15,
        'names': [
          {
            'name': 'Thunderbolt',
            'language': {'name': 'en'},
          },
        ],
      },
      'volt-tackle' => {
        'name': 'volt-tackle',
        'type': {'name': 'normal'},
        'damage_class': {'name': 'status'},
        'power': null,
        'accuracy': null,
        'pp': 20,
        'names': [
          {
            'name': 'Volt Tackle',
            'language': {'name': 'en'},
          },
        ],
      },
      _ => {'name': slug},
    };
  }

  testWidgets('renders nothing when moves list is empty', (tester) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(body: PokemonMovesetSection(moves: [])),
    );

    expect(find.byKey(const Key('moveset_section_header')), findsNothing);
  });

  testWidgets('starts collapsed showing count and expands on tap without early fetches', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var fetchCount = 0;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        moveJsonFetcherProvider.overrideWithValue((slug) async {
          fetchCount++;
          return fakeMovePayload(slug);
        }),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(moves: sampleMoves),
        ),
      ),
    );

    expect(find.text('Moveset'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byKey(const Key('moveset_filter_all')), findsNothing);
    expect(fetchCount, 0);

    await tester.tap(find.byKey(const Key('moveset_section_header')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('moveset_filter_all')), findsOneWidget);
    expect(fetchCount, 3);
    expect(find.text('Thunder Shock'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Volt Tackle'), findsOneWidget);
    expect(find.text('Lv. 1'), findsOneWidget);
    expect(find.text('TM'), findsOneWidget);
    expect(find.text('Egg'), findsOneWidget);
    expect(find.text('Pow 40'), findsOneWidget);
    expect(find.text('Pow 90'), findsOneWidget);
    expect(find.text('Acc 100'), findsNWidgets(2));
    expect(find.text('PP 30'), findsOneWidget);
    expect(find.text('Pow —'), findsOneWidget);
    expect(find.text('Acc —'), findsOneWidget);
    expect(find.text('Special'), findsNWidgets(2));
    expect(find.text('Status'), findsOneWidget);
    expect(find.byType(PokemonTypeChip), findsNWidgets(3));
  });

  testWidgets('filters moves by learn method and hides absent methods', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        moveJsonFetcherProvider.overrideWithValue(
          (slug) async => fakeMovePayload(slug),
        ),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: sampleMoves,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    // Tutor has 0 moves, so its chip should be hidden.
    expect(find.byKey(const Key('moveset_filter_tutor')), findsNothing);

    await tester.tap(find.byKey(const Key('moveset_filter_machine')));
    await tester.pumpAndSettle();

    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Thunder Shock'), findsNothing);
    expect(find.text('Volt Tackle'), findsNothing);

    await tester.tap(find.byKey(const Key('moveset_filter_all')));
    await tester.pumpAndSettle();

    expect(find.text('Thunder Shock'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Volt Tackle'), findsOneWidget);
  });

  testWidgets('invokes onMoveTap with move slug', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    String? tappedSlug;

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        moveJsonFetcherProvider.overrideWithValue(
          (slug) async => fakeMovePayload(slug),
        ),
      ],
      child: Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: sampleMoves,
            initiallyExpanded: true,
            onMoveTap: (slug) => tappedSlug = slug,
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('moveset_row_thunderbolt_machine')),
    );
    await tester.pump();

    expect(tappedSlug, 'thunderbolt');
  });

  testWidgets('caps visible moves and expands with Show all button', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final manyMoves = List.generate(
      30,
      (i) => PokemonMoveEntry(
        slug: 'move-${i.toString().padLeft(2, '0')}',
        learnMethod: MoveLearnMethod.machine,
      ),
    );
    final fetched = <String>{};

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        moveJsonFetcherProvider.overrideWithValue((slug) async {
          fetched.add(slug);
          return {'name': slug};
        }),
      ],
      child: Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: manyMoves,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    expect(fetched.length, 25);
    expect(find.text('Show all 30 moves'), findsOneWidget);
    expect(find.text('Move 29'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('moveset_toggle_show_all')));
    await tester.tap(find.byKey(const Key('moveset_toggle_show_all')));
    await tester.pumpAndSettle();

    expect(fetched.length, 30);
    expect(find.text('Move 29'), findsOneWidget);
    expect(find.text('Show fewer'), findsOneWidget);
  });

  testWidgets('handles offline or failing move fetches gracefully', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        moveJsonFetcherProvider.overrideWithValue((slug) async {
          throw Exception('offline');
        }),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: [
              PokemonMoveEntry(
                slug: 'quick-attack',
                learnMethod: MoveLearnMethod.levelUp,
                levelLearnedAt: 5,
              ),
            ],
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    expect(find.text('Quick Attack'), findsOneWidget);
    expect(find.text('Lv. 5'), findsOneWidget);
    expect(find.text('Pow —'), findsOneWidget);
    expect(find.text('Acc —'), findsOneWidget);
    expect(find.text('PP —'), findsOneWidget);
  });

  testWidgets('searches by slug, English name, and cached localized name', (
    tester,
  ) async {
    final cache = MoveDetailMemoryCache()
      ..set(
        (slug: 'thunder-shock', targetLang: 'en'),
        const MoveDetailSummary(
          slug: 'thunder-shock',
          name: 'Choque do Trovão',
        ),
      );

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        moveDetailMemoryCacheProvider.overrideWithValue(cache),
        moveJsonFetcherProvider.overrideWithValue(
          (slug) async => fakeMovePayload(slug),
        ),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: sampleMoves,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    final searchField = find.byKey(const Key('moveset_search_field'));
    expect(searchField, findsOneWidget);

    // Search by slug.
    await tester.enterText(searchField, 'thunder-shock');
    await tester.pumpAndSettle();
    expect(find.text('Choque do Trovão'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsNothing);

    // Search by cached localized name.
    await tester.enterText(searchField, 'trovao'.replaceAll('a', 'ã'));
    await tester.pumpAndSettle();
    expect(find.text('Choque do Trovão'), findsOneWidget);
    expect(find.text('Volt Tackle'), findsNothing);

    // Search by English display name.
    await tester.enterText(searchField, 'Volt Tackle');
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == 'Volt Tackle',
      ),
      findsOneWidget,
    );
    expect(find.text('Choque do Trovão'), findsNothing);

    // Empty search result.
    await tester.enterText(searchField, 'zzzz-missing');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('moveset_empty_search')), findsOneWidget);
    expect(find.text('No moves match your search.'), findsOneWidget);

    // Clear button restores list.
    await tester.tap(find.byKey(const Key('moveset_search_clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('moveset_empty_search')), findsNothing);
    expect(find.text('Choque do Trovão'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.text('Volt Tackle'), findsOneWidget);
  });

  testWidgets('search bypasses 25-item cap to show distant matches', (
    tester,
  ) async {
    final manyMoves = List.generate(
      30,
      (i) => PokemonMoveEntry(
        slug: 'move-${i.toString().padLeft(2, '0')}',
        learnMethod: MoveLearnMethod.machine,
      ),
    );

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        moveJsonFetcherProvider.overrideWithValue((slug) async => {'name': slug}),
      ],
      child: Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: manyMoves,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    expect(find.text('Move 29'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('moveset_search_field')),
      'move-29',
    );
    await tester.pumpAndSettle();

    expect(find.text('Move 29'), findsOneWidget);
    expect(find.byKey(const Key('moveset_toggle_show_all')), findsNothing);
  });

  testWidgets('sorts deterministically by Level · A–Z and toggles pure A–Z', (
    tester,
  ) async {
    const unsortedMoves = [
      PokemonMoveEntry(
        slug: 'zeta-strike',
        learnMethod: MoveLearnMethod.levelUp,
        levelLearnedAt: 10,
      ),
      PokemonMoveEntry(
        slug: 'alpha-strike',
        learnMethod: MoveLearnMethod.levelUp,
        levelLearnedAt: 10,
      ),
      PokemonMoveEntry(
        slug: 'origin-pulse',
        learnMethod: MoveLearnMethod.levelUp,
      ),
      PokemonMoveEntry(
        slug: 'mega-punch',
        learnMethod: MoveLearnMethod.machine,
      ),
      PokemonMoveEntry(
        slug: 'acrobatics',
        learnMethod: MoveLearnMethod.machine,
      ),
    ];

    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      overrides: [
        moveJsonFetcherProvider.overrideWithValue((slug) async => {'name': slug}),
      ],
      child: const Scaffold(
        body: SingleChildScrollView(
          child: PokemonMovesetSection(
            moves: unsortedMoves,
            initiallyExpanded: true,
          ),
        ),
      ),
    );

    double yOf(String label) => tester.getTopLeft(find.text(label)).dy;

    // Default: Level · A–Z (level 0 first, same-level ties A–Z, TM A–Z).
    expect(find.text('Level · A–Z'), findsOneWidget);
    expect(yOf('Origin Pulse'), lessThan(yOf('Alpha Strike')));
    expect(yOf('Alpha Strike'), lessThan(yOf('Zeta Strike')));
    expect(yOf('Zeta Strike'), lessThan(yOf('Acrobatics')));
    expect(yOf('Acrobatics'), lessThan(yOf('Mega Punch')));

    // Toggle to pure A–Z.
    await tester.tap(find.byKey(const Key('moveset_sort_toggle')));
    await tester.pumpAndSettle();

    expect(find.text('A–Z'), findsOneWidget);
    expect(yOf('Acrobatics'), lessThan(yOf('Alpha Strike')));
    expect(yOf('Alpha Strike'), lessThan(yOf('Mega Punch')));
    expect(yOf('Mega Punch'), lessThan(yOf('Origin Pulse')));
    expect(yOf('Origin Pulse'), lessThan(yOf('Zeta Strike')));
  });

  testWidgets(
    'shows shimmer instead of flashing English move name while loading in PT-BR',
    (tester) async {
      final completer = Completer<MoveDetailSummary?>();
      final cache = MoveDetailMemoryCache();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileSettingsProvider.overrideWithBuild(
              (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
            ),
            moveDetailMemoryCacheProvider.overrideWithValue(cache),
            moveDetailSummaryProvider((
              slug: 'thunder-shock',
              targetLang: 'pt-br',
            )).overrideWith((ref) => completer.future),
          ],
          child: MaterialApp(
            locale: AppLocale.pt.materialLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationDelegates,
            home: const Scaffold(
              body: MediaQuery(
                data: MediaQueryData(disableAnimations: true),
                child: SingleChildScrollView(
                  child: PokemonMovesetSection(
                    moves: [
                      PokemonMoveEntry(
                        slug: 'thunder-shock',
                        learnMethod: MoveLearnMethod.levelUp,
                        levelLearnedAt: 1,
                      ),
                    ],
                    initiallyExpanded: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Thunder Shock'), findsNothing);
      expect(find.text('thunder-shock'), findsNothing);
      expect(find.byType(LocalizedTextShimmerBar), findsWidgets);

      completer.complete(
        const MoveDetailSummary(
          slug: 'thunder-shock',
          name: 'Choque do Trovão',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Choque do Trovão'), findsOneWidget);
      expect(find.text('Thunder Shock'), findsNothing);
      expect(find.byType(LocalizedTextShimmerBar), findsNothing);
    },
  );
}
