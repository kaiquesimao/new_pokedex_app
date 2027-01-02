import 'dart:convert';

import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/features/pokemon/data/models/evolution_models.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_models.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_ref.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_display_names.dart';

typedef PokemonNameIndexRef = ({int id, String name, String localizedName});

class PokemonLocalDataSource(final AppDatabase _db) {
  static const String speciesCategory = 'pokemon_species';
  static const String evolutionChainCategory = 'evolution_chain';

  Future<PokemonSpeciesResponse?> getSpecies(
    int speciesId, {
    bool allowStale = false,
  }) async {
    final entry = await _db.getReferenceEntry(
      category: speciesCategory,
      slug: '$speciesId',
    );
    if (entry == null) return null;
    if (!allowStale && !_db.isFresh(entry.cachedAt)) return null;
    try {
      final decoded = jsonDecode(entry.payloadJson);
      if (decoded is Map<String, dynamic>) {
        return PokemonSpeciesResponse.fromJson(decoded);
      }
      if (decoded is Map<Object?, Object?>) {
        return PokemonSpeciesResponse.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> saveSpecies(PokemonSpeciesResponse species) {
    return _db.upsertReferenceEntry(
      category: speciesCategory,
      slug: '${species.id}',
      name: '${species.id}',
      payloadJson: jsonEncode(species.toJson()),
    );
  }

  Future<EvolutionChainResponse?> getEvolutionChain(
    int chainId, {
    bool allowStale = false,
  }) async {
    final entry = await _db.getReferenceEntry(
      category: evolutionChainCategory,
      slug: '$chainId',
    );
    if (entry == null) return null;
    if (!allowStale && !_db.isFresh(entry.cachedAt)) return null;
    try {
      final decoded = jsonDecode(entry.payloadJson);
      if (decoded is Map<String, dynamic>) {
        return EvolutionChainResponse.fromJson(decoded);
      }
      if (decoded is Map<Object?, Object?>) {
        return EvolutionChainResponse.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> saveEvolutionChain(
    int chainId,
    EvolutionChainResponse chain,
  ) {
    return _db.upsertReferenceEntry(
      category: evolutionChainCategory,
      slug: '$chainId',
      name: '$chainId',
      payloadJson: jsonEncode(chain.toJson()),
    );
  }

  Future<PokemonSummary?> getSummary(int id, {bool allowStale = false}) async {
    final entry = await _db.getEntry(id);
    if (entry == null) return null;
    if (!allowStale && !_db.isFresh(entry.cachedAt)) return null;

    return _entryToSummary(entry);
  }

  Future<List<PokemonSummary>> getSummaries(
    List<int> ids, {
    bool allowStale = false,
  }) async {
    final entries = await _db.getEntriesByIds(ids);
    return entries
        .where((e) => allowStale || _db.isFresh(e.cachedAt))
        .map(_entryToSummary)
        .toList();
  }

  Future<PokemonResponse?> getPokemonResponse(
    int id, {
    bool allowStale = false,
  }) async {
    final entry = await _db.getEntry(id);
    if (entry?.detailJson == null) return null;
    if (!allowStale && !_db.isFresh(entry!.cachedAt)) {
      return null;
    }
    return PokemonResponse.fromJson(
      jsonDecode(entry!.detailJson!) as Map<String, dynamic>,
    );
  }

  Future<int> countCachedSummaries() => _db.countCachedEntries();

  Future<bool> hasCachedData() async {
    return (await countCachedSummaries()) > 0;
  }

  Future<List<PokemonSummary>> getCachedSummariesPage({
    required int offset,
    required int limit,
  }) async {
    final entries = await _db.getCachedEntriesPage(
      offset: offset,
      limit: limit,
    );
    return entries.map(_entryToSummary).toList();
  }

  Future<List<int>> getAllCachedSummaryIds() => _db.getAllCachedEntryIds();

  Future<List<PokemonRef>> searchCachedRefsByName(String query) async {
    final rows = await _db.searchCachedEntriesByName(query);
    return rows.map((row) => PokemonRef(id: row.id, name: row.name)).toList();
  }

  Future<void> saveSummary(PokemonSummary summary) {
    return _db.upsertSummary(
      id: summary.id,
      name: summary.name,
      types: summary.types.map((t) => t.apiName).toList(),
      spriteUrl: summary.spriteUrl,
    );
  }

  Future<void> savePokemonResponse(PokemonResponse response) {
    return _db.upsertDetail(
      id: response.id,
      detailJson: jsonEncode(_responseToJson(response)),
    );
  }

  Future<void> replaceNameIndex(List<Object> refs) {
    // Accept either `PokemonRef` instances (tests/legacy) or records with
    // named fields `(id, name, localizedName)` supplied by the repository.
    final entries = refs.map((ref) {
      if (ref is PokemonRef) {
        return (
          id: ref.id,
          name: ref.name,
          localizedName: ref.name,
        );
      }
      if (ref is PokemonNameIndexRef) {
        return ref;
      }
      throw ArgumentError.value(ref, 'refs', 'Unsupported name index entry');
    }).toList();

    return _db.replaceNameIndex(entries);
  }

  Future<void> upsertNameIndex(List<PokemonNameIndexRef> refs) {
    return _db.upsertNameIndexEntries(refs);
  }

  Future<bool> isNameIndexReady() async {
    return (await _db.countNameIndex()) > 0;
  }

  Future<List<PokemonRef>> searchRefsByName(String query) async {
    final rows = await _db.searchIdsByName(query);
    return rows.map((row) => PokemonRef(id: row.id, name: row.name)).toList();
  }

  Future<List<PokemonRef>> getIndexedRefs() async {
    final rows = await _db.getAllIndexedRefs();
    return rows.map((row) => PokemonRef(id: row.id, name: row.name)).toList();
  }

  PokemonSummary _entryToSummary(CachedPokemonEntry entry) {
    final types = (jsonDecode(entry.typesJson) as List<dynamic>)
        .map((e) => e as String)
        .toList();

    int? height;
    int? weight;
    bool? isDefault;
    var isMega = false;
    var spriteUrl = entry.spriteUrl;
    String? shinySpriteUrl;
    var apiName = entry.name;
    if (entry.detailJson != null) {
      final detail = jsonDecode(entry.detailJson!) as Map<String, dynamic>;
      height = detail['height'] as int?;
      weight = detail['weight'] as int?;
      isDefault = detail['is_default'] as bool?;
      isMega = detail['is_mega'] as bool? ?? false;
      final detailName = detail['name'] as String?;
      if (detailName != null && detailName.isNotEmpty) {
        apiName = detailName;
      }
      final sprites = PokemonSprites.fromJson(detail['sprites']);
      spriteUrl = sprites.displayUrl ?? spriteUrl;
      shinySpriteUrl = sprites.shinyDisplayUrl;
    }

    return PokemonSummary(
      id: entry.id,
      slug: apiName,
      name: _displayNameFromCache(
        cachedName: entry.name,
        apiName: apiName,
        isDefault: isDefault,
      ),
      types: types
          .map(PokemonType.fromApiName)
          .whereType<PokemonType>()
          .toList(),
      spriteUrl: spriteUrl,
      shinySpriteUrl: shinySpriteUrl,
      height: height,
      weight: weight,
      isDefault: isDefault,
      isMega: isMega,
    );
  }

  /// Rebuilds form-aware labels; keeps localized species names from cache.
  static String _displayNameFromCache({
    required String cachedName,
    required String apiName,
    required bool? isDefault,
  }) {
    if (isDefault == true && !_looksLikeApiSlug(cachedName)) {
      return cachedName;
    }

    return PokemonDisplayNames.resolve(
      apiName: apiName,
      speciesLocalizedName: _speciesHintFromCachedName(cachedName),
      isDefault: isDefault,
    );
  }

  /// Cached `name` may be an API slug or a localized display name.
  static String? _speciesHintFromCachedName(String cachedName) {
    if (_looksLikeApiSlug(cachedName)) return null;
    final parts = cachedName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    // Form-aware cache values look like "Charizard Mega X" — first token is
    // the species label. Single-token values are species-only ("Charizard").
    return parts.isEmpty ? null : parts.first;
  }

  static bool _looksLikeApiSlug(String value) {
    if (value.isEmpty) return true;
    return value == value.toLowerCase() && !value.contains(' ');
  }

  Map<String, dynamic> _responseToJson(PokemonResponse response) {
    return {
      'id': response.id,
      'name': response.name,
      'height': response.height,
      'weight': response.weight,
      'is_default': response.isDefault,
      'is_mega': response.isMega ?? false,
      if (response.speciesId != null) 'species_id': response.speciesId,
      if (response.sprites != null) 'sprites': response.sprites,
      'types': response.types
          .map(
            (t) => {
              'slot': t.slot,
              'type': {'name': t.name},
            },
          )
          .toList(),
      'stats': response.stats
          .map(
            (s) => {
              'base_stat': s.baseStat,
              'stat': {'name': s.name},
            },
          )
          .toList(),
      'abilities': response.abilities
          .map(
            (a) => {
              'is_hidden': a.isHidden,
              'ability': {'name': a.name},
            },
          )
          .toList(),
      if (response.cries.latest != null || response.cries.legacy != null)
        'cries': {
          if (response.cries.latest != null) 'latest': response.cries.latest,
          if (response.cries.legacy != null) 'legacy': response.cries.legacy,
        },
      if (response.moves.isNotEmpty)
        'moves': response.moves
            .map(
              (m) => {
                'move': {'name': m.slug},
                'version_group_details': [
                  {
                    'level_learned_at': m.levelLearnedAt,
                    'move_learn_method': {'name': m.learnMethod.apiName},
                    'version_group': {'name': m.versionGroup},
                  },
                ],
              },
            )
            .toList(),
    };
  }
}
