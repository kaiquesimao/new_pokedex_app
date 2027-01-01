import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/reference_dex/data/reference_dex_repository.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:riverpod/misc.dart';

/// Provides the Drift-first [ReferenceDexRepository] backed by [dioProvider].
final Provider<ReferenceDexRepository> referenceDexRepositoryProvider =
    Provider<ReferenceDexRepository>((ref) {
      final db = ref.watch(appDatabaseProvider);
      final dio = ref.watch(dioProvider);

      return ReferenceDexRepository(db, (path) async {
        try {
          final response = await dio.get<Map<String, dynamic>>(path);
          return response.data ?? const {};
        } on DioException catch (e) {
          mapDioException(e, loadTarget: _loadTargetForPath(path));
        }
      });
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
