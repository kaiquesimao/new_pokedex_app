import 'package:dio/dio.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fetches and caches a single Pokémon's full detail payload into local storage.
typedef PokemonDetailFetcher = Future<void> Function(int pokemonId);

/// Injectable delay callback used for batch pacing and exponential backoff.
typedef OfflinePackDelay = Future<void> Function(Duration duration);

Future<void> _defaultDelay(Duration duration) =>
    Future<void>.delayed(duration);

/// Coordinates local hydration and optional full-detail download of the
/// Pokédex offline pack.
class OfflinePackService {
  new({
    required this._database,
    required this._prefs,
    required this._detailFetcher,
    this._delay = _defaultDelay,
    this.summaryBatchSize = 100,
    this.concurrency = 4,
    this.batchDelay = const Duration(milliseconds: 250),
    this.maxRetries = 3,
    this.initialBackoff = const Duration(milliseconds: 500),
  });

  static const String includeDetailsKey = 'offline_pack_include_details';
  static const String bannerDismissedKey = 'offline_pack_banner_dismissed';
  static const String pausedKey = 'offline_pack_paused';
  static const String downloadRequestedKey = 'offline_pack_download_requested';

  final AppDatabase _database;
  final SharedPreferences _prefs;
  final PokemonDetailFetcher _detailFetcher;
  final OfflinePackDelay _delay;

  final int summaryBatchSize;
  final int concurrency;
  final Duration batchDelay;
  final int maxRetries;
  final Duration initialBackoff;

  bool get includeFullDetails => _prefs.getBool(includeDetailsKey) ?? false;

  bool get bannerDismissed => _prefs.getBool(bannerDismissedKey) ?? false;

  bool get isPaused => _prefs.getBool(pausedKey) ?? false;

  bool get isDownloadRequested => _prefs.getBool(downloadRequestedKey) ?? false;

  Future<bool> setIncludeFullDetails({required bool value}) {
    return _prefs.setBool(includeDetailsKey, value);
  }

  Future<bool> setBannerDismissed({required bool value}) {
    return _prefs.setBool(bannerDismissedKey, value);
  }

  Future<bool> setPaused({required bool value}) {
    return _prefs.setBool(pausedKey, value);
  }

  Future<bool> setDownloadRequested({required bool value}) {
    return _prefs.setBool(downloadRequestedKey, value);
  }

  /// Reads real Drift counts and combines them with persisted preferences.
  Future<OfflinePackState> loadStatus({
    required PokedexCatalogIndex catalog,
    bool? includeFullDetails,
    bool? bannerDismissed,
  }) async {
    final resolvedInclude = includeFullDetails ?? this.includeFullDetails;
    final resolvedDismissed = bannerDismissed ?? this.bannerDismissed;
    final total = catalog.entries.length;
    final summariesCached = await _database.countCachedEntries();
    final detailsCached = await _database.countCachedDetails();

    final isComplete =
        total > 0 &&
        summariesCached >= total &&
        (!resolvedInclude || detailsCached >= total);

    final status = isComplete
        ? OfflinePackStatus.completed
        : isPaused
        ? OfflinePackStatus.paused
        : OfflinePackStatus.idle;

    return OfflinePackState(
      status: status,
      summariesCached: summariesCached,
      detailsCached: detailsCached,
      totalEntries: total,
      includeFullDetails: resolvedInclude,
      bannerDismissed: resolvedDismissed,
    );
  }

