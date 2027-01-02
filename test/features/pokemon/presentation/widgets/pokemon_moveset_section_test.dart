import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_moves_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_moveset_section.dart';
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
}
