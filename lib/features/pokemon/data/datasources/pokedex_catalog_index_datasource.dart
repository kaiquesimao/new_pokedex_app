import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokedex_catalog_entry.dart';

/// Bundled asset path for the precomputed Pokédex catalog index.
const String kPokedexCatalogIndexAsset = 'assets/pokedex/catalog_index.json';

/// Loads and caches [PokedexCatalogIndex] from the bundled JSON asset.
class PokedexCatalogIndexDataSource {
  new({AssetBundle? bundle, this._assetPath = kPokedexCatalogIndexAsset})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String _assetPath;

  PokedexCatalogIndex? _cache;
  Future<PokedexCatalogIndex>? _pending;

  /// Parses the compact JSON format emitted by
  /// `scripts/generate_pokedex_index.mjs`.
  static PokedexCatalogIndex parseJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid catalog index JSON root');
    }

    final typeNames = (decoded['types'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false);
    final eggGroupNames = (decoded['eggGroups'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false);
    final abilityNames = (decoded['abilities'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false);

    final rawEntries = decoded['entries'] as List<dynamic>? ?? const [];
    final entries = <PokedexCatalogEntry>[];

    for (final raw in rawEntries) {
      if (raw is! Map<String, dynamic>) continue;
      final id = raw['id'] as int?;
      if (id == null || id <= 0) continue;

      final speciesId = raw['sp'] as int? ?? id;
      final slug = raw['s'] as String? ?? '';
      final generationId = raw['g'] as int? ?? 0;
      final height = raw['h'] as int? ?? 0;
      final weight = raw['w'] as int? ?? 0;
      final flags = raw['c'] as int? ?? 0;
      final isDefault = (raw['d'] as int? ?? 1) != 0;
      final isMega = (raw['m'] as int? ?? 0) != 0;

      final types = <PokemonType>[];
      for (final idx in raw['t'] as List<dynamic>? ?? const []) {
        if (idx is int && idx >= 0 && idx < typeNames.length) {
          final parsed = PokemonType.fromApiName(typeNames[idx]);
          if (parsed != null) types.add(parsed);
        }
      }

      final statsRaw = raw['st'] as List<dynamic>? ?? const [];
      int statAt(int i) => i < statsRaw.length ? (statsRaw[i] as int? ?? 0) : 0;

      final eggGroups = <String>[];
      for (final idx in raw['eg'] as List<dynamic>? ?? const []) {
        if (idx is int && idx >= 0 && idx < eggGroupNames.length) {
          eggGroups.add(eggGroupNames[idx]);
        }
      }

      final abilities = <String>[];
      for (final idx in raw['ab'] as List<dynamic>? ?? const []) {
        if (idx is int && idx >= 0 && idx < abilityNames.length) {
          abilities.add(abilityNames[idx]);
        }
      }

      entries.add(
        PokedexCatalogEntry(
          id: id,
          speciesId: speciesId,
          slug: slug,
          types: List.unmodifiable(types),
          generationId: generationId,
          hp: statAt(0),
          attack: statAt(1),
          defense: statAt(2),
          spAtk: statAt(3),
          spDef: statAt(4),
          speed: statAt(5),
          height: height,
          weight: weight,
          eggGroups: List.unmodifiable(eggGroups),
          abilities: List.unmodifiable(abilities),
          isLegendary: (flags & 1) != 0,
          isMythical: (flags & 2) != 0,
          isUltraBeast: (flags & 4) != 0,
          isDefault: isDefault,
          isMega: isMega,
        ),
      );
    }

    final sortedEggGroups = List<String>.from(eggGroupNames)..sort();
    final sortedAbilities = List<String>.from(abilityNames)..sort();

    return PokedexCatalogIndex(
      entries: List.unmodifiable(entries),
      eggGroups: List.unmodifiable(sortedEggGroups),
      abilities: List.unmodifiable(sortedAbilities),
    );
  }

  Future<PokedexCatalogIndex> load() {
    final cached = _cache;
    if (cached != null) return Future.syncValue(cached);

    return _pending ??= () async {
      try {
        final raw = await _bundle.loadString(_assetPath);
        final parsed = parseJson(raw);
        _cache = parsed;
        return parsed;
      } finally {
        _pending = null;
      }
    }();
  }
}

final pokedexCatalogIndexDataSourceProvider =
    Provider<PokedexCatalogIndexDataSource>(
      (ref) => PokedexCatalogIndexDataSource(),
    );

final pokedexCatalogIndexProvider = FutureProvider<PokedexCatalogIndex>(
  (ref) => ref.watch(pokedexCatalogIndexDataSourceProvider).load(),
);