  /// Hydrates the essential catalog pack locally and, when
  /// [includeFullDetails] is `true`, downloads missing full detail payloads in
  /// polite, resumable batches.
  Future<void> startOrResume({
    required PokedexCatalogIndex catalog,
    required bool includeFullDetails,
    required void Function(OfflinePackState) onProgress,
    required bool Function() isCancelled,
  }) async {
    await setIncludeFullDetails(value: includeFullDetails);
    await setPaused(value: false);
    await setDownloadRequested(value: true);

    final entries = catalog.entries;
    final total = entries.length;
    final dismissed = bannerDismissed;

    var summariesCached = await _database.countCachedEntries();
    var detailsCached = await _database.countCachedDetails();

    if (total == 0) {
      onProgress(
        OfflinePackState(
          summariesCached: summariesCached,
          detailsCached: detailsCached,
          includeFullDetails: includeFullDetails,
          bannerDismissed: dismissed,
        ),
      );
      return;
    }

    onProgress(
      OfflinePackState(
        status: OfflinePackStatus.downloading,
        summariesCached: summariesCached,
        detailsCached: detailsCached,
        totalEntries: total,
        includeFullDetails: includeFullDetails,
        bannerDismissed: dismissed,
      ),
    );

    // Phase 1: Essential pack — instant local batch upsert, zero remote calls.
    final nameIndexCount = await _database.countNameIndex();
    final needsEssentialHydration =
        summariesCached < total || nameIndexCount < total || !includeFullDetails;

    if (needsEssentialHydration) {
      for (var i = 0; i < total; i += summaryBatchSize) {
        if (isCancelled()) {
          await _emitPaused(
            onProgress: onProgress,
            total: total,
            includeFullDetails: includeFullDetails,
            dismissed: dismissed,
          );
          return;
        }

        final end = (i + summaryBatchSize) < total
            ? (i + summaryBatchSize)
            : total;
        final chunk = entries.sublist(i, end);

        await _database.upsertSummaries([
          for (final entry in chunk)
            (
              id: entry.id,
              name: entry.slug,
              types: entry.types.map((t) => t.apiName).toList(growable: false),
              spriteUrl: PokemonSpriteUrls.homeSpriteForId(entry.id),
            ),
        ]);
        await _database.upsertNameIndexEntries([
          for (final entry in chunk)
            (
              id: entry.id,
              name: entry.slug,
              localizedName: entry.displayName,
            ),
        ]);

        summariesCached = await _database.countCachedEntries();
        detailsCached = await _database.countCachedDetails();

        onProgress(
          OfflinePackState(
            status: OfflinePackStatus.downloading,
            summariesCached: summariesCached,
            detailsCached: detailsCached,
            totalEntries: total,
            includeFullDetails: includeFullDetails,
            bannerDismissed: dismissed,
          ),
        );
      }
    }

    if (isCancelled()) {
      await _emitPaused(
        onProgress: onProgress,
        total: total,
        includeFullDetails: includeFullDetails,
        dismissed: dismissed,
      );
      return;
    }

    if (!includeFullDetails) {
      await setDownloadRequested(value: false);
      summariesCached = await _database.countCachedEntries();
      detailsCached = await _database.countCachedDetails();
      onProgress(
        OfflinePackState(
          status: OfflinePackStatus.completed,
          summariesCached: summariesCached,
          detailsCached: detailsCached,
          totalEntries: total,
          bannerDismissed: dismissed,
        ),
      );
      return;
    }

    // Phase 2: Optional opt-in full detail download (resumable & polite).
    final cachedDetailIds = await _database.getCachedDetailIds();
    final missingIds = entries
        .map((e) => e.id)
        .where((id) => !cachedDetailIds.contains(id))
        .toList(growable: false);

    if (missingIds.isEmpty) {
      await setDownloadRequested(value: false);
      summariesCached = await _database.countCachedEntries();
      detailsCached = await _database.countCachedDetails();
      onProgress(
        OfflinePackState(
          status: OfflinePackStatus.completed,
          summariesCached: summariesCached,
          detailsCached: detailsCached,
          totalEntries: total,
          includeFullDetails: true,
          bannerDismissed: dismissed,
        ),
      );
      return;
    }

    final batchSize = concurrency < 1 ? 1 : concurrency;
    for (var i = 0; i < missingIds.length; i += batchSize) {
      if (isCancelled()) {
        await _emitPaused(
          onProgress: onProgress,
          total: total,
          includeFullDetails: true,
          dismissed: dismissed,
        );
        return;
      }

      final end = (i + batchSize) < missingIds.length
          ? (i + batchSize)
          : missingIds.length;
      final batchIds = missingIds.sublist(i, end);

      final errors = await Future.wait(
        batchIds.map((id) => _fetchWithRetry(id, isCancelled: isCancelled)),
      );

      summariesCached = await _database.countCachedEntries();
      detailsCached = await _database.countCachedDetails();

      if (isCancelled()) {
        await _emitPaused(
          onProgress: onProgress,
          total: total,
          includeFullDetails: true,
          dismissed: dismissed,
        );
        return;
      }

      final firstError = errors.whereType<Object>().firstOrNull;
      if (firstError != null) {
        onProgress(
          OfflinePackState(
            status: OfflinePackStatus.error,
            summariesCached: summariesCached,
            detailsCached: detailsCached,
            totalEntries: total,
            includeFullDetails: true,
            bannerDismissed: dismissed,
            errorMessage: firstError.toString(),
          ),
        );
        return;
      }

      onProgress(
        OfflinePackState(
          status: OfflinePackStatus.downloading,
          summariesCached: summariesCached,
          detailsCached: detailsCached,
          totalEntries: total,
          includeFullDetails: true,
          bannerDismissed: dismissed,
        ),
      );

      if (end < missingIds.length && !isCancelled()) {
        await _delay(batchDelay);
      }
    }

    if (isCancelled()) {
      await _emitPaused(
        onProgress: onProgress,
        total: total,
        includeFullDetails: true,
        dismissed: dismissed,
      );
      return;
    }

    await setPaused(value: false);
    await setDownloadRequested(value: false);
    summariesCached = await _database.countCachedEntries();
    detailsCached = await _database.countCachedDetails();
    onProgress(
      OfflinePackState(
        status: OfflinePackStatus.completed,
        summariesCached: summariesCached,
        detailsCached: detailsCached,
        totalEntries: total,
        includeFullDetails: true,
        bannerDismissed: dismissed,
      ),
    );
  }

