import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/features/offline_pack/data/offline_pack_service.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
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
}
