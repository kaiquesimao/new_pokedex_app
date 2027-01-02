import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/game_text_resolver.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';

final machineTranslationBackendProvider = Provider<MachineTranslationBackend>(
  (ref) => DriftMachineTranslationBackend(ref.watch(appDatabaseProvider)),
);

String? _referenceCategoryFor(ApiLoadTarget resource) {
  return switch (resource) {
    ApiLoadTarget.ability => 'ability_detail',
    ApiLoadTarget.eggGroup => 'egg_group_detail',
    ApiLoadTarget.item => 'item_detail',
    _ => null,
  };
}

List<dynamic>? _decodeCachedNames(String payloadJson) {
  try {
    final decoded = jsonDecode(payloadJson);
    if (decoded is Map<String, dynamic>) {
      final names = decoded['names'];
      if (names is List<dynamic>) return names;
    } else if (decoded is Map<Object?, Object?>) {
      final names = decoded['names'];
      if (names is List<dynamic>) return names;
    }
  } on FormatException {
    return null;
  }
  return null;
}

final gameTextResolverProvider = Provider<GameTextResolver>((ref) {
  final remote = ref.watch(pokemonRemoteDataSourceProvider);
  final db = ref.watch(appDatabaseProvider);

  Future<List<dynamic>> fetchEntries(
    ApiLoadTarget resource,
    String slug,
  ) async {
    final category = _referenceCategoryFor(resource);
    if (category == null) return const [];

    final normalizedSlug = slug.trim().toLowerCase();
    try {
      final cached = await db.getReferenceEntry(
        category: category,
        slug: normalizedSlug,
      );
      if (cached != null) {
        final names = _decodeCachedNames(cached.payloadJson);
        if (names != null) return names;
      }
    } on Object {
      // Fall through to remote fetch if cache read fails.
    }

    final json = await switch (resource) {
      ApiLoadTarget.ability => remote.fetchAbility(normalizedSlug),
      ApiLoadTarget.eggGroup => remote.fetchEggGroup(normalizedSlug),
      ApiLoadTarget.item => remote.fetchItem(normalizedSlug),
      _ => Future.syncValue(const <String, dynamic>{}),
    };

    try {
      final rawName = json['name'];
      final displayName = rawName is String && rawName.trim().isNotEmpty
          ? rawName.trim()
          : normalizedSlug;
      await db.upsertReferenceEntry(
        category: category,
        slug: normalizedSlug,
        name: displayName,
        payloadJson: jsonEncode(json),
      );
    } on Object {
      // Keep resolved payload even if cache write fails.
    }

    return json['names'] as List<dynamic>? ?? const [];
  }

  return GameTextResolver(
    machineTranslation: ref.watch(machineTranslationBackendProvider),
    fetchResourceEntries: fetchEntries,
  );
});
