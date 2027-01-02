import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/offline_pack/data/offline_pack_service.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

PokedexCatalogEntry _entry(int id, String slug, List<PokemonType> types) {
  return PokedexCatalogEntry(
    id: id,
    speciesId: id,
    slug: slug,
    types: types,
    generationId: 1,
    hp: 45,
    attack: 49,
    defense: 49,
    spAtk: 65,
    spDef: 65,
    speed: 45,
    height: 7,
    weight: 69,
    eggGroups: const ['monster'],
    abilities: const ['overgrow'],
    isLegendary: false,
    isMythical: false,
    isUltraBeast: false,
    isDefault: true,
    isMega: false,
  );
}

PokedexCatalogIndex _sampleCatalog([int count = 5]) {
  final typesCycle = <List<PokemonType>>[
    [PokemonType.grass, PokemonType.poison],
    [PokemonType.fire],
    [PokemonType.water],
    [PokemonType.electric],
    [PokemonType.normal],
  ];
  return PokedexCatalogIndex(
    entries: [
      for (var i = 1; i <= count; i++)
        _entry(i, 'pokemon-$i', typesCycle[(i - 1) % typesCycle.length]),
    ],
    eggGroups: const ['monster'],
    abilities: const ['overgrow'],
  );
}

Future<SharedPreferences> _initPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _waitUntil(
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for condition');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    prefs = await _initPrefs();
  });

  tearDown(() async {
    await db.close();
  });

  test('essential pack hydrates summaries and name index with 0 remote calls', () async {
    var remoteCalls = 0;
    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      summaryBatchSize: 2,
      delay: (_) async {},
      detailFetcher: (_) async {
        remoteCalls++;
      },
    );

    final catalog = _sampleCatalog();
    final updates = <OfflinePackState>[];

    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: false,
      onProgress: updates.add,
      isCancelled: () => false,
    );

    expect(remoteCalls, 0);
    expect(await db.countCachedEntries(), 5);
    expect(await db.countNameIndex(), 5);
    expect(await db.countCachedDetails(), 0);

    final first = await db.getEntry(1);
    expect(first?.name, 'pokemon-1');
    expect(first?.spriteUrl, PokemonSpriteUrls.homeSpriteForId(1));

    final last = updates.last;
    expect(last.status, OfflinePackStatus.completed);
    expect(last.summariesCached, 5);
    expect(last.totalEntries, 5);
    expect(last.isEssentialReady, isTrue);
    expect(last.isComplete, isTrue);
    expect(last.coveragePercent, 100);
  });

  test('opt-in full details skips already-cached IDs (resumable)', () async {
    final fetchedIds = <int>[];
    await db.upsertDetail(id: 1, detailJson: '{"id":1,"name":"pokemon-1"}');
    await db.upsertDetail(id: 3, detailJson: '{"id":3,"name":"pokemon-3"}');

    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      concurrency: 2,
      delay: (_) async {},
      detailFetcher: (id) async {
        fetchedIds.add(id);
        await db.upsertDetail(id: id, detailJson: '{"id":$id}');
      },
    );

    final catalog = _sampleCatalog();
    final updates = <OfflinePackState>[];

    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: true,
      onProgress: updates.add,
      isCancelled: () => false,
    );

    expect(fetchedIds, unorderedEquals([2, 4, 5]));
    expect(await db.countCachedEntries(), 5);
    expect(await db.countCachedDetails(), 5);
    expect(updates.last.status, OfflinePackStatus.completed);
    expect(updates.last.detailsCached, 5);
    expect(updates.last.coveragePercent, 100);
  });

  test('cancellation pauses cleanly and preserves downloaded items', () async {
    var cancelled = false;
    var pauseEnabled = true;
    final fetchedIds = <int>[];

    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      concurrency: 2,
      delay: (_) async {},
      detailFetcher: (id) async {
        fetchedIds.add(id);
        await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        if (pauseEnabled && fetchedIds.length >= 2) {
          cancelled = true;
        }
      },
    );

    final catalog = _sampleCatalog(6);
    final updates = <OfflinePackState>[];

    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: true,
      onProgress: updates.add,
      isCancelled: () => cancelled,
    );

    expect(updates.last.status, OfflinePackStatus.paused);
    expect(service.isPaused, isTrue);
    expect(await db.countCachedEntries(), 6);
    expect(await db.countCachedDetails(), 2);
    expect(fetchedIds.length, 2);

    // Resuming finishes only the remaining 4 items.
    pauseEnabled = false;
    cancelled = false;
    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: true,
      onProgress: updates.add,
      isCancelled: () => cancelled,
    );

    expect(updates.last.status, OfflinePackStatus.completed);
    expect(service.isPaused, isFalse);
    expect(await db.countCachedDetails(), 6);
    expect(fetchedIds.length, 6);
  });

  test('exponential backoff retries transient errors and succeeds', () async {
    final attemptsById = <int, int>{};
    final delays = <Duration>[];

    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      concurrency: 1,
      initialBackoff: const Duration(milliseconds: 100),
      delay: (duration) async {
        delays.add(duration);
      },
      detailFetcher: (id) async {
        final attempt = (attemptsById[id] ?? 0) + 1;
        attemptsById[id] = attempt;
        if (id == 1 && attempt == 1) {
          throw const ServiceUnavailableException(statusCode: 429);
        }
        if (id == 1 && attempt == 2) {
          throw DioException(
            requestOptions: RequestOptions(path: '/pokemon/$id'),
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/pokemon/$id'),
              statusCode: 503,
            ),
            type: DioExceptionType.badResponse,
          );
        }
        await db.upsertDetail(id: id, detailJson: '{"id":$id}');
      },
    );

    final catalog = _sampleCatalog(1);
    final updates = <OfflinePackState>[];

    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: true,
      onProgress: updates.add,
      isCancelled: () => false,
    );

    expect(attemptsById[1], 3);
    expect(
      delays,
      const [
        Duration(milliseconds: 100),
        Duration(milliseconds: 200),
      ],
    );
    expect(updates.last.status, OfflinePackStatus.completed);
    expect(await db.countCachedDetails(), 1);
  });

  test('clearPack resets cached entry and detail counts to 0', () async {
    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      delay: (_) async {},
      detailFetcher: (id) async {
        await db.upsertDetail(id: id, detailJson: '{"id":$id}');
      },
    );

    final catalog = _sampleCatalog(3);
    await service.startOrResume(
      catalog: catalog,
      includeFullDetails: true,
      onProgress: (_) {},
      isCancelled: () => false,
    );

    expect(await db.countCachedEntries(), 3);
    expect(await db.countCachedDetails(), 3);

    await service.clearPack();

    expect(await db.countCachedEntries(), 0);
    expect(await db.countCachedDetails(), 0);

    final loaded = await service.loadStatus(catalog: catalog);
    expect(loaded.summariesCached, 0);
    expect(loaded.detailsCached, 0);
    expect(loaded.status, OfflinePackStatus.idle);
  });

  test('loadStatus reflects paused preference when incomplete', () async {
    await prefs.setBool(OfflinePackService.pausedKey, true);
    await prefs.setBool(OfflinePackService.includeDetailsKey, true);
    await prefs.setBool(OfflinePackService.bannerDismissedKey, true);
    await db.upsertSummaries([
      (id: 1, name: 'pokemon-1', types: ['grass'], spriteUrl: null),
    ]);

    final service = OfflinePackService(
      database: db,
      prefs: prefs,
      delay: (_) async {},
      detailFetcher: (_) async {},
    );

    final status = await service.loadStatus(catalog: _sampleCatalog(4));
    expect(status.status, OfflinePackStatus.paused);
    expect(status.summariesCached, 1);
    expect(status.detailsCached, 0);
    expect(status.includeFullDetails, isTrue);
    expect(status.bannerDismissed, isTrue);
  });

  group('downloadRequested lifecycle', () {
    test('persists true during essential download and clears on completion', () async {
      bool? requestedMidDownload;
      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        summaryBatchSize: 2,
        delay: (_) async {},
        detailFetcher: (_) async {},
      );

      await service.startOrResume(
        catalog: _sampleCatalog(4),
        includeFullDetails: false,
        onProgress: (state) {
          if (state.status == OfflinePackStatus.downloading) {
            requestedMidDownload = service.isDownloadRequested;
          }
        },
        isCancelled: () => false,
      );

      expect(requestedMidDownload, isTrue);
      expect(service.isDownloadRequested, isFalse);
    });

    test('persists true during full-details download and clears on completion', () async {
      bool? requestedMidDownload;
      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 1,
        delay: (_) async {},
        detailFetcher: (id) async {
          requestedMidDownload ??= prefs.getBool(
            OfflinePackService.downloadRequestedKey,
          );
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      await service.startOrResume(
        catalog: _sampleCatalog(3),
        includeFullDetails: true,
        onProgress: (_) {},
        isCancelled: () => false,
      );

      expect(requestedMidDownload, isTrue);
      expect(service.isDownloadRequested, isFalse);
    });

    test('remains true when cancelled inside startOrResume', () async {
      var cancelled = false;
      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 1,
        delay: (_) async {},
        detailFetcher: (id) async {
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
          cancelled = true;
        },
      );

      await service.startOrResume(
        catalog: _sampleCatalog(3),
        includeFullDetails: true,
        onProgress: (_) {},
        isCancelled: () => cancelled,
      );

      expect(service.isDownloadRequested, isTrue);
    });

    test('clearPack resets downloadRequested to false', () async {
      await prefs.setBool(OfflinePackService.downloadRequestedKey, true);
      await prefs.setBool(OfflinePackService.pausedKey, true);

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        delay: (_) async {},
        detailFetcher: (_) async {},
      );

      await service.clearPack();

      expect(service.isDownloadRequested, isFalse);
      expect(service.isPaused, isFalse);
    });
  });

  group('OfflinePackNotifier auto-resume and full-details toggle', () {
    test('cold restart auto-resumes essential pack when downloadRequested and not paused', () async {
      final catalog = _sampleCatalog(4);
      await db.upsertSummaries([
        (id: 1, name: 'pokemon-1', types: ['grass'], spriteUrl: null),
      ]);
      await prefs.setBool(OfflinePackService.downloadRequestedKey, true);
      await prefs.setBool(OfflinePackService.pausedKey, false);
      await prefs.setBool(OfflinePackService.includeDetailsKey, false);

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        summaryBatchSize: 2,
        delay: (_) async {},
        detailFetcher: (_) async {},
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      // Keep provider alive like MainShellPage does.
      final sub = container.listen(offlinePackProvider, (_, _) {});
      addTearDown(sub.close);

      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
            OfflinePackStatus.completed,
      );

      expect(await db.countCachedEntries(), 4);
      expect(service.isDownloadRequested, isFalse);
      expect(container.read(offlinePackProvider).isComplete, isTrue);
    });

    test('cold restart auto-resumes full-details pack for missing entries only', () async {
      final catalog = _sampleCatalog(4);
      final fetchedIds = <int>[];
      await db.upsertDetail(id: 1, detailJson: '{"id":1}');
      await db.upsertDetail(id: 2, detailJson: '{"id":2}');
      await prefs.setBool(OfflinePackService.downloadRequestedKey, true);
      await prefs.setBool(OfflinePackService.pausedKey, false);
      await prefs.setBool(OfflinePackService.includeDetailsKey, true);

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 2,
        delay: (_) async {},
        detailFetcher: (id) async {
          fetchedIds.add(id);
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(offlinePackProvider, (_, _) {});
      addTearDown(sub.close);

      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
            OfflinePackStatus.completed,
      );

      expect(fetchedIds, unorderedEquals([3, 4]));
      expect(await db.countCachedDetails(), 4);
      expect(service.isDownloadRequested, isFalse);
    });

    test('explicit pause clears downloadRequested and prevents auto-resume on restart', () async {
      final catalog = _sampleCatalog(4);
      final fetchedIds = <int>[];

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 1,
        delay: (_) async {},
        detailFetcher: (id) async {
          fetchedIds.add(id);
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      final firstContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );

      final firstSub = firstContainer.listen(offlinePackProvider, (_, _) {});
      await firstContainer.read(offlinePackProvider.notifier).refresh();
      await firstContainer.read(offlinePackProvider.notifier).pause();

      expect(service.isPaused, isTrue);
      expect(service.isDownloadRequested, isFalse);

      firstSub.close();
      firstContainer.dispose();

      // Simulate cold restart with a brand-new container.
      final secondContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(secondContainer.dispose);

      final secondSub = secondContainer.listen(offlinePackProvider, (_, _) {});
      addTearDown(secondSub.close);

      await secondContainer.read(offlinePackProvider.notifier).refresh();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(
        secondContainer.read(offlinePackProvider).status,
        OfflinePackStatus.paused,
      );
      expect(fetchedIds, isEmpty);
    });

    test('setIncludeFullDetails(true) auto-starts downloading incomplete details', () async {
      final catalog = _sampleCatalog(3);
      final fetchedIds = <int>[];

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 2,
        delay: (_) async {},
        detailFetcher: (id) async {
          fetchedIds.add(id);
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(offlinePackProvider, (_, _) {});
      addTearDown(sub.close);

      // Complete essential pack first.
      final notifier = container.read(offlinePackProvider.notifier);
      await notifier.refresh();
      await notifier.startDownload();
      expect(container.read(offlinePackProvider).isComplete, isTrue);
      expect(await db.countCachedDetails(), 0);
      expect(service.isDownloadRequested, isFalse);

      // Toggle full details ON -> should immediately download missing details.
      await notifier.setIncludeFullDetails(value: true);

      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
                OfflinePackStatus.completed &&
            container.read(offlinePackProvider).includeFullDetails,
      );

      expect(fetchedIds, unorderedEquals([1, 2, 3]));
      expect(await db.countCachedDetails(), 3);
      expect(service.includeFullDetails, isTrue);
      expect(service.isDownloadRequested, isFalse);
    });

    test('setIncludeFullDetails(true) before catalog loads persists intent and downloads', () async {
      final catalogCompleter = Completer<PokedexCatalogIndex>();
      final fetchedIds = <int>[];

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 2,
        delay: (_) async {},
        detailFetcher: (id) async {
          fetchedIds.add(id);
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith(
            (_) => catalogCompleter.future,
          ),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith((_) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(offlinePackProvider, (_, _) {});
      addTearDown(sub.close);

      await container
          .read(offlinePackProvider.notifier)
          .setIncludeFullDetails(value: true);

      expect(service.includeFullDetails, isTrue);
      expect(service.isDownloadRequested, isTrue);
      expect(service.isPaused, isFalse);

      catalogCompleter.complete(_sampleCatalog(2));

      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
            OfflinePackStatus.completed,
      );

      expect(fetchedIds, unorderedEquals([1, 2]));
      expect(await db.countCachedDetails(), 2);
      expect(service.isDownloadRequested, isFalse);
    });

    test('connectivity reconnect triggers resume when requested and not paused', () async {
      final catalog = _sampleCatalog(3);
      final connectivityController = StreamController<bool>.broadcast();
      addTearDown(connectivityController.close);

      var failNetwork = true;
      final fetchedIds = <int>[];

      final service = OfflinePackService(
        database: db,
        prefs: prefs,
        concurrency: 1,
        maxRetries: 0,
        delay: (_) async {},
        detailFetcher: (id) async {
          if (failNetwork) {
            throw const NetworkException();
          }
          fetchedIds.add(id);
          await db.upsertDetail(id: id, detailJson: '{"id":$id}');
        },
      );

      await prefs.setBool(OfflinePackService.includeDetailsKey, true);
      await prefs.setBool(OfflinePackService.downloadRequestedKey, true);
      await prefs.setBool(OfflinePackService.pausedKey, false);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokedexCatalogIndexProvider.overrideWith((_) async => catalog),
          offlinePackServiceProvider.overrideWithValue(service),
          connectivityStatusProvider.overrideWith(
            (_) => connectivityController.stream,
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(offlinePackProvider, (_, _) {});
      addTearDown(sub.close);

      // Start offline -> hits error, keeps downloadRequested true & paused false.
      connectivityController.add(false);
      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
            OfflinePackStatus.error,
      );
      expect(service.isDownloadRequested, isTrue);
      expect(service.isPaused, isFalse);

      // Network returns -> automatically resumes and finishes!
      failNetwork = false;
      connectivityController.add(true);

      await _waitUntil(
        () =>
            container.read(offlinePackProvider).status ==
            OfflinePackStatus.completed,
      );

      expect(fetchedIds, unorderedEquals([1, 2, 3]));
      expect(await db.countCachedDetails(), 3);
      expect(service.isDownloadRequested, isFalse);
    });
  });
}
