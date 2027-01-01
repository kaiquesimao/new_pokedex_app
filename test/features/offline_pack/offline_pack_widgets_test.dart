import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/offline_pack/data/offline_pack_service.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/features/offline_pack/presentation/widgets/offline_pack_banner.dart';
import 'package:pokedex_app/features/offline_pack/presentation/widgets/offline_pack_settings_card.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ControlledOfflinePackNotifier extends OfflinePackNotifier {
  new(this._initial);

  final OfflinePackState _initial;

  @override
  OfflinePackState build() => _initial;

  OfflinePackState get currentState => state;

  set currentState(OfflinePackState next) {
    state = next;
  }

  @override
  Future<void> refresh() async {}

  @override
  Future<void> startDownload() async {
    state = state.copyWith(status: OfflinePackStatus.downloading);
  }

  @override
  Future<void> pause() async {
    state = state.copyWith(status: OfflinePackStatus.paused);
  }

  @override
  Future<void> clearPack() async {
    state = state.copyWith(
      status: OfflinePackStatus.idle,
      summariesCached: 0,
      detailsCached: 0,
      clearErrorMessage: true,
    );
  }

  @override
  Future<void> dismissBanner() async {
    state = state.copyWith(bannerDismissed: true);
  }
}

PokedexCatalogIndex _sampleCatalog(int count) {
  return PokedexCatalogIndex(
    entries: [
      for (var i = 1; i <= count; i++)
        PokedexCatalogEntry(
          id: i,
          speciesId: i,
          slug: 'pokemon-$i',
          types: const [PokemonType.normal],
          generationId: 1,
          hp: 40,
          attack: 40,
          defense: 40,
          spAtk: 40,
          spDef: 40,
          speed: 40,
          height: 5,
          weight: 50,
          eggGroups: const ['field'],
          abilities: const ['run-away'],
          isLegendary: false,
          isMythical: false,
          isUltraBeast: false,
          isDefault: true,
          isMega: false,
        ),
    ],
    eggGroups: const ['field'],
    abilities: const ['run-away'],
  );
}

Widget _wrap(Widget child, {required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 360,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'OfflinePackSettingsCard transitions idle -> download -> pause -> resume -> complete without overflow at 360px',
    (tester) async {
      final notifier = _ControlledOfflinePackNotifier(
        const OfflinePackState(totalEntries: 100),
      );

      await tester.pumpWidget(
        _wrap(
          const OfflinePackSettingsCard(),
          overrides: [
            offlinePackProvider.overrideWith(() => notifier),
          ],
        ),
      );

      // Idle state
      expect(find.text('Offline Pokédex'), findsOneWidget);
      expect(find.text('0 / 100 · 0%'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Clear pack'), findsNothing);

      // Tap Download -> Downloading
      await tester.tap(find.text('Download'));
      await tester.pump();

      expect(find.text('Downloading…'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Update partial progress while downloading
      notifier.currentState = const OfflinePackState(
        status: OfflinePackStatus.downloading,
        summariesCached: 45,
        totalEntries: 100,
      );
      await tester.pump();
      expect(find.text('45 / 100 · 45%'), findsOneWidget);

      // Switch is disabled while downloading
      final switchTile = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switchTile.onChanged, isNull);

      // Tap Pause -> Paused
      await tester.tap(find.text('Pause'));
      await tester.pump();

      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Clear pack'), findsOneWidget);

      // Tap Resume -> Downloading
      await tester.tap(find.text('Resume'));
      await tester.pump();
      expect(find.text('Downloading…'), findsOneWidget);

      // Complete
      notifier.currentState = const OfflinePackState(
        status: OfflinePackStatus.completed,
        summariesCached: 100,
        totalEntries: 100,
      );
      await tester.pump();

      expect(find.text('Ready offline'), findsOneWidget);
      expect(find.text('100 / 100 · 100%'), findsOneWidget);
      expect(find.text('Clear pack'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );

  testWidgets('OfflinePackBanner is visible when partial and hidden when ready', (
    tester,
  ) async {
    final notifier = _ControlledOfflinePackNotifier(
      const OfflinePackState(
        summariesCached: 10,
        totalEntries: 100,
      ),
    );

    await tester.pumpWidget(
      _wrap(
        const OfflinePackBanner(),
        overrides: [
          offlinePackProvider.overrideWith(() => notifier),
        ],
      ),
    );

    expect(find.text('Download Pokédex for offline use'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);

    // Essential pack becomes ready -> hidden
    notifier.currentState = const OfflinePackState(
      status: OfflinePackStatus.completed,
      summariesCached: 100,
      totalEntries: 100,
    );
    await tester.pump();

    expect(find.text('Download Pokédex for offline use'), findsNothing);
  });

  testWidgets('OfflinePackBanner dismiss persists to SharedPreferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final catalog = _sampleCatalog(10);
    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      delay: (_) async {},
      detailFetcher: (_) async {},
    );

    await tester.pumpWidget(
      _wrap(
        const OfflinePackBanner(),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Download Pokédex for offline use'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Download Pokédex for offline use'), findsNothing);
    expect(prefs.getBool(OfflinePackService.bannerDismissedKey), isTrue);
  });
}
