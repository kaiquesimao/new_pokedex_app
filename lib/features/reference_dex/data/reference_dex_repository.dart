import 'dart:convert';

import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_move_models.dart';
import 'package:pokedex_app/features/pokemon/data/special_moves_catalog.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';

/// Fetches a JSON object from PokéAPI using a relative endpoint [path]
/// (for example `/move?limit=1000` or `/item/potion`).
typedef ReferenceJsonFetcher = Future<Map<String, dynamic>> Function(
  String path,
);

/// Drift-first repository for Moves, Items, and Abilities reference data.
class ReferenceDexRepository(
  final AppDatabase _db,
  final ReferenceJsonFetcher _fetchJson, {
  MachineTranslationBackend? machineTranslation,
}) {
  final MachineTranslationBackend? _machineTranslation = machineTranslation;

  static const String moveDetailCategory = 'move_detail';
  static const String itemDetailCategory = 'item_detail';

  static final RegExp _trailingResourceIdPattern = RegExp(r'/(\d+)/?$');
  static final RegExp _whitespacePattern = RegExp(r'\s+');

  static String _listPathFor(ReferenceDexCategory category) {
    return switch (category) {
      ReferenceDexCategory.moves => '/move?limit=1000',
      ReferenceDexCategory.items => '/item?limit=2500',
      ReferenceDexCategory.abilities => '/ability?limit=500',
    };
  }

  /// Returns the cached index list for [category] when fresh, otherwise fetches
  /// it from PokéAPI, persists it in Drift, and falls back to stale cache rows
  /// if offline or the request fails.
  Future<List<ReferenceListItem>> getList(
    ReferenceDexCategory category,
  ) async {
    final cachedRows = await _db.listReferenceEntries(category.dbKey);
    if (cachedRows.isNotEmpty && _db.isFresh(cachedRows.first.cachedAt)) {
      return _mergeSpecialMovesIfNeeded(
        category,
        _mapCachedListRows(cachedRows),
      );
    }

    try {
      final json = await _fetchJson(_listPathFor(category));
      final items = _mergeSpecialMovesIfNeeded(
        category,
        _parseListPayload(json),
      );
      if (items.isNotEmpty) {
        await _db.upsertReferenceEntries(
          items
              .map(
                (item) => (
                  category: category.dbKey,
                  slug: item.slug,
                  name: item.displayName,
                  payloadJson: jsonEncode({
                    'slug': item.slug,
                    'name': item.displayName,
                    if (item.subtitle != null) 'subtitle': item.subtitle,
                    if (item.spriteUrl != null) 'spriteUrl': item.spriteUrl,
                  }),
                ),
              )
              .toList(),
        );
      }
      return items;
    } on Object {
      if (cachedRows.isNotEmpty) {
        return _mergeSpecialMovesIfNeeded(
          category,
          _mapCachedListRows(cachedRows),
        );
      }
      rethrow;
    }
  }

  static List<ReferenceListItem> _mergeSpecialMovesIfNeeded(
    ReferenceDexCategory category,
    List<ReferenceListItem> items,
  ) {
    if (category != ReferenceDexCategory.moves) return items;

    final bySlug = <String, ReferenceListItem>{
      for (final item in items) item.slug.trim().toLowerCase(): item,
    };
    var addedAny = false;
    for (final move in allGMaxMoves) {
      if (!bySlug.containsKey(move.slug)) {
        bySlug[move.slug] = ReferenceListItem(
          slug: move.slug,
          displayName: move.nameEn,
        );
        addedAny = true;
      }
    }
    if (!addedAny) return items;

    final merged = bySlug.values.toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return merged;
  }

  /// Returns the detailed move payload for [slug] using Drift-first caching
  /// with stale offline fallback.
  Future<ReferenceMoveDetail> getMoveDetail(
    String slug, {
    String targetLang = 'en',
  }) async {
    final normalizedSlug = slug.trim().toLowerCase();
    final gMaxMove = gMaxMoveBySlug(normalizedSlug);
    if (gMaxMove != null) {
      return toReferenceMoveDetail(gMaxMove, targetLang: targetLang);
    }

    final signatureZMove = signatureZMoveBySlug(normalizedSlug);
    final cached = await _db.getReferenceEntry(
      category: moveDetailCategory,
      slug: normalizedSlug,
    );

    if (cached != null && _db.isFresh(cached.cachedAt)) {
      return _localizeMoveDetail(
        _decodeJsonMap(cached.payloadJson),
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
        signatureZMove: signatureZMove,
      );
    }

    try {
      final json = await _fetchJson('/move/$normalizedSlug');
      final baseDetail = parseMoveDetailPayload(
        json,
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
      );
      await _db.upsertReferenceEntry(
        category: moveDetailCategory,
        slug: normalizedSlug,
        name: baseDetail.name,
        payloadJson: jsonEncode(json),
      );
      return await _localizeMoveDetail(
        json,
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
        signatureZMove: signatureZMove,
      );
    } on Object {
      if (cached != null) {
        return _localizeMoveDetail(
          _decodeJsonMap(cached.payloadJson),
          fallbackSlug: normalizedSlug,
          targetLang: targetLang,
          signatureZMove: signatureZMove,
        );
      }
      rethrow;
    }
  }

  /// Returns the detailed item payload for [slug] using Drift-first caching
  /// with stale offline fallback.
  Future<ReferenceItemDetail> getItemDetail(
    String slug, {
    String targetLang = 'en',
  }) async {
    final normalizedSlug = slug.trim().toLowerCase();
    final cached = await _db.getReferenceEntry(
      category: itemDetailCategory,
      slug: normalizedSlug,
    );

    if (cached != null && _db.isFresh(cached.cachedAt)) {
      return _localizeItemDetail(
        _decodeJsonMap(cached.payloadJson),
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
      );
    }

    try {
      final json = await _fetchJson('/item/$normalizedSlug');
      final baseDetail = parseItemDetailPayload(
        json,
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
      );
      await _db.upsertReferenceEntry(
        category: itemDetailCategory,
        slug: normalizedSlug,
        name: baseDetail.name,
        payloadJson: jsonEncode(json),
      );
      return await _localizeItemDetail(
        json,
        fallbackSlug: normalizedSlug,
        targetLang: targetLang,
      );
    } on Object {
      if (cached != null) {
        return _localizeItemDetail(
          _decodeJsonMap(cached.payloadJson),
          fallbackSlug: normalizedSlug,
          targetLang: targetLang,
        );
      }
      rethrow;
    }
  }

  Future<String?> _translateIfNeeded(
    String? text, {
    required bool isOfficial,
    required String targetLang,
  }) async {
    final mt = _machineTranslation;
    if (mt == null ||
        isOfficial ||
        targetLang == 'en' ||
        text == null ||
        text.trim().isEmpty) {
      return text;
    }
    final translated = await mt.translate(
      text: text,
      fromLang: 'en',
      toLang: targetLang,
    );
    return (translated != null && translated.trim().isNotEmpty)
        ? translated.trim()
        : text;
  }

  Future<ReferenceMoveDetail> _localizeMoveDetail(
    Map<String, dynamic> json, {
    required String fallbackSlug,
    required String targetLang,
    SpecialMoveDefinition? signatureZMove,
  }) async {
    final parsed = parseMoveDetailPayload(
      json,
      fallbackSlug: fallbackSlug,
      targetLang: targetLang,
    );
    final learnedByPokemon =
        signatureZMove != null && parsed.learnedByPokemon.isEmpty
        ? signatureZMove.pokemon
        : parsed.learnedByPokemon;

    final detail = ReferenceMoveDetail(
      slug: parsed.slug,
      name: parsed.name,
      type: parsed.type,
      damageClass: parsed.damageClass,
      power: parsed.power,
      accuracy: parsed.accuracy,
      pp: parsed.pp,
      priority: parsed.priority,
      effect: parsed.effect,
      shortEffect: parsed.shortEffect,
      learnedByPokemon: learnedByPokemon,
    );

    if (targetLang == 'en') return detail;
    if (_machineTranslation == null && signatureZMove == null) return detail;

    final names = _extractMapList(json['names']);
    final hasOfficialName = PokeApiLocalizedText.hasEntry(
      names,
      targetLang,
      'name',
    );
    final effectEntries = _extractMapList(json['effect_entries']);
    final usedFlavorFallback =
        !_hasEffectEntryForLang(effectEntries, targetLang, 'short_effect') &&
        !_hasEffectEntryForLang(effectEntries, 'en', 'short_effect') &&
        !_hasEffectEntryForLang(effectEntries, targetLang, 'effect') &&
        !_hasEffectEntryForLang(effectEntries, 'en', 'effect');
    final flavorEntries = _extractMapList(json['flavor_text_entries']);
    final hasOfficialFlavor =
        usedFlavorFallback &&
        PokeApiLocalizedText.hasEntry(flavorEntries, targetLang, 'flavor_text');

    final shortOfficial = usedFlavorFallback
        ? hasOfficialFlavor
        : _hasEffectEntryForLang(effectEntries, targetLang, 'short_effect');
    final effectOfficial = usedFlavorFallback
        ? hasOfficialFlavor
        : _hasEffectEntryForLang(effectEntries, targetLang, 'effect');

    if (signatureZMove != null) {
      return ReferenceMoveDetail(
        slug: detail.slug,
        name: hasOfficialName
            ? detail.name
            : signatureZMove.localizedName(targetLang),
        type: detail.type,
        damageClass: detail.damageClass,
        power: detail.power,
        accuracy: detail.accuracy,
        pp: detail.pp,
        priority: detail.priority,
        effect: effectOfficial
            ? detail.effect
            : signatureZMove.localizedEffect(targetLang),
        shortEffect: shortOfficial
            ? detail.shortEffect
            : signatureZMove.localizedShortEffect(targetLang),
        learnedByPokemon: learnedByPokemon,
      );
    }

    final nameFuture = _translateIfNeeded(
      detail.name,
      isOfficial: hasOfficialName,
      targetLang: targetLang,
    );

    String? shortEffect;
    String? effect;
    if (detail.shortEffect != null &&
        detail.shortEffect == detail.effect &&
        !shortOfficial &&
        !effectOfficial) {
      final results = await Future.wait([
        nameFuture,
        _translateIfNeeded(
          detail.shortEffect,
          isOfficial: false,
          targetLang: targetLang,
        ),
      ]);
      shortEffect = results[1];
      effect = results[1];
      return ReferenceMoveDetail(
        slug: detail.slug,
        name: results[0] ?? detail.name,
        type: detail.type,
        damageClass: detail.damageClass,
        power: detail.power,
        accuracy: detail.accuracy,
        pp: detail.pp,
        priority: detail.priority,
        effect: effect,
        shortEffect: shortEffect,
        learnedByPokemon: detail.learnedByPokemon,
      );
    }

    final results = await Future.wait([
      nameFuture,
      _translateIfNeeded(
        detail.shortEffect,
        isOfficial: shortOfficial,
        targetLang: targetLang,
      ),
      _translateIfNeeded(
        detail.effect,
        isOfficial: effectOfficial,
        targetLang: targetLang,
      ),
    ]);
    return ReferenceMoveDetail(
      slug: detail.slug,
      name: results[0] ?? detail.name,
      type: detail.type,
      damageClass: detail.damageClass,
      power: detail.power,
      accuracy: detail.accuracy,
      pp: detail.pp,
      priority: detail.priority,
      effect: results[2],
      shortEffect: results[1],
      learnedByPokemon: detail.learnedByPokemon,
    );
  }

  Future<ReferenceItemDetail> _localizeItemDetail(
    Map<String, dynamic> json, {
    required String fallbackSlug,
    required String targetLang,
  }) async {
    final detail = parseItemDetailPayload(
      json,
      fallbackSlug: fallbackSlug,
      targetLang: targetLang,
    );
    if (_machineTranslation == null || targetLang == 'en') return detail;

    final names = _extractMapList(json['names']);
    final hasOfficialName = PokeApiLocalizedText.hasEntry(
      names,
      targetLang,
      'name',
    );
    final effectEntries = _extractMapList(json['effect_entries']);
    final usedFlavorFallback =
        !_hasEffectEntryForLang(effectEntries, targetLang, 'short_effect') &&
        !_hasEffectEntryForLang(effectEntries, 'en', 'short_effect') &&
        !_hasEffectEntryForLang(effectEntries, targetLang, 'effect') &&
        !_hasEffectEntryForLang(effectEntries, 'en', 'effect');
    final flavorEntries = _extractMapList(json['flavor_text_entries']);
    final hasOfficialFlavor =
        usedFlavorFallback &&
        PokeApiLocalizedText.hasEntry(flavorEntries, targetLang, 'flavor_text');

    final shortOfficial = usedFlavorFallback
        ? hasOfficialFlavor
        : _hasEffectEntryForLang(effectEntries, targetLang, 'short_effect');
    final effectOfficial = usedFlavorFallback
        ? hasOfficialFlavor
        : _hasEffectEntryForLang(effectEntries, targetLang, 'effect');

    final nameFuture = _translateIfNeeded(
      detail.name,
      isOfficial: hasOfficialName,
      targetLang: targetLang,
    );
    final categoryFuture = _translateIfNeeded(
      detail.category,
      isOfficial: false,
      targetLang: targetLang,
    );

    if (detail.shortEffect != null &&
        detail.shortEffect == detail.effect &&
        !shortOfficial &&
        !effectOfficial) {
      final results = await Future.wait([
        nameFuture,
        categoryFuture,
        _translateIfNeeded(
          detail.shortEffect,
          isOfficial: false,
          targetLang: targetLang,
        ),
      ]);
      return ReferenceItemDetail(
        slug: detail.slug,
        name: results[0] ?? detail.name,
        spriteUrl: detail.spriteUrl,
        category: results[1],
        cost: detail.cost,
        effect: results[2],
        shortEffect: results[2],
        heldByPokemon: detail.heldByPokemon,
      );
    }

    final results = await Future.wait([
      nameFuture,
      categoryFuture,
      _translateIfNeeded(
        detail.shortEffect,
        isOfficial: shortOfficial,
        targetLang: targetLang,
      ),
      _translateIfNeeded(
        detail.effect,
        isOfficial: effectOfficial,
        targetLang: targetLang,
      ),
    ]);
    return ReferenceItemDetail(
      slug: detail.slug,
      name: results[0] ?? detail.name,
      spriteUrl: detail.spriteUrl,
      category: results[1],
      cost: detail.cost,
      effect: results[3],
      shortEffect: results[2],
      heldByPokemon: detail.heldByPokemon,
    );
  }

  static bool _hasEffectEntryForLang(
    List<Map<String, dynamic>> entries,
    String lang,
    String key,
  ) {
    for (final entry in entries) {
      final language = entry['language'];
      final langName = language is Map<Object?, Object?>
          ? language['name'] as String?
          : null;
      if (langName != lang) continue;
      final text = entry[key] as String?;
      if (text != null && text.trim().isNotEmpty) return true;
    }
    return false;
  }

  /// Pure parser for a PokéAPI `/move/{slug}` response body.
  static ReferenceMoveDetail parseMoveDetailPayload(
    Map<String, dynamic> json, {
    String fallbackSlug = '',
    String targetLang = 'en',
  }) {
    final summary = parseMoveDetailJson(json, targetLang: targetLang);
    final rawSlug = summary.slug.isNotEmpty
        ? summary.slug.trim().toLowerCase()
        : fallbackSlug.trim().toLowerCase();
    final name = summary.name.isNotEmpty
        ? summary.name
        : formatReferenceSlug(rawSlug);
    final priority = (json['priority'] as num?)?.toInt() ?? 0;

    final effectEntries = _extractMapList(json['effect_entries']);
    final effectChance = json['effect_chance'];

    var shortEffect = _normalizeEffectText(
      _pickEffectText(effectEntries, targetLang, key: 'short_effect'),
      effectChance,
    );
    var effect = _normalizeEffectText(
      _pickEffectText(effectEntries, targetLang, key: 'effect'),
      effectChance,
    );

    if (shortEffect == null && effect == null) {
      final flavorEntries = _extractMapList(json['flavor_text_entries']);
      final flavorText = _normalizeEffectText(
        PokeApiLocalizedText.pickFlavorText(flavorEntries, targetLang),
        effectChance,
      );
      shortEffect = flavorText;
      effect = flavorText;
    }

    final learnedByPokemon = _parsePokemonRefList(json['learned_by_pokemon']);

    return ReferenceMoveDetail(
      slug: rawSlug,
      name: name,
      type: summary.type,
      damageClass: summary.damageClass,
      power: summary.power,
      accuracy: summary.accuracy,
      pp: summary.pp,
      priority: priority,
      effect: effect,
      shortEffect: shortEffect,
      learnedByPokemon: learnedByPokemon,
    );
  }

  /// Pure parser for a PokéAPI `/item/{slug}` response body.
  static ReferenceItemDetail parseItemDetailPayload(
    Map<String, dynamic> json, {
    String fallbackSlug = '',
    String targetLang = 'en',
  }) {
    final apiName = (json['name'] as String? ?? '').trim().toLowerCase();
    final slug = apiName.isNotEmpty
        ? apiName
        : fallbackSlug.trim().toLowerCase();
    final formattedFallback = formatReferenceSlug(slug);

    final names = _extractMapList(json['names']);
    final name =
        PokeApiLocalizedText.pickName(
          names,
          targetLang,
          fallback: formattedFallback,
        ) ??
        formattedFallback;

    final sprites = json['sprites'];
    final rawSpriteUrl = sprites is Map<Object?, Object?>
        ? (sprites['default'] as String?)?.trim()
        : null;
    final spriteUrl = (rawSpriteUrl != null && rawSpriteUrl.isNotEmpty)
        ? rawSpriteUrl
        : null;

    final categoryMap = json['category'];
    final rawCategory = categoryMap is Map<Object?, Object?>
        ? (categoryMap['name'] as String?)?.trim()
        : null;
    final category = (rawCategory != null && rawCategory.isNotEmpty)
        ? formatReferenceSlug(rawCategory)
        : null;

    final cost = (json['cost'] as num?)?.toInt() ?? 0;

    final effectEntries = _extractMapList(json['effect_entries']);
    var shortEffect = _normalizeEffectText(
      _pickEffectText(effectEntries, targetLang, key: 'short_effect'),
      null,
    );
    var effect = _normalizeEffectText(
      _pickEffectText(effectEntries, targetLang, key: 'effect'),
      null,
    );

    if (shortEffect == null && effect == null) {
      final flavorEntries = _extractMapList(json['flavor_text_entries']);
      final flavorText = _normalizeEffectText(
        PokeApiLocalizedText.pickFlavorText(flavorEntries, targetLang),
        null,
      );
      shortEffect = flavorText;
      effect = flavorText;
    }

    final heldByPokemon = _parseHeldByPokemonList(json['held_by_pokemon']);

    return ReferenceItemDetail(
      slug: slug,
      name: name,
      spriteUrl: spriteUrl,
      category: category,
      cost: cost,
      effect: effect,
      shortEffect: shortEffect,
      heldByPokemon: heldByPokemon,
    );
  }

  static List<ReferenceListItem> _mapCachedListRows(
    List<CachedReferenceEntry> rows,
  ) {
    final items = rows.map((row) {
      final payload = _decodeJsonMap(row.payloadJson);
      final subtitle = payload['subtitle'] as String?;
      final spriteUrl = payload['spriteUrl'] as String?;
      return ReferenceListItem(
        slug: row.slug,
        displayName: row.name.isNotEmpty
            ? row.name
            : formatReferenceSlug(row.slug),
        subtitle: (subtitle != null && subtitle.isNotEmpty) ? subtitle : null,
        spriteUrl: (spriteUrl != null && spriteUrl.isNotEmpty)
            ? spriteUrl
            : null,
      );
    }).toList()..sort((a, b) => a.displayName.compareTo(b.displayName));
    return items;
  }

  static List<ReferenceListItem> _parseListPayload(Map<String, dynamic> json) {
    final rawResults = json['results'];
    if (rawResults is! List<dynamic>) return const [];

    final seenSlugs = <String>{};
    final items = <ReferenceListItem>[];

    for (final raw in rawResults) {
      if (raw is! Map<Object?, Object?>) continue;
      final slug = (raw['name'] as String? ?? '').trim().toLowerCase();
      if (slug.isEmpty || !seenSlugs.add(slug)) continue;
      items.add(
        ReferenceListItem(
          slug: slug,
          displayName: formatReferenceSlug(slug),
        ),
      );
    }

    items.sort((a, b) => a.displayName.compareTo(b.displayName));
    return items;
  }

  static List<ReferencePokemonRef> _parsePokemonRefList(Object? rawList) {
    if (rawList is! List<dynamic>) return const [];
    final seenIds = <int>{};
    final refs = <ReferencePokemonRef>[];

    for (final raw in rawList) {
      if (raw is! Map<Object?, Object?>) continue;
      final ref = _extractPokemonRef(raw);
      if (ref == null || !seenIds.add(ref.id)) continue;
      refs.add(ref);
    }

    refs.sort((a, b) => a.id.compareTo(b.id));
    return refs;
  }

  static List<ReferencePokemonRef> _parseHeldByPokemonList(Object? rawList) {
    if (rawList is! List<dynamic>) return const [];
    final seenIds = <int>{};
    final refs = <ReferencePokemonRef>[];

    for (final raw in rawList) {
      if (raw is! Map<Object?, Object?>) continue;
      final pokemonMap = raw['pokemon'];
      final target = pokemonMap is Map<Object?, Object?> ? pokemonMap : raw;
      final ref = _extractPokemonRef(target);
      if (ref == null || !seenIds.add(ref.id)) continue;
      refs.add(ref);
    }

    refs.sort((a, b) => a.id.compareTo(b.id));
    return refs;
  }

  static ReferencePokemonRef? _extractPokemonRef(Map<Object?, Object?> map) {
    final url = map['url'];
    if (url is! String) return null;
    final match = _trailingResourceIdPattern.firstMatch(url.trim());
    if (match == null) return null;
    final id = int.tryParse(match.group(1)!);
    if (id == null || id <= 0) return null;
    final slug = (map['name'] as String? ?? '').trim().toLowerCase();
    return ReferencePokemonRef(id: id, slug: slug);
  }

  static Map<String, dynamic> _decodeJsonMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map<Object?, Object?>) {
        return Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      return const {};
    }
    return const {};
  }

  static List<Map<String, dynamic>> _extractMapList(Object? raw) {
    if (raw is! List<dynamic>) return const [];
    final result = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        result.add(item);
      } else if (item is Map<Object?, Object?>) {
        result.add(Map<String, dynamic>.from(item));
      }
    }
    return result;
  }

  static String? _pickEffectText(
    List<Map<String, dynamic>> entries,
    String targetLang, {
    required String key,
  }) {
    if (entries.isEmpty) return null;

    String? findForLang(String lang) {
      for (final entry in entries) {
        final language = entry['language'];
        final langName = language is Map<Object?, Object?>
            ? language['name'] as String?
            : null;
        if (langName != lang) continue;
        final text = entry[key] as String?;
        if (text != null && text.trim().isNotEmpty) return text;
      }
      return null;
    }

    final preferred = findForLang(targetLang);
    if (preferred != null) return preferred;

    final english = findForLang('en');
    if (english != null) return english;

    for (final entry in entries) {
      final text = entry[key] as String?;
      if (text != null && text.trim().isNotEmpty) return text;
    }
    return null;
  }

  static String? _normalizeEffectText(String? raw, Object? effectChance) {
    if (raw == null) return null;
    var text = raw
        .replaceAll('\n', ' ')
        .replaceAll('\f', ' ')
        .replaceAll('\r', ' ')
        .replaceAll(_whitespacePattern, ' ')
        .trim();
    if (text.isEmpty) return null;
    if (effectChance != null) {
      text = text.replaceAll(r'$effect_chance', effectChance.toString());
    }
    return text;
  }
}
