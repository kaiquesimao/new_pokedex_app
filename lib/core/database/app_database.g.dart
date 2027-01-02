// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedPokemonEntriesTable extends CachedPokemonEntries
    with TableInfo<$CachedPokemonEntriesTable, CachedPokemonEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPokemonEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typesJsonMeta = const VerificationMeta(
    'typesJson',
  );
  @override
  late final GeneratedColumn<String> typesJson = GeneratedColumn<String>(
    'types_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailJsonMeta = const VerificationMeta(
    'detailJson',
  );
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
    'detail_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    typesJson,
    spriteUrl,
    detailJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_pokemon_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedPokemonEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('types_json')) {
      context.handle(
        _typesJsonMeta,
        typesJson.isAcceptableOrUnknown(data['types_json']!, _typesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_typesJsonMeta);
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('detail_json')) {
      context.handle(
        _detailJsonMeta,
        detailJson.isAcceptableOrUnknown(data['detail_json']!, _detailJsonMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedPokemonEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPokemonEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      typesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}types_json'],
      )!,
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      detailJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_json'],
      ),
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedPokemonEntriesTable createAlias(String alias) {
    return $CachedPokemonEntriesTable(attachedDatabase, alias);
  }
}

class CachedPokemonEntry extends DataClass
    implements Insertable<CachedPokemonEntry> {
  final int id;
  final String name;
  final String typesJson;
  final String? spriteUrl;
  final String? detailJson;
  final DateTime cachedAt;
  const CachedPokemonEntry({
    required this.id,
    required this.name,
    required this.typesJson,
    this.spriteUrl,
    this.detailJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['types_json'] = Variable<String>(typesJson);
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    if (!nullToAbsent || detailJson != null) {
      map['detail_json'] = Variable<String>(detailJson);
    }
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedPokemonEntriesCompanion toCompanion(bool nullToAbsent) {
    return CachedPokemonEntriesCompanion(
      id: Value(id),
      name: Value(name),
      typesJson: Value(typesJson),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      detailJson: detailJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedPokemonEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPokemonEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      typesJson: serializer.fromJson<String>(json['typesJson']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      detailJson: serializer.fromJson<String?>(json['detailJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'typesJson': serializer.toJson<String>(typesJson),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'detailJson': serializer.toJson<String?>(detailJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedPokemonEntry copyWith({
    int? id,
    String? name,
    String? typesJson,
    Value<String?> spriteUrl = const Value.absent(),
    Value<String?> detailJson = const Value.absent(),
    DateTime? cachedAt,
  }) => CachedPokemonEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    typesJson: typesJson ?? this.typesJson,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    detailJson: detailJson.present ? detailJson.value : this.detailJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedPokemonEntry copyWithCompanion(CachedPokemonEntriesCompanion data) {
    return CachedPokemonEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      typesJson: data.typesJson.present ? data.typesJson.value : this.typesJson,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      detailJson: data.detailJson.present
          ? data.detailJson.value
          : this.detailJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPokemonEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typesJson: $typesJson, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('detailJson: $detailJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, typesJson, spriteUrl, detailJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPokemonEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.typesJson == this.typesJson &&
          other.spriteUrl == this.spriteUrl &&
          other.detailJson == this.detailJson &&
          other.cachedAt == this.cachedAt);
}

class CachedPokemonEntriesCompanion
    extends UpdateCompanion<CachedPokemonEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> typesJson;
  final Value<String?> spriteUrl;
  final Value<String?> detailJson;
  final Value<DateTime> cachedAt;
  const CachedPokemonEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.typesJson = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
  });
  CachedPokemonEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String typesJson,
    this.spriteUrl = const Value.absent(),
    this.detailJson = const Value.absent(),
    required DateTime cachedAt,
  }) : name = Value(name),
       typesJson = Value(typesJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedPokemonEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? typesJson,
    Expression<String>? spriteUrl,
    Expression<String>? detailJson,
    Expression<DateTime>? cachedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (typesJson != null) 'types_json': typesJson,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (detailJson != null) 'detail_json': detailJson,
      if (cachedAt != null) 'cached_at': cachedAt,
    });
  }

  CachedPokemonEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? typesJson,
    Value<String?>? spriteUrl,
    Value<String?>? detailJson,
    Value<DateTime>? cachedAt,
  }) {
    return CachedPokemonEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      typesJson: typesJson ?? this.typesJson,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      detailJson: detailJson ?? this.detailJson,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (typesJson.present) {
      map['types_json'] = Variable<String>(typesJson.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedPokemonEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typesJson: $typesJson, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('detailJson: $detailJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }
}

class $PokemonNameIndexTable extends PokemonNameIndex
    with TableInfo<$PokemonNameIndexTable, PokemonNameIndexData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonNameIndexTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localizedNameMeta = const VerificationMeta(
    'localizedName',
  );
  @override
  late final GeneratedColumn<String> localizedName = GeneratedColumn<String>(
    'localized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, localizedName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_name_index';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonNameIndexData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('localized_name')) {
      context.handle(
        _localizedNameMeta,
        localizedName.isAcceptableOrUnknown(
          data['localized_name']!,
          _localizedNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonNameIndexData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonNameIndexData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      localizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}localized_name'],
      )!,
    );
  }

  @override
  $PokemonNameIndexTable createAlias(String alias) {
    return $PokemonNameIndexTable(attachedDatabase, alias);
  }
}

class PokemonNameIndexData extends DataClass
    implements Insertable<PokemonNameIndexData> {
  final int id;
  final String name;
  final String localizedName;
  const PokemonNameIndexData({
    required this.id,
    required this.name,
    required this.localizedName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['localized_name'] = Variable<String>(localizedName);
    return map;
  }

  PokemonNameIndexCompanion toCompanion(bool nullToAbsent) {
    return PokemonNameIndexCompanion(
      id: Value(id),
      name: Value(name),
      localizedName: Value(localizedName),
    );
  }

  factory PokemonNameIndexData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonNameIndexData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      localizedName: serializer.fromJson<String>(json['localizedName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'localizedName': serializer.toJson<String>(localizedName),
    };
  }

  PokemonNameIndexData copyWith({
    int? id,
    String? name,
    String? localizedName,
  }) => PokemonNameIndexData(
    id: id ?? this.id,
    name: name ?? this.name,
    localizedName: localizedName ?? this.localizedName,
  );
  PokemonNameIndexData copyWithCompanion(PokemonNameIndexCompanion data) {
    return PokemonNameIndexData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      localizedName: data.localizedName.present
          ? data.localizedName.value
          : this.localizedName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonNameIndexData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('localizedName: $localizedName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, localizedName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonNameIndexData &&
          other.id == this.id &&
          other.name == this.name &&
          other.localizedName == this.localizedName);
}

class PokemonNameIndexCompanion extends UpdateCompanion<PokemonNameIndexData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> localizedName;
  const PokemonNameIndexCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.localizedName = const Value.absent(),
  });
  PokemonNameIndexCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.localizedName = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PokemonNameIndexData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? localizedName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (localizedName != null) 'localized_name': localizedName,
    });
  }

  PokemonNameIndexCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? localizedName,
  }) {
    return PokemonNameIndexCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      localizedName: localizedName ?? this.localizedName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (localizedName.present) {
      map['localized_name'] = Variable<String>(localizedName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonNameIndexCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('localizedName: $localizedName')
          ..write(')'))
        .toString();
  }
}

