import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/offline_pack/data/offline_pack_service.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokedex_catalog_index_datasource.dart';

/// Provides the [OfflinePackService] wired to Drift, `SharedPreferences`, and
/// `PokemonRepository.getPokemonDetail`.
final offlinePackServiceProvider = Provider<OfflinePackService>((ref) {
  final database = ref.watch(appDatabaseProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return OfflinePackService(
    database: database,
    prefs: prefs,
    detailFetcher: (pokemonId) async {
      await ref.read(pokemonRepositoryProvider).getPokemonDetail(pokemonId);
    },
  );
});

/// Exposes reactive [OfflinePackState] and actions to manage the offline pack.
final offlinePackProvider =
    NotifierProvider<OfflinePackNotifier, OfflinePackState>(
      OfflinePackNotifier.new,
    );

class OfflinePackNotifier extends Notifier<OfflinePackState> {
  bool _cancelled = false;
  bool _running = false;

  @override
  OfflinePackState build() {
    final service = ref.watch(offlinePackServiceProvider);
    _cancelled = false;
    _running = false;

    ref
      ..onDispose(() {
        _cancelled = true;
      })
      ..listen<AsyncValue<bool>>(connectivityStatusProvider, (previous, next) {
        final isOnline = next.value;
        final wasOnline = previous?.value;
        if (isOnline == true &&
            wasOnline != true &&
            service.isDownloadRequested &&
            !service.isPaused &&
            !state.isComplete &&
            !_running) {
          unawaited(startDownload());
        }
      });

    unawaited(
      Future.microtask(() {
        if (ref.mounted) {
          unawaited(refresh());
        }
      }),
    );

    return OfflinePackState(
      status: service.isPaused
          ? OfflinePackStatus.paused
          : OfflinePackStatus.idle,
      includeFullDetails: service.includeFullDetails,
      bannerDismissed: service.bannerDismissed,
    );
  }

  /// Refreshes cached counts and completion status from Drift.
  Future<void> refresh() async {
    if (_running) return;
    final service = ref.read(offlinePackServiceProvider);
    try {
      final catalog = await ref.read(pokedexCatalogIndexProvider.future);
      if (!ref.mounted || _running) return;
      final loaded = await service.loadStatus(catalog: catalog);
      if (!ref.mounted || _running) return;
      state = loaded;
      if (service.isDownloadRequested &&
          !service.isPaused &&
          !loaded.isComplete &&
          !_running) {
        unawaited(startDownload());
      }
    } on Object {
      // Keep the current snapshot if the catalog index cannot be read yet.
    }
  }

  /// Toggles opt-in downloading of full detail payloads (disabled while
  /// actively downloading).
  Future<void> setIncludeFullDetails({required bool value}) async {
    if (_running || state.isDownloading) return;
    final service = ref.read(offlinePackServiceProvider);
    await service.setIncludeFullDetails(value: value);
    if (!ref.mounted || _running) return;

    final isComplete =
        state.totalEntries > 0 &&
        state.summariesCached >= state.totalEntries &&
        (!value || state.detailsCached >= state.totalEntries);
    if (value && !isComplete) {
      await service.setPaused(value: false);
      await service.setDownloadRequested(value: true);
      if (!ref.mounted || _running) return;
      state = state.copyWith(
        includeFullDetails: true,
        status: OfflinePackStatus.idle,
        clearErrorMessage: true,
      );
      unawaited(startDownload());
      return;
    }

    final nextStatus = isComplete
        ? OfflinePackStatus.completed
        : state.isPaused
        ? OfflinePackStatus.paused
        : OfflinePackStatus.idle;

    state = state.copyWith(
      includeFullDetails: value,
      status: nextStatus,
      clearErrorMessage: true,
    );
  }

  /// Starts or resumes downloading the offline pack.
  Future<void> startDownload() async {
    if (_running) return;
    _running = true;
    _cancelled = false;

    final service = ref.read(offlinePackServiceProvider);
    final includeFullDetails = state.includeFullDetails;

    try {
      final catalog = await ref.read(pokedexCatalogIndexProvider.future);
      if (!ref.mounted) return;
      if (_cancelled) {
        await service.setPaused(value: true);
        if (ref.mounted) {
          state = state.copyWith(status: OfflinePackStatus.paused);
        }
        return;
      }

      await service.startOrResume(
        catalog: catalog,
        includeFullDetails: includeFullDetails,
        onProgress: (next) {
          if (ref.mounted) {
            state = next;
          }
        },
        isCancelled: () => _cancelled || !ref.mounted,
      );
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          status: OfflinePackStatus.error,
          errorMessage: error.toString(),
        );
      }
    } finally {
      _running = false;
    }
  }

  /// Requests a clean pause after the current chunk or batch completes.
  Future<void> pause() async {
    _cancelled = true;
    final service = ref.read(offlinePackServiceProvider);
    await service.setDownloadRequested(value: false);
    await service.setPaused(value: true);
    if (!ref.mounted) return;
    state = state.copyWith(status: OfflinePackStatus.paused);
  }

  /// Clears all cached Pokémon summaries and full detail payloads.
  Future<void> clearPack() async {
    _cancelled = true;
    final service = ref.read(offlinePackServiceProvider);
    await service.clearPack();
    if (!ref.mounted) return;
    state = state.copyWith(
      status: OfflinePackStatus.idle,
      summariesCached: 0,
      detailsCached: 0,
      clearErrorMessage: true,
    );
  }

  /// Permanently dismisses the Pokédex list offline download banner.
  Future<void> dismissBanner() async {
    final service = ref.read(offlinePackServiceProvider);
    await service.setBannerDismissed(value: true);
    if (!ref.mounted) return;
    state = state.copyWith(bannerDismissed: true);
  }
}
