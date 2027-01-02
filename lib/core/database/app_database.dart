import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_drift/sentry_drift.dart';

part 'app_database.g.dart';

class CachedPokemonEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get typesJson => text()();
  TextColumn get spriteUrl => text().nullable()();
  TextColumn get detailJson => text().nullable()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PokemonNameIndex extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get localizedName => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedRegionalPokedexEntries extends Table {
  TextColumn get regionName => text()();
  TextColumn get entriesJson => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {regionName};
}

class CachedReferenceEntries extends Table {
  TextColumn get category => text()();
  TextColumn get slug => text()();
  TextColumn get name => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {category, slug};
}

class CachedTranslations extends Table {
  TextColumn get fromLang => text()();
  TextColumn get toLang => text()();
  TextColumn get sourceText => text()();
  TextColumn get translatedText => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {fromLang, toLang, sourceText};
}

@DriftDatabase(
  tables: [
    CachedPokemonEntries,
    PokemonNameIndex,
    CachedRegionalPokedexEntries,
    CachedReferenceEntries,
    CachedTranslations,
  ],
)
class AppDatabase([QueryExecutor? executor]) extends _$AppDatabase {
  this : super(executor ?? _openConnection());

  // Schema version and migration updated to v6 (adds CachedTranslations).
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(pokemonNameIndex);
      }
      if (from < 3) {
        await migrator.createTable(cachedRegionalPokedexEntries);
      }
      if (from < 4) {
        // Add localizedName column with default empty string.
        await migrator.addColumn(
          pokemonNameIndex,
          pokemonNameIndex.localizedName,
        );
      }
      if (from < 5) {
        await migrator.createTable(cachedReferenceEntries);
      }
      if (from < 6) {
        await migrator.createTable(cachedTranslations);
      }
    },
  );

  static const Duration cacheTtl = Duration(days: 7);

  Future<void> upsertSummary({
    required int id,
    required String name,
    required List<String> types,
    String? spriteUrl,
  }) async {
    final existing = await (select(
      cachedPokemonEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();

    await into(cachedPokemonEntries).insertOnConflictUpdate(
      CachedPokemonEntriesCompanion(
        id: Value(id),
        name: Value(name),
        typesJson: Value(jsonEncode(types)),
        spriteUrl: Value(spriteUrl),
        detailJson: Value(existing?.detailJson),
        cachedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> upsertDetail({
    required int id,
    required String detailJson,
  }) async {
    final existing = await (select(
      cachedPokemonEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();

    await into(cachedPokemonEntries).insertOnConflictUpdate(
      CachedPokemonEntriesCompanion(
        id: Value(id),
        name: Value(existing?.name ?? ''),
        typesJson: Value(existing?.typesJson ?? '[]'),
        spriteUrl: Value(existing?.spriteUrl),
        detailJson: Value(detailJson),
        cachedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<CachedPokemonEntry?> getEntry(int id) {
    return (select(
      cachedPokemonEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<CachedPokemonEntry>> getEntriesByIds(List<int> ids) {
    if (ids.isEmpty) return Future.syncValue([]);
    return (select(cachedPokemonEntries)..where((t) => t.id.isIn(ids))).get();
  }

  Future<List<CachedPokemonEntry>> getCachedEntriesPage({
    required int offset,
    required int limit,
  }) {
    return (select(cachedPokemonEntries)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(limit, offset: offset))
        .get();
  }

  Future<int> countCachedEntries() async {
    final countExp = cachedPokemonEntries.id.count();
    final query = selectOnly(cachedPokemonEntries)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Counts Pokémon entries that have a cached full detail JSON payload.
  Future<int> countCachedDetails() async {
    final countExp = cachedPokemonEntries.id.count();
    final query = selectOnly(cachedPokemonEntries)
      ..addColumns([countExp])
      ..where(cachedPokemonEntries.detailJson.isNotNull());
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Returns IDs of Pokémon entries that already have a cached detail payload.
  Future<Set<int>> getCachedDetailIds() async {
    final rows = await (select(
      cachedPokemonEntries,
    )..where((t) => t.detailJson.isNotNull())).get();
    return rows.map((row) => row.id).toSet();
  }

  /// Batch-upserts summary rows while preserving any existing `detailJson`.
  Future<void> upsertSummaries(
    List<({int id, String name, List<String> types, String? spriteUrl})>
    entries,
  ) async {
    if (entries.isEmpty) return;
    final now = DateTime.now();
    await transaction(() async {
      final ids = entries.map((e) => e.id).toList();
      final existingRows = await getEntriesByIds(ids);
      final detailById = {
        for (final row in existingRows)
          if (row.detailJson != null) row.id: row.detailJson,
      };
      await batch((batch) {
        batch.insertAllOnConflictUpdate(
          cachedPokemonEntries,
          entries
              .map(
                (entry) => CachedPokemonEntriesCompanion(
                  id: Value(entry.id),
                  name: Value(entry.name),
                  typesJson: Value(jsonEncode(entry.types)),
                  spriteUrl: Value(entry.spriteUrl),
                  detailJson: Value(detailById[entry.id]),
                  cachedAt: Value(now),
                ),
              )
              .toList(),
        );
      });
    });
  }

  /// Clears all cached Pokémon entries (summaries and details).
  Future<void> clearCachedPokemonEntries() {
    return delete(cachedPokemonEntries).go();
  }

  /// Upserts a single reference-dex entry (`moves`, `items`, `abilities`).
  Future<void> upsertReferenceEntry({
    required String category,
    required String slug,
    required String name,
    required String payloadJson,
  }) {
    return into(cachedReferenceEntries).insertOnConflictUpdate(
      CachedReferenceEntriesCompanion(
        category: Value(category),
        slug: Value(slug),
        name: Value(name),
        payloadJson: Value(payloadJson),
        cachedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Batch-upserts reference-dex entries inside a single transaction.
  Future<void> upsertReferenceEntries(
    List<({String category, String slug, String name, String payloadJson})>
    entries,
  ) async {
    if (entries.isEmpty) return;
    final now = DateTime.now();
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        cachedReferenceEntries,
        entries
            .map(
              (entry) => CachedReferenceEntriesCompanion(
                category: Value(entry.category),
                slug: Value(entry.slug),
                name: Value(entry.name),
                payloadJson: Value(entry.payloadJson),
                cachedAt: Value(now),
              ),
            )
            .toList(),
      );
    });
  }

  Future<CachedReferenceEntry?> getReferenceEntry({
    required String category,
    required String slug,
  }) {
    return (select(cachedReferenceEntries)
          ..where((t) => t.category.equals(category) & t.slug.equals(slug)))
        .getSingleOrNull();
  }

  Future<List<CachedReferenceEntry>> listReferenceEntries(String category) {
    return (select(cachedReferenceEntries)
          ..where((t) => t.category.equals(category))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<List<CachedReferenceEntry>> searchReferenceEntries({
    required String category,
    required String query,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return listReferenceEntries(category);
    return (select(cachedReferenceEntries)
          ..where(
            (t) =>
                t.category.equals(category) &
                (t.name.lower().like('%$normalized%') |
                    t.slug.lower().like('%$normalized%')),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<int> countReferenceEntries(String category) async {
    final countExp = cachedReferenceEntries.slug.count();
    final query = selectOnly(cachedReferenceEntries)
      ..addColumns([countExp])
      ..where(cachedReferenceEntries.category.equals(category));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<CachedPokemonEntry>> searchCachedEntriesByName(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return Future.syncValue([]);

    return (select(
      cachedPokemonEntries,
    )..where((t) => t.name.lower().like('%$normalized%'))).get();
  }

  Future<List<int>> getAllCachedEntryIds() async {
    final rows = await select(cachedPokemonEntries).get();
    final ids = rows.map((row) => row.id).toList()..sort();
    return ids;
  }

  Future<void> replaceNameIndex(
    List<({int id, String name, String localizedName})> entries,
  ) async {
    await transaction(() async {
      await delete(pokemonNameIndex).go();
      if (entries.isEmpty) return;

      await batch((batch) {
        batch.insertAll(
          pokemonNameIndex,
          entries
              .map(
                (entry) => PokemonNameIndexCompanion.insert(
                  id: Value(entry.id),
                  name: entry.name,
                  localizedName: Value(entry.localizedName),
                ),
              )
              .toList(),
        );
      });
    });
  }

  Future<void> upsertNameIndexEntries(
    List<({int id, String name, String localizedName})> entries,
  ) async {
    if (entries.isEmpty) return;
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        pokemonNameIndex,
        entries
            .map(
              (entry) => PokemonNameIndexCompanion.insert(
                id: Value(entry.id),
                name: entry.name,
                localizedName: Value(entry.localizedName),
              ),
            )
            .toList(),
      );
    });
  }

  Future<int> countNameIndex() async {
    final countExp = pokemonNameIndex.id.count();
    final query = selectOnly(pokemonNameIndex)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<PokemonNameIndexData>> searchIdsByName(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return Future.syncValue([]);

    return (select(
          pokemonNameIndex,
        )..where(
          (t) =>
              t.name.lower().like('%$normalized%') |
              t.localizedName.lower().like('%$normalized%'),
        ))
        .get();
  }

  Future<List<PokemonNameIndexData>> getAllIndexedRefs() {
    return select(pokemonNameIndex).get();
  }

  bool isFresh(DateTime cachedAt) {
    return DateTime.now().difference(cachedAt) < cacheTtl;
  }

  Future<void> upsertRegionalPokedex({
    required String regionName,
    required String entriesJson,
  }) {
    return into(cachedRegionalPokedexEntries).insertOnConflictUpdate(
      CachedRegionalPokedexEntriesCompanion(
        regionName: Value(regionName),
        entriesJson: Value(entriesJson),
        cachedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<CachedRegionalPokedexEntry?> getRegionalPokedex(String regionName) {
    return (select(
      cachedRegionalPokedexEntries,
    )..where((t) => t.regionName.equals(regionName))).getSingleOrNull();
  }

  Future<String?> getTranslation({
    required String fromLang,
    required String toLang,
    required String sourceText,
  }) async {
    final row =
        await (select(cachedTranslations)..where(
              (t) =>
                  t.fromLang.equals(fromLang) &
                  t.toLang.equals(toLang) &
                  t.sourceText.equals(sourceText),
            ))
            .getSingleOrNull();
    return row?.translatedText;
  }

  Future<void> upsertTranslation({
    required String fromLang,
    required String toLang,
    required String sourceText,
    required String translatedText,
  }) {
    return into(cachedTranslations).insertOnConflictUpdate(
      CachedTranslationsCompanion(
        fromLang: Value(fromLang),
        toLang: Value(toLang),
        sourceText: Value(sourceText),
        translatedText: Value(translatedText),
        cachedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<Map<String, String>> listTranslationsForPair({
    required String fromLang,
    required String toLang,
  }) async {
    final rows =
        await (select(cachedTranslations)..where(
              (t) => t.fromLang.equals(fromLang) & t.toLang.equals(toLang),
            ))
            .get();
    return {for (final row in rows) row.sourceText: row.translatedText};
  }

  static QueryExecutor _openConnection() {
    final executor = driftDatabase(
      name: 'pokedex_cache',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
    return executor.interceptWith(
      SentryQueryInterceptor(databaseName: 'pokedex_cache'),
    );
  }
}