class $CachedRegionalPokedexEntriesTable extends CachedRegionalPokedexEntries
    with
        TableInfo<
          $CachedRegionalPokedexEntriesTable,
          CachedRegionalPokedexEntry
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRegionalPokedexEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _regionNameMeta = const VerificationMeta(
    'regionName',
  );
  @override
  late final GeneratedColumn<String> regionName = GeneratedColumn<String>(
    'region_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entriesJsonMeta = const VerificationMeta(
    'entriesJson',
  );
  @override
  late final GeneratedColumn<String> entriesJson = GeneratedColumn<String>(
    'entries_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [regionName, entriesJson, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_regional_pokedex_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedRegionalPokedexEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('region_name')) {
      context.handle(
        _regionNameMeta,
        regionName.isAcceptableOrUnknown(data['region_name']!, _regionNameMeta),
      );
    } else if (isInserting) {
      context.missing(_regionNameMeta);
    }
    if (data.containsKey('entries_json')) {
      context.handle(
        _entriesJsonMeta,
        entriesJson.isAcceptableOrUnknown(
          data['entries_json']!,
          _entriesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entriesJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {regionName};
  @override
  CachedRegionalPokedexEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRegionalPokedexEntry(
      regionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_name'],
      )!,
      entriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entries_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedRegionalPokedexEntriesTable createAlias(String alias) {
    return $CachedRegionalPokedexEntriesTable(attachedDatabase, alias);
  }
}

class CachedRegionalPokedexEntry extends DataClass
    implements Insertable<CachedRegionalPokedexEntry> {
  final String regionName;
  final String entriesJson;
  final DateTime cachedAt;
  const CachedRegionalPokedexEntry({
    required this.regionName,
    required this.entriesJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['region_name'] = Variable<String>(regionName);
    map['entries_json'] = Variable<String>(entriesJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedRegionalPokedexEntriesCompanion toCompanion(bool nullToAbsent) {
    return CachedRegionalPokedexEntriesCompanion(
      regionName: Value(regionName),
      entriesJson: Value(entriesJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedRegionalPokedexEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRegionalPokedexEntry(
      regionName: serializer.fromJson<String>(json['regionName']),
      entriesJson: serializer.fromJson<String>(json['entriesJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'regionName': serializer.toJson<String>(regionName),
      'entriesJson': serializer.toJson<String>(entriesJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedRegionalPokedexEntry copyWith({
    String? regionName,
    String? entriesJson,
    DateTime? cachedAt,
  }) => CachedRegionalPokedexEntry(
    regionName: regionName ?? this.regionName,
    entriesJson: entriesJson ?? this.entriesJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedRegionalPokedexEntry copyWithCompanion(
    CachedRegionalPokedexEntriesCompanion data,
  ) {
    return CachedRegionalPokedexEntry(
      regionName: data.regionName.present
          ? data.regionName.value
          : this.regionName,
      entriesJson: data.entriesJson.present
          ? data.entriesJson.value
          : this.entriesJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRegionalPokedexEntry(')
          ..write('regionName: $regionName, ')
          ..write('entriesJson: $entriesJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(regionName, entriesJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRegionalPokedexEntry &&
          other.regionName == this.regionName &&
          other.entriesJson == this.entriesJson &&
          other.cachedAt == this.cachedAt);
}

class CachedRegionalPokedexEntriesCompanion
    extends UpdateCompanion<CachedRegionalPokedexEntry> {
  final Value<String> regionName;
  final Value<String> entriesJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedRegionalPokedexEntriesCompanion({
    this.regionName = const Value.absent(),
    this.entriesJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRegionalPokedexEntriesCompanion.insert({
    required String regionName,
    required String entriesJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : regionName = Value(regionName),
       entriesJson = Value(entriesJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedRegionalPokedexEntry> custom({
    Expression<String>? regionName,
    Expression<String>? entriesJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (regionName != null) 'region_name': regionName,
      if (entriesJson != null) 'entries_json': entriesJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRegionalPokedexEntriesCompanion copyWith({
    Value<String>? regionName,
    Value<String>? entriesJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedRegionalPokedexEntriesCompanion(
      regionName: regionName ?? this.regionName,
      entriesJson: entriesJson ?? this.entriesJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (regionName.present) {
      map['region_name'] = Variable<String>(regionName.value);
    }
    if (entriesJson.present) {
      map['entries_json'] = Variable<String>(entriesJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRegionalPokedexEntriesCompanion(')
          ..write('regionName: $regionName, ')
          ..write('entriesJson: $entriesJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedReferenceEntriesTable extends CachedReferenceEntries
    with TableInfo<$CachedReferenceEntriesTable, CachedReferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedReferenceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    category,
    slug,
    name,
    payloadJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_reference_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedReferenceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {category, slug};
  @override
  CachedReferenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedReferenceEntry(
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedReferenceEntriesTable createAlias(String alias) {
    return $CachedReferenceEntriesTable(attachedDatabase, alias);
  }
}

class CachedReferenceEntry extends DataClass
    implements Insertable<CachedReferenceEntry> {
  final String category;
  final String slug;
  final String name;
  final String payloadJson;
  final DateTime cachedAt;
  const CachedReferenceEntry({
    required this.category,
    required this.slug,
    required this.name,
    required this.payloadJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category'] = Variable<String>(category);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['payload_json'] = Variable<String>(payloadJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedReferenceEntriesCompanion toCompanion(bool nullToAbsent) {
    return CachedReferenceEntriesCompanion(
      category: Value(category),
      slug: Value(slug),
      name: Value(name),
      payloadJson: Value(payloadJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedReferenceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedReferenceEntry(
      category: serializer.fromJson<String>(json['category']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(category),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedReferenceEntry copyWith({
    String? category,
    String? slug,
    String? name,
    String? payloadJson,
    DateTime? cachedAt,
  }) => CachedReferenceEntry(
    category: category ?? this.category,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    payloadJson: payloadJson ?? this.payloadJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedReferenceEntry copyWithCompanion(CachedReferenceEntriesCompanion data) {
    return CachedReferenceEntry(
      category: data.category.present ? data.category.value : this.category,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedReferenceEntry(')
          ..write('category: $category, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(category, slug, name, payloadJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedReferenceEntry &&
          other.category == this.category &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.payloadJson == this.payloadJson &&
          other.cachedAt == this.cachedAt);
}

class CachedReferenceEntriesCompanion
    extends UpdateCompanion<CachedReferenceEntry> {
  final Value<String> category;
  final Value<String> slug;
  final Value<String> name;
  final Value<String> payloadJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedReferenceEntriesCompanion({
    this.category = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedReferenceEntriesCompanion.insert({
    required String category,
    required String slug,
    required String name,
    required String payloadJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : category = Value(category),
       slug = Value(slug),
       name = Value(name),
       payloadJson = Value(payloadJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedReferenceEntry> custom({
    Expression<String>? category,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? payloadJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedReferenceEntriesCompanion copyWith({
    Value<String>? category,
    Value<String>? slug,
    Value<String>? name,
    Value<String>? payloadJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedReferenceEntriesCompanion(
      category: category ?? this.category,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedReferenceEntriesCompanion(')
          ..write('category: $category, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedTranslationsTable extends CachedTranslations
    with TableInfo<$CachedTranslationsTable, CachedTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromLangMeta = const VerificationMeta(
    'fromLang',
  );
  @override
  late final GeneratedColumn<String> fromLang = GeneratedColumn<String>(
    'from_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toLangMeta = const VerificationMeta('toLang');
  @override
  late final GeneratedColumn<String> toLang = GeneratedColumn<String>(
    'to_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTextMeta = const VerificationMeta(
    'sourceText',
  );
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
    'source_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translatedTextMeta = const VerificationMeta(
    'translatedText',
  );
  @override
  late final GeneratedColumn<String> translatedText = GeneratedColumn<String>(
    'translated_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fromLang,
    toLang,
    sourceText,
    translatedText,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_lang')) {
      context.handle(
        _fromLangMeta,
        fromLang.isAcceptableOrUnknown(data['from_lang']!, _fromLangMeta),
      );
    } else if (isInserting) {
      context.missing(_fromLangMeta);
    }
    if (data.containsKey('to_lang')) {
      context.handle(
        _toLangMeta,
        toLang.isAcceptableOrUnknown(data['to_lang']!, _toLangMeta),
      );
    } else if (isInserting) {
      context.missing(_toLangMeta);
    }
    if (data.containsKey('source_text')) {
      context.handle(
        _sourceTextMeta,
        sourceText.isAcceptableOrUnknown(data['source_text']!, _sourceTextMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTextMeta);
    }
    if (data.containsKey('translated_text')) {
      context.handle(
        _translatedTextMeta,
        translatedText.isAcceptableOrUnknown(
          data['translated_text']!,
          _translatedTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translatedTextMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromLang, toLang, sourceText};
  @override
  CachedTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTranslation(
      fromLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_lang'],
      )!,
      toLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_lang'],
      )!,
      sourceText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_text'],
      )!,
      translatedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translated_text'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedTranslationsTable createAlias(String alias) {
    return $CachedTranslationsTable(attachedDatabase, alias);
  }
}

class CachedTranslation extends DataClass
    implements Insertable<CachedTranslation> {
  final String fromLang;
  final String toLang;
  final String sourceText;
  final String translatedText;
  final DateTime cachedAt;
  const CachedTranslation({
    required this.fromLang,
    required this.toLang,
    required this.sourceText,
    required this.translatedText,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_lang'] = Variable<String>(fromLang);
    map['to_lang'] = Variable<String>(toLang);
    map['source_text'] = Variable<String>(sourceText);
    map['translated_text'] = Variable<String>(translatedText);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedTranslationsCompanion toCompanion(bool nullToAbsent) {
    return CachedTranslationsCompanion(
      fromLang: Value(fromLang),
      toLang: Value(toLang),
      sourceText: Value(sourceText),
      translatedText: Value(translatedText),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTranslation(
      fromLang: serializer.fromJson<String>(json['fromLang']),
      toLang: serializer.fromJson<String>(json['toLang']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      translatedText: serializer.fromJson<String>(json['translatedText']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromLang': serializer.toJson<String>(fromLang),
      'toLang': serializer.toJson<String>(toLang),
      'sourceText': serializer.toJson<String>(sourceText),
      'translatedText': serializer.toJson<String>(translatedText),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedTranslation copyWith({
    String? fromLang,
    String? toLang,
    String? sourceText,
    String? translatedText,
    DateTime? cachedAt,
  }) => CachedTranslation(
    fromLang: fromLang ?? this.fromLang,
    toLang: toLang ?? this.toLang,
    sourceText: sourceText ?? this.sourceText,
    translatedText: translatedText ?? this.translatedText,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedTranslation copyWithCompanion(CachedTranslationsCompanion data) {
    return CachedTranslation(
      fromLang: data.fromLang.present ? data.fromLang.value : this.fromLang,
      toLang: data.toLang.present ? data.toLang.value : this.toLang,
      sourceText: data.sourceText.present
          ? data.sourceText.value
          : this.sourceText,
      translatedText: data.translatedText.present
          ? data.translatedText.value
          : this.translatedText,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTranslation(')
          ..write('fromLang: $fromLang, ')
          ..write('toLang: $toLang, ')
          ..write('sourceText: $sourceText, ')
          ..write('translatedText: $translatedText, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(fromLang, toLang, sourceText, translatedText, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTranslation &&
          other.fromLang == this.fromLang &&
          other.toLang == this.toLang &&
          other.sourceText == this.sourceText &&
          other.translatedText == this.translatedText &&
          other.cachedAt == this.cachedAt);
}

class CachedTranslationsCompanion extends UpdateCompanion<CachedTranslation> {
  final Value<String> fromLang;
  final Value<String> toLang;
  final Value<String> sourceText;
  final Value<String> translatedText;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedTranslationsCompanion({
    this.fromLang = const Value.absent(),
    this.toLang = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.translatedText = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTranslationsCompanion.insert({
    required String fromLang,
    required String toLang,
    required String sourceText,
    required String translatedText,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : fromLang = Value(fromLang),
       toLang = Value(toLang),
       sourceText = Value(sourceText),
       translatedText = Value(translatedText),
       cachedAt = Value(cachedAt);
  static Insertable<CachedTranslation> custom({
    Expression<String>? fromLang,
    Expression<String>? toLang,
    Expression<String>? sourceText,
    Expression<String>? translatedText,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromLang != null) 'from_lang': fromLang,
      if (toLang != null) 'to_lang': toLang,
      if (sourceText != null) 'source_text': sourceText,
      if (translatedText != null) 'translated_text': translatedText,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTranslationsCompanion copyWith({
    Value<String>? fromLang,
    Value<String>? toLang,
    Value<String>? sourceText,
    Value<String>? translatedText,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedTranslationsCompanion(
      fromLang: fromLang ?? this.fromLang,
      toLang: toLang ?? this.toLang,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromLang.present) {
      map['from_lang'] = Variable<String>(fromLang.value);
    }
    if (toLang.present) {
      map['to_lang'] = Variable<String>(toLang.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (translatedText.present) {
      map['translated_text'] = Variable<String>(translatedText.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTranslationsCompanion(')
          ..write('fromLang: $fromLang, ')
          ..write('toLang: $toLang, ')
          ..write('sourceText: $sourceText, ')
          ..write('translatedText: $translatedText, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedPokemonEntriesTable cachedPokemonEntries =
      $CachedPokemonEntriesTable(this);
  late final $PokemonNameIndexTable pokemonNameIndex = $PokemonNameIndexTable(
    this,
  );
  late final $CachedRegionalPokedexEntriesTable cachedRegionalPokedexEntries =
      $CachedRegionalPokedexEntriesTable(this);
  late final $CachedReferenceEntriesTable cachedReferenceEntries =
      $CachedReferenceEntriesTable(this);
  late final $CachedTranslationsTable cachedTranslations =
      $CachedTranslationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedPokemonEntries,
    pokemonNameIndex,
    cachedRegionalPokedexEntries,
    cachedReferenceEntries,
    cachedTranslations,
  ];
}

typedef $$CachedPokemonEntriesTableCreateCompanionBuilder =
    CachedPokemonEntriesCompanion Function({
      Value<int> id,
      required String name,
      required String typesJson,
      Value<String?> spriteUrl,
      Value<String?> detailJson,
      required DateTime cachedAt,
    });
typedef $$CachedPokemonEntriesTableUpdateCompanionBuilder =
    CachedPokemonEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> typesJson,
      Value<String?> spriteUrl,
      Value<String?> detailJson,
      Value<DateTime> cachedAt,
    });

class $$CachedPokemonEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPokemonEntriesTable> {
  $$CachedPokemonEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typesJson => $composableBuilder(
    column: $table.typesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedPokemonEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPokemonEntriesTable> {
  $$CachedPokemonEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typesJson => $composableBuilder(
    column: $table.typesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedPokemonEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPokemonEntriesTable> {
  $$CachedPokemonEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get typesJson =>
      $composableBuilder(column: $table.typesJson, builder: (column) => column);

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedPokemonEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPokemonEntriesTable,
          CachedPokemonEntry,
          $$CachedPokemonEntriesTableFilterComposer,
          $$CachedPokemonEntriesTableOrderingComposer,
          $$CachedPokemonEntriesTableAnnotationComposer,
          $$CachedPokemonEntriesTableCreateCompanionBuilder,
          $$CachedPokemonEntriesTableUpdateCompanionBuilder,
          (
            CachedPokemonEntry,
            BaseReferences<
              _$AppDatabase,
              $CachedPokemonEntriesTable,
              CachedPokemonEntry
            >,
          ),
          CachedPokemonEntry,
          PrefetchHooks Function()
        > {
  $$CachedPokemonEntriesTableTableManager(
    _$AppDatabase db,
    $CachedPokemonEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPokemonEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPokemonEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedPokemonEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> typesJson = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> detailJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
              }) => CachedPokemonEntriesCompanion(
                id: id,
                name: name,
                typesJson: typesJson,
                spriteUrl: spriteUrl,
                detailJson: detailJson,
                cachedAt: cachedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String typesJson,
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> detailJson = const Value.absent(),
                required DateTime cachedAt,
              }) => CachedPokemonEntriesCompanion.insert(
                id: id,
                name: name,
                typesJson: typesJson,
                spriteUrl: spriteUrl,
                detailJson: detailJson,
                cachedAt: cachedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedPokemonEntriesTable, CachedPokemonEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedPokemonEntriesTable,
                    CachedPokemonEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedPokemonEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPokemonEntriesTable,
      CachedPokemonEntry,
      $$CachedPokemonEntriesTableFilterComposer,
      $$CachedPokemonEntriesTableOrderingComposer,
      $$CachedPokemonEntriesTableAnnotationComposer,
      $$CachedPokemonEntriesTableCreateCompanionBuilder,
      $$CachedPokemonEntriesTableUpdateCompanionBuilder,
      (
        CachedPokemonEntry,
        BaseReferences<
          _$AppDatabase,
          $CachedPokemonEntriesTable,
          CachedPokemonEntry
        >,
      ),
      CachedPokemonEntry,
      PrefetchHooks Function()
    >;
typedef $$PokemonNameIndexTableCreateCompanionBuilder =
    PokemonNameIndexCompanion Function({
      Value<int> id,
      required String name,
      Value<String> localizedName,
    });
typedef $$PokemonNameIndexTableUpdateCompanionBuilder =
    PokemonNameIndexCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> localizedName,
    });

class $$PokemonNameIndexTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonNameIndexTable> {
  $$PokemonNameIndexTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localizedName => $composableBuilder(
    column: $table.localizedName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PokemonNameIndexTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonNameIndexTable> {
  $$PokemonNameIndexTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localizedName => $composableBuilder(
    column: $table.localizedName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PokemonNameIndexTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonNameIndexTable> {
  $$PokemonNameIndexTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get localizedName => $composableBuilder(
    column: $table.localizedName,
    builder: (column) => column,
  );
}

class $$PokemonNameIndexTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonNameIndexTable,
          PokemonNameIndexData,
          $$PokemonNameIndexTableFilterComposer,
          $$PokemonNameIndexTableOrderingComposer,
          $$PokemonNameIndexTableAnnotationComposer,
          $$PokemonNameIndexTableCreateCompanionBuilder,
          $$PokemonNameIndexTableUpdateCompanionBuilder,
          (
            PokemonNameIndexData,
            BaseReferences<
              _$AppDatabase,
              $PokemonNameIndexTable,
              PokemonNameIndexData
            >,
          ),
          PokemonNameIndexData,
          PrefetchHooks Function()
        > {
  $$PokemonNameIndexTableTableManager(
    _$AppDatabase db,
    $PokemonNameIndexTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonNameIndexTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonNameIndexTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonNameIndexTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> localizedName = const Value.absent(),
              }) => PokemonNameIndexCompanion(
                id: id,
                name: name,
                localizedName: localizedName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> localizedName = const Value.absent(),
              }) => PokemonNameIndexCompanion.insert(
                id: id,
                name: name,
                localizedName: localizedName,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonNameIndexTable, PokemonNameIndexData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PokemonNameIndexTable,
                    PokemonNameIndexData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PokemonNameIndexTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonNameIndexTable,
      PokemonNameIndexData,
      $$PokemonNameIndexTableFilterComposer,
      $$PokemonNameIndexTableOrderingComposer,
      $$PokemonNameIndexTableAnnotationComposer,
      $$PokemonNameIndexTableCreateCompanionBuilder,
      $$PokemonNameIndexTableUpdateCompanionBuilder,
      (
        PokemonNameIndexData,
        BaseReferences<
          _$AppDatabase,
          $PokemonNameIndexTable,
          PokemonNameIndexData
        >,
      ),
      PokemonNameIndexData,
      PrefetchHooks Function()
    >;
typedef $$CachedRegionalPokedexEntriesTableCreateCompanionBuilder =
    CachedRegionalPokedexEntriesCompanion Function({
      required String regionName,
      required String entriesJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedRegionalPokedexEntriesTableUpdateCompanionBuilder =
    CachedRegionalPokedexEntriesCompanion Function({
      Value<String> regionName,
      Value<String> entriesJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedRegionalPokedexEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRegionalPokedexEntriesTable> {
  $$CachedRegionalPokedexEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get regionName => $composableBuilder(
    column: $table.regionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entriesJson => $composableBuilder(
    column: $table.entriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedRegionalPokedexEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRegionalPokedexEntriesTable> {
  $$CachedRegionalPokedexEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get regionName => $composableBuilder(
    column: $table.regionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entriesJson => $composableBuilder(
    column: $table.entriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedRegionalPokedexEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRegionalPokedexEntriesTable> {
  $$CachedRegionalPokedexEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get regionName => $composableBuilder(
    column: $table.regionName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entriesJson => $composableBuilder(
    column: $table.entriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedRegionalPokedexEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedRegionalPokedexEntriesTable,
          CachedRegionalPokedexEntry,
          $$CachedRegionalPokedexEntriesTableFilterComposer,
          $$CachedRegionalPokedexEntriesTableOrderingComposer,
          $$CachedRegionalPokedexEntriesTableAnnotationComposer,
          $$CachedRegionalPokedexEntriesTableCreateCompanionBuilder,
          $$CachedRegionalPokedexEntriesTableUpdateCompanionBuilder,
          (
            CachedRegionalPokedexEntry,
            BaseReferences<
              _$AppDatabase,
              $CachedRegionalPokedexEntriesTable,
              CachedRegionalPokedexEntry
            >,
          ),
          CachedRegionalPokedexEntry,
          PrefetchHooks Function()
        > {
  $$CachedRegionalPokedexEntriesTableTableManager(
    _$AppDatabase db,
    $CachedRegionalPokedexEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRegionalPokedexEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedRegionalPokedexEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedRegionalPokedexEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> regionName = const Value.absent(),
                Value<String> entriesJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRegionalPokedexEntriesCompanion(
                regionName: regionName,
                entriesJson: entriesJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String regionName,
                required String entriesJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedRegionalPokedexEntriesCompanion.insert(
                regionName: regionName,
                entriesJson: entriesJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedRegionalPokedexEntriesTable,
                    CachedRegionalPokedexEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedRegionalPokedexEntriesTable,
                    CachedRegionalPokedexEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedRegionalPokedexEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedRegionalPokedexEntriesTable,
      CachedRegionalPokedexEntry,
      $$CachedRegionalPokedexEntriesTableFilterComposer,
      $$CachedRegionalPokedexEntriesTableOrderingComposer,
      $$CachedRegionalPokedexEntriesTableAnnotationComposer,
      $$CachedRegionalPokedexEntriesTableCreateCompanionBuilder,
      $$CachedRegionalPokedexEntriesTableUpdateCompanionBuilder,
      (
        CachedRegionalPokedexEntry,
        BaseReferences<
          _$AppDatabase,
          $CachedRegionalPokedexEntriesTable,
          CachedRegionalPokedexEntry
        >,
      ),
      CachedRegionalPokedexEntry,
      PrefetchHooks Function()
    >;
typedef $$CachedReferenceEntriesTableCreateCompanionBuilder =
    CachedReferenceEntriesCompanion Function({
      required String category,
      required String slug,
      required String name,
      required String payloadJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedReferenceEntriesTableUpdateCompanionBuilder =
    CachedReferenceEntriesCompanion Function({
      Value<String> category,
      Value<String> slug,
      Value<String> name,
      Value<String> payloadJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedReferenceEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedReferenceEntriesTable> {
  $$CachedReferenceEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedReferenceEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedReferenceEntriesTable> {
  $$CachedReferenceEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedReferenceEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedReferenceEntriesTable> {
  $$CachedReferenceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedReferenceEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedReferenceEntriesTable,
          CachedReferenceEntry,
          $$CachedReferenceEntriesTableFilterComposer,
          $$CachedReferenceEntriesTableOrderingComposer,
          $$CachedReferenceEntriesTableAnnotationComposer,
          $$CachedReferenceEntriesTableCreateCompanionBuilder,
          $$CachedReferenceEntriesTableUpdateCompanionBuilder,
          (
            CachedReferenceEntry,
            BaseReferences<
              _$AppDatabase,
              $CachedReferenceEntriesTable,
              CachedReferenceEntry
            >,
          ),
          CachedReferenceEntry,
          PrefetchHooks Function()
        > {
  $$CachedReferenceEntriesTableTableManager(
    _$AppDatabase db,
    $CachedReferenceEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedReferenceEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedReferenceEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedReferenceEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> category = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedReferenceEntriesCompanion(
                category: category,
                slug: slug,
                name: name,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String category,
                required String slug,
                required String name,
                required String payloadJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedReferenceEntriesCompanion.insert(
                category: category,
                slug: slug,
                name: name,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedReferenceEntriesTable,
                    CachedReferenceEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedReferenceEntriesTable,
                    CachedReferenceEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedReferenceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedReferenceEntriesTable,
      CachedReferenceEntry,
      $$CachedReferenceEntriesTableFilterComposer,
      $$CachedReferenceEntriesTableOrderingComposer,
      $$CachedReferenceEntriesTableAnnotationComposer,
      $$CachedReferenceEntriesTableCreateCompanionBuilder,
      $$CachedReferenceEntriesTableUpdateCompanionBuilder,
      (
        CachedReferenceEntry,
        BaseReferences<
          _$AppDatabase,
          $CachedReferenceEntriesTable,
          CachedReferenceEntry
        >,
      ),
      CachedReferenceEntry,
      PrefetchHooks Function()
    >;
typedef $$CachedTranslationsTableCreateCompanionBuilder =
    CachedTranslationsCompanion Function({
      required String fromLang,
      required String toLang,
      required String sourceText,
      required String translatedText,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedTranslationsTableUpdateCompanionBuilder =
    CachedTranslationsCompanion Function({
      Value<String> fromLang,
      Value<String> toLang,
      Value<String> sourceText,
      Value<String> translatedText,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTranslationsTable> {
  $$CachedTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromLang => $composableBuilder(
    column: $table.fromLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toLang => $composableBuilder(
    column: $table.toLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTranslationsTable> {
  $$CachedTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromLang => $composableBuilder(
    column: $table.fromLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toLang => $composableBuilder(
    column: $table.toLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTranslationsTable> {
  $$CachedTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromLang =>
      $composableBuilder(column: $table.fromLang, builder: (column) => column);

  GeneratedColumn<String> get toLang =>
      $composableBuilder(column: $table.toLang, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTranslationsTable,
          CachedTranslation,
          $$CachedTranslationsTableFilterComposer,
          $$CachedTranslationsTableOrderingComposer,
          $$CachedTranslationsTableAnnotationComposer,
          $$CachedTranslationsTableCreateCompanionBuilder,
          $$CachedTranslationsTableUpdateCompanionBuilder,
          (
            CachedTranslation,
            BaseReferences<
              _$AppDatabase,
              $CachedTranslationsTable,
              CachedTranslation
            >,
          ),
          CachedTranslation,
          PrefetchHooks Function()
        > {
  $$CachedTranslationsTableTableManager(
    _$AppDatabase db,
    $CachedTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> fromLang = const Value.absent(),
                Value<String> toLang = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<String> translatedText = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTranslationsCompanion(
                fromLang: fromLang,
                toLang: toLang,
                sourceText: sourceText,
                translatedText: translatedText,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fromLang,
                required String toLang,
                required String sourceText,
                required String translatedText,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedTranslationsCompanion.insert(
                fromLang: fromLang,
                toLang: toLang,
                sourceText: sourceText,
                translatedText: translatedText,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedTranslationsTable, CachedTranslation>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedTranslationsTable,
                    CachedTranslation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTranslationsTable,
      CachedTranslation,
      $$CachedTranslationsTableFilterComposer,
      $$CachedTranslationsTableOrderingComposer,
      $$CachedTranslationsTableAnnotationComposer,
      $$CachedTranslationsTableCreateCompanionBuilder,
      $$CachedTranslationsTableUpdateCompanionBuilder,
      (
        CachedTranslation,
        BaseReferences<
          _$AppDatabase,
          $CachedTranslationsTable,
          CachedTranslation
        >,
      ),
      CachedTranslation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedPokemonEntriesTableTableManager get cachedPokemonEntries =>
      $$CachedPokemonEntriesTableTableManager(_db, _db.cachedPokemonEntries);
  $$PokemonNameIndexTableTableManager get pokemonNameIndex =>
      $$PokemonNameIndexTableTableManager(_db, _db.pokemonNameIndex);
  $$CachedRegionalPokedexEntriesTableTableManager
  get cachedRegionalPokedexEntries =>
      $$CachedRegionalPokedexEntriesTableTableManager(
        _db,
        _db.cachedRegionalPokedexEntries,
      );
  $$CachedReferenceEntriesTableTableManager get cachedReferenceEntries =>
      $$CachedReferenceEntriesTableTableManager(
        _db,
        _db.cachedReferenceEntries,
      );
  $$CachedTranslationsTableTableManager get cachedTranslations =>
      $$CachedTranslationsTableTableManager(_db, _db.cachedTranslations);
}
