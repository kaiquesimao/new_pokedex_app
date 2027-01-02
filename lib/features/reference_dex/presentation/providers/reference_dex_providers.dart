import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/reference_dex/data/reference_dex_repository.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:riverpod/misc.dart';

class _AsyncSemaphore(final int _maxConcurrent) {
  int _active = 0;
  final Queue<Completer<void>> _waiters = Queue<Completer<void>>();

  Future<T> run<T>(Future<T> Function() action) async {
    if (_active >= _maxConcurrent) {
      final completer = Completer<void>();
      _waiters.addLast(completer);
      await completer.future;
    }
    _active++;
    try {
      return await action();
    } finally {
      _active--;
      if (_waiters.isNotEmpty) {
        _waiters.removeFirst().complete();
      }
    }
  }
}

final _referenceLabelSemaphoreProvider = Provider<_AsyncSemaphore>(
  (ref) => _AsyncSemaphore(4),
);

/// Provides the Drift-first [ReferenceDexRepository] backed by [dioProvider].
final Provider<ReferenceDexRepository> referenceDexRepositoryProvider =
    Provider<ReferenceDexRepository>((ref) {
      final db = ref.watch(appDatabaseProvider);
      final dio = ref.watch(dioProvider);
      final mt = ref.watch(machineTranslationBackendProvider);

      return ReferenceDexRepository(
        db,
        (path) async {
          try {
            final response = await dio.get<Map<String, dynamic>>(path);
            return response.data ?? const {};
          } on DioException catch (e) {
            mapDioException(e, loadTarget: _loadTargetForPath(path));
          }
        },
        machineTranslation: mt,
      );
    });

ApiLoadTarget _loadTargetForPath(String path) {
  final normalized = path.toLowerCase();
  if (normalized.startsWith('/move')) return ApiLoadTarget.move;
  if (normalized.startsWith('/item')) return ApiLoadTarget.item;
  if (normalized.startsWith('/ability')) return ApiLoadTarget.ability;
  return ApiLoadTarget.pokemonList;
}

/// Fetches and caches the reference index list for a given category.
final FutureProviderFamily<List<ReferenceListItem>, ReferenceDexCategory>
referenceDexListProvider =
    FutureProvider.family<List<ReferenceListItem>, ReferenceDexCategory>(
      (ref, category) {
        final repository = ref.watch(referenceDexRepositoryProvider);
        return repository.getList(category);
      },
      retry: (_, _) => null,
    );

/// Fetches and caches move detail data for `slug` in the active app locale.
final FutureProviderFamily<ReferenceMoveDetail, String>
referenceMoveDetailProvider =
    FutureProvider.family<ReferenceMoveDetail, String>(
      (ref, slug) {
        final repository = ref.watch(referenceDexRepositoryProvider);
        final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
        return repository.getMoveDetail(slug, targetLang: targetLang);
      },
      retry: (_, _) => null,
    );

/// Fetches and caches item detail data for `slug` in the active app locale.
final FutureProviderFamily<ReferenceItemDetail, String>
referenceItemDetailProvider =
    FutureProvider.family<ReferenceItemDetail, String>(
      (ref, slug) {
        final repository = ref.watch(referenceDexRepositoryProvider);
        final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
        return repository.getItemDetail(slug, targetLang: targetLang);
      },
      retry: (_, _) => null,
    );

/// Lazily translates a reference-dex display label with max 4 concurrent MT
/// calls, backed by [machineTranslationBackendProvider] (L1 RAM + L2 Drift).
final FutureProviderFamily<String, ({String fallbackName, String targetLang})>
referenceLocalizedLabelProvider =
    FutureProvider.family<String, ({String fallbackName, String targetLang})>(
      (ref, key) async {
        final fallback = key.fallbackName.trim();
        if (fallback.isEmpty || key.targetLang == 'en') {
          return fallback;
        }
        final mt = ref.watch(machineTranslationBackendProvider);
        final semaphore = ref.watch(_referenceLabelSemaphoreProvider);
        final translated = await semaphore.run(
          () => mt.translate(
            text: fallback,
            fromLang: 'en',
            toLang: key.targetLang,
          ),
        );
        return (translated != null && translated.trim().isNotEmpty)
            ? translated.trim()
            : fallback;
      },
      retry: (_, _) => null,
    );

/// Loads all cached translations for `en -> targetLang` from Drift so lists and
/// pickers can display and search localized names without extra network calls.
final FutureProviderFamily<Map<String, String>, String>
cachedTranslationsMapProvider =
    FutureProvider.family<Map<String, String>, String>(
      (ref, targetLang) async {
        if (targetLang == 'en') return const {};
        final db = ref.watch(appDatabaseProvider);
        try {
          final map = await db.listTranslationsForPair(
            fromLang: 'en',
            toLang: targetLang,
          );
          if (map.isNotEmpty && ref.mounted) {
            ref
                .read(machineTranslationBackendProvider)
                .seedRamCache(
                  fromLang: 'en',
                  toLang: targetLang,
                  entries: map,
                );
          }
          return map;
        } on Object {
          return const {};
        }
      },
      retry: (_, _) => null,
    );