  /// Clears all cached Pokémon entries (summaries and details) and resets the
  /// paused and download-requested flags.
  Future<void> clearPack() async {
    await _database.clearCachedPokemonEntries();
    await setPaused(value: false);
    await setDownloadRequested(value: false);
  }

  Future<void> _emitPaused({
    required void Function(OfflinePackState) onProgress,
    required int total,
    required bool includeFullDetails,
    required bool dismissed,
  }) async {
    await setPaused(value: true);
    final summariesCached = await _database.countCachedEntries();
    final detailsCached = await _database.countCachedDetails();
    onProgress(
      OfflinePackState(
        status: OfflinePackStatus.paused,
        summariesCached: summariesCached,
        detailsCached: detailsCached,
        totalEntries: total,
        includeFullDetails: includeFullDetails,
        bannerDismissed: dismissed,
      ),
    );
  }

  Future<Object?> _fetchWithRetry(
    int pokemonId, {
    required bool Function() isCancelled,
  }) async {
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      if (isCancelled()) return null;
      try {
        await _detailFetcher(pokemonId);
        return null;
      } on Object catch (error) {
        if (isCancelled()) return null;
        if (!_isTransientError(error) || attempt >= maxRetries) {
          return error;
        }
        final multiplier = 1 << attempt;
        await _delay(initialBackoff * multiplier);
      }
    }
    return null;
  }

  static bool _isTransientError(Object error) {
    if (error is ServiceUnavailableException || error is NetworkException) {
      return true;
    }
    if (error is ApiException) {
      final code = error.statusCode;
      return code != null && (code == 429 || (code >= 500 && code < 600));
    }
    if (error is DioException) {
      final code = error.response?.statusCode;
      if (code != null) {
        return code == 429 || (code >= 500 && code < 600);
      }
      return error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError;
    }
    return false;
  }
}
