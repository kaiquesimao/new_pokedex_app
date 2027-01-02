import 'package:pokedex_app/core/database/app_database.dart';
import 'package:translator/translator.dart';

abstract interface class MachineTranslationBackend {
  Future<String?> translate({
    required String text,
    required String fromLang,
    required String toLang,
  });

  /// Returns a synchronously available in-memory cached translation, or `null`
  /// when not yet loaded into RAM.
  String? getCachedSync({
    required String text,
    required String fromLang,
    required String toLang,
  });

  /// Bulk-seeds the in-memory L1 cache for a language pair (e.g. from Drift).
  void seedRamCache({
    required String fromLang,
    required String toLang,
    required Map<String, String> entries,
  });

  void clearCache();
}

typedef TranslateFn = Future<String> Function(
  String text,
  String fromLang,
  String toLang,
);

String _translatorLang(String pokeApiCode) {
  return switch (pokeApiCode) {
    'pt-br' => 'pt',
    _ => pokeApiCode,
  };
}

Future<String> _defaultTranslate(
  String text,
  String fromLang,
  String toLang,
) async {
  final translation = await GoogleTranslator().translate(
    text,
    from: _translatorLang(fromLang),
    to: _translatorLang(toLang),
  );
  return translation.text;
}

class InMemoryMachineTranslationBackend implements MachineTranslationBackend {
  new({TranslateFn? translateFn})
    : _translateFn = translateFn ?? _defaultTranslate;

  final TranslateFn _translateFn;
  final Map<String, String> _cache = {};

  static String _ramKey(String fromLang, String toLang, String text) {
    return '$fromLang\x00$toLang\x00$text';
  }

  @override
  String? getCachedSync({
    required String text,
    required String fromLang,
    required String toLang,
  }) {
    if (text.isEmpty || fromLang == toLang) return text;
    return _cache[_ramKey(fromLang, toLang, text)];
  }

  @override
  void seedRamCache({
    required String fromLang,
    required String toLang,
    required Map<String, String> entries,
  }) {
    if (fromLang == toLang) return;
    for (final entry in entries.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      _cache.putIfAbsent(
        _ramKey(fromLang, toLang, entry.key),
        () => entry.value,
      );
    }
  }

  @override
  Future<String?> translate({
    required String text,
    required String fromLang,
    required String toLang,
  }) async {
    if (text.isEmpty) return text;
    if (fromLang == toLang) return text;

    final cacheKey = _ramKey(fromLang, toLang, text);
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    try {
      final translated = await _translateFn(text, fromLang, toLang);
      _cache[cacheKey] = translated;
      return translated;
    } on Object {
      return null;
    }
  }

  @override
  void clearCache() => _cache.clear();
}

/// Persistent two-tier translation backend: L1 RAM map + L2 Drift table.
class DriftMachineTranslationBackend implements MachineTranslationBackend {
  new(this._db, {TranslateFn? translateFn})
    : _translateFn = translateFn ?? _defaultTranslate;

  final AppDatabase _db;
  final TranslateFn _translateFn;
  final Map<String, String> _ramCache = {};

  static String _ramKey(String fromLang, String toLang, String text) {
    return '$fromLang\x00$toLang\x00$text';
  }

  @override
  String? getCachedSync({
    required String text,
    required String fromLang,
    required String toLang,
  }) {
    if (text.isEmpty || fromLang == toLang) return text;
    return _ramCache[_ramKey(fromLang, toLang, text)];
  }

  @override
  void seedRamCache({
    required String fromLang,
    required String toLang,
    required Map<String, String> entries,
  }) {
    if (fromLang == toLang) return;
    for (final entry in entries.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      _ramCache.putIfAbsent(
        _ramKey(fromLang, toLang, entry.key),
        () => entry.value,
      );
    }
  }

  @override
  Future<String?> translate({
    required String text,
    required String fromLang,
    required String toLang,
  }) async {
    if (text.isEmpty) return text;
    if (fromLang == toLang) return text;

    final key = _ramKey(fromLang, toLang, text);
    final ramHit = _ramCache[key];
    if (ramHit != null) return ramHit;

    try {
      final dbHit = await _db.getTranslation(
        fromLang: fromLang,
        toLang: toLang,
        sourceText: text,
      );
      if (dbHit != null) {
        _ramCache[key] = dbHit;
        return dbHit;
      }
    } on Object {
      // Fall through to live translation if cache lookup fails.
    }

    try {
      final translated = await _translateFn(text, fromLang, toLang);
      _ramCache[key] = translated;
      try {
        await _db.upsertTranslation(
          fromLang: fromLang,
          toLang: toLang,
          sourceText: text,
          translatedText: translated,
        );
      } on Object {
        // Keep RAM hit even if disk persistence fails.
      }
      return translated;
    } on Object {
      return null;
    }
  }

  @override
  void clearCache() => _ramCache.clear();
}
