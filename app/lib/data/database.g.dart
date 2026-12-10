// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PersonFactsTable extends PersonFacts
    with TableInfo<$PersonFactsTable, PersonFact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonFactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateTextMeta = const VerificationMeta(
    'dateText',
  );
  @override
  late final GeneratedColumn<String> dateText = GeneratedColumn<String>(
    'date_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortDateMeta = const VerificationMeta(
    'sortDate',
  );
  @override
  late final GeneratedColumn<String> sortDate = GeneratedColumn<String>(
    'sort_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _withPersonIdMeta = const VerificationMeta(
    'withPersonId',
  );
  @override
  late final GeneratedColumn<String> withPersonId = GeneratedColumn<String>(
    'with_person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    kind,
    dateText,
    sortDate,
    place,
    description,
    withPersonId,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_facts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonFact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('date_text')) {
      context.handle(
        _dateTextMeta,
        dateText.isAcceptableOrUnknown(data['date_text']!, _dateTextMeta),
      );
    }
    if (data.containsKey('sort_date')) {
      context.handle(
        _sortDateMeta,
        sortDate.isAcceptableOrUnknown(data['sort_date']!, _sortDateMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('with_person_id')) {
      context.handle(
        _withPersonIdMeta,
        withPersonId.isAcceptableOrUnknown(
          data['with_person_id']!,
          _withPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonFact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonFact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      dateText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_text'],
      ),
      sortDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_date'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      withPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}with_person_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PersonFactsTable createAlias(String alias) {
    return $PersonFactsTable(attachedDatabase, alias);
  }
}

class PersonFact extends DataClass implements Insertable<PersonFact> {
  final String id;
  final String personId;

  /// birth, baptism, marriage, divorce, death, burial, emigration u otro
  /// texto libre (el tipo tal como venía).
  final String kind;

  /// Fecha legible («10 ene 1644», «hacia 1680») y otra para ordenar
  /// («1644-01-10»).
  final String? dateText;
  final String? sortDate;
  final String? place;
  final String? description;

  /// Con quién (en una boda, la pareja).
  final String? withPersonId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const PersonFact({
    required this.id,
    required this.personId,
    required this.kind,
    this.dateText,
    this.sortDate,
    this.place,
    this.description,
    this.withPersonId,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || dateText != null) {
      map['date_text'] = Variable<String>(dateText);
    }
    if (!nullToAbsent || sortDate != null) {
      map['sort_date'] = Variable<String>(sortDate);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || withPersonId != null) {
      map['with_person_id'] = Variable<String>(withPersonId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PersonFactsCompanion toCompanion(bool nullToAbsent) {
    return PersonFactsCompanion(
      id: Value(id),
      personId: Value(personId),
      kind: Value(kind),
      dateText: dateText == null && nullToAbsent
          ? const Value.absent()
          : Value(dateText),
      sortDate: sortDate == null && nullToAbsent
          ? const Value.absent()
          : Value(sortDate),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      withPersonId: withPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(withPersonId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PersonFact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonFact(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      kind: serializer.fromJson<String>(json['kind']),
      dateText: serializer.fromJson<String?>(json['dateText']),
      sortDate: serializer.fromJson<String?>(json['sortDate']),
      place: serializer.fromJson<String?>(json['place']),
      description: serializer.fromJson<String?>(json['description']),
      withPersonId: serializer.fromJson<String?>(json['withPersonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'kind': serializer.toJson<String>(kind),
      'dateText': serializer.toJson<String?>(dateText),
      'sortDate': serializer.toJson<String?>(sortDate),
      'place': serializer.toJson<String?>(place),
      'description': serializer.toJson<String?>(description),
      'withPersonId': serializer.toJson<String?>(withPersonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PersonFact copyWith({
    String? id,
    String? personId,
    String? kind,
    Value<String?> dateText = const Value.absent(),
    Value<String?> sortDate = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> withPersonId = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PersonFact(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    kind: kind ?? this.kind,
    dateText: dateText.present ? dateText.value : this.dateText,
    sortDate: sortDate.present ? sortDate.value : this.sortDate,
    place: place.present ? place.value : this.place,
    description: description.present ? description.value : this.description,
    withPersonId: withPersonId.present ? withPersonId.value : this.withPersonId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PersonFact copyWithCompanion(PersonFactsCompanion data) {
    return PersonFact(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      kind: data.kind.present ? data.kind.value : this.kind,
      dateText: data.dateText.present ? data.dateText.value : this.dateText,
      sortDate: data.sortDate.present ? data.sortDate.value : this.sortDate,
      place: data.place.present ? data.place.value : this.place,
      description: data.description.present
          ? data.description.value
          : this.description,
      withPersonId: data.withPersonId.present
          ? data.withPersonId.value
          : this.withPersonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonFact(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('kind: $kind, ')
          ..write('dateText: $dateText, ')
          ..write('sortDate: $sortDate, ')
          ..write('place: $place, ')
          ..write('description: $description, ')
          ..write('withPersonId: $withPersonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personId,
    kind,
    dateText,
    sortDate,
    place,
    description,
    withPersonId,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonFact &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.kind == this.kind &&
          other.dateText == this.dateText &&
          other.sortDate == this.sortDate &&
          other.place == this.place &&
          other.description == this.description &&
          other.withPersonId == this.withPersonId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class PersonFactsCompanion extends UpdateCompanion<PersonFact> {
  final Value<String> id;
  final Value<String> personId;
  final Value<String> kind;
  final Value<String?> dateText;
  final Value<String?> sortDate;
  final Value<String?> place;
  final Value<String?> description;
  final Value<String?> withPersonId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PersonFactsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.kind = const Value.absent(),
    this.dateText = const Value.absent(),
    this.sortDate = const Value.absent(),
    this.place = const Value.absent(),
    this.description = const Value.absent(),
    this.withPersonId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonFactsCompanion.insert({
    required String id,
    required String personId,
    required String kind,
    this.dateText = const Value.absent(),
    this.sortDate = const Value.absent(),
    this.place = const Value.absent(),
    this.description = const Value.absent(),
    this.withPersonId = const Value.absent(),
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<PersonFact> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<String>? kind,
    Expression<String>? dateText,
    Expression<String>? sortDate,
    Expression<String>? place,
    Expression<String>? description,
    Expression<String>? withPersonId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (kind != null) 'kind': kind,
      if (dateText != null) 'date_text': dateText,
      if (sortDate != null) 'sort_date': sortDate,
      if (place != null) 'place': place,
      if (description != null) 'description': description,
      if (withPersonId != null) 'with_person_id': withPersonId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonFactsCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<String>? kind,
    Value<String?>? dateText,
    Value<String?>? sortDate,
    Value<String?>? place,
    Value<String?>? description,
    Value<String?>? withPersonId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PersonFactsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      kind: kind ?? this.kind,
      dateText: dateText ?? this.dateText,
      sortDate: sortDate ?? this.sortDate,
      place: place ?? this.place,
      description: description ?? this.description,
      withPersonId: withPersonId ?? this.withPersonId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (dateText.present) {
      map['date_text'] = Variable<String>(dateText.value);
    }
    if (sortDate.present) {
      map['sort_date'] = Variable<String>(sortDate.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (withPersonId.present) {
      map['with_person_id'] = Variable<String>(withPersonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonFactsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('kind: $kind, ')
          ..write('dateText: $dateText, ')
          ..write('sortDate: $sortDate, ')
          ..write('place: $place, ')
          ..write('description: $description, ')
          ..write('withPersonId: $withPersonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonLocationsTable extends PersonLocations
    with TableInfo<$PersonLocationsTable, PersonLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    personId,
    latitude,
    longitude,
    accuracy,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId};
  @override
  PersonLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonLocation(
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PersonLocationsTable createAlias(String alias) {
    return $PersonLocationsTable(attachedDatabase, alias);
  }
}

class PersonLocation extends DataClass implements Insertable<PersonLocation> {
  final String personId;
  final double latitude;
  final double longitude;
  final double? accuracy;
  final DateTime updatedAt;
  const PersonLocation({
    required this.personId,
    required this.latitude,
    required this.longitude,
    this.accuracy,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_id'] = Variable<String>(personId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PersonLocationsCompanion toCompanion(bool nullToAbsent) {
    return PersonLocationsCompanion(
      personId: Value(personId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      updatedAt: Value(updatedAt),
    );
  }

  factory PersonLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonLocation(
      personId: serializer.fromJson<String>(json['personId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personId': serializer.toJson<String>(personId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy': serializer.toJson<double?>(accuracy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PersonLocation copyWith({
    String? personId,
    double? latitude,
    double? longitude,
    Value<double?> accuracy = const Value.absent(),
    DateTime? updatedAt,
  }) => PersonLocation(
    personId: personId ?? this.personId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PersonLocation copyWithCompanion(PersonLocationsCompanion data) {
    return PersonLocation(
      personId: data.personId.present ? data.personId.value : this.personId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonLocation(')
          ..write('personId: $personId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(personId, latitude, longitude, accuracy, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonLocation &&
          other.personId == this.personId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy &&
          other.updatedAt == this.updatedAt);
}

class PersonLocationsCompanion extends UpdateCompanion<PersonLocation> {
  final Value<String> personId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double?> accuracy;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PersonLocationsCompanion({
    this.personId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonLocationsCompanion.insert({
    required String personId,
    required double latitude,
    required double longitude,
    this.accuracy = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : personId = Value(personId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       updatedAt = Value(updatedAt);
  static Insertable<PersonLocation> custom({
    Expression<String>? personId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personId != null) 'person_id': personId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonLocationsCompanion copyWith({
    Value<String>? personId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double?>? accuracy,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PersonLocationsCompanion(
      personId: personId ?? this.personId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonLocationsCompanion(')
          ..write('personId: $personId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentReactionsTable extends CommentReactions
    with TableInfo<$CommentReactionsTable, CommentReaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _commentIdMeta = const VerificationMeta(
    'commentId',
  );
  @override
  late final GeneratedColumn<String> commentId = GeneratedColumn<String>(
    'comment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    commentId,
    membershipId,
    kind,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comment_reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommentReaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('comment_id')) {
      context.handle(
        _commentIdMeta,
        commentId.isAcceptableOrUnknown(data['comment_id']!, _commentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commentIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {commentId, membershipId};
  @override
  CommentReaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentReaction(
      commentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CommentReactionsTable createAlias(String alias) {
    return $CommentReactionsTable(attachedDatabase, alias);
  }
}

class CommentReaction extends DataClass implements Insertable<CommentReaction> {
  final String commentId;
  final String membershipId;
  final String kind;
  final DateTime createdAt;
  const CommentReaction({
    required this.commentId,
    required this.membershipId,
    required this.kind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['comment_id'] = Variable<String>(commentId);
    map['membership_id'] = Variable<String>(membershipId);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CommentReactionsCompanion toCompanion(bool nullToAbsent) {
    return CommentReactionsCompanion(
      commentId: Value(commentId),
      membershipId: Value(membershipId),
      kind: Value(kind),
      createdAt: Value(createdAt),
    );
  }

  factory CommentReaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentReaction(
      commentId: serializer.fromJson<String>(json['commentId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'commentId': serializer.toJson<String>(commentId),
      'membershipId': serializer.toJson<String>(membershipId),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CommentReaction copyWith({
    String? commentId,
    String? membershipId,
    String? kind,
    DateTime? createdAt,
  }) => CommentReaction(
    commentId: commentId ?? this.commentId,
    membershipId: membershipId ?? this.membershipId,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
  );
  CommentReaction copyWithCompanion(CommentReactionsCompanion data) {
    return CommentReaction(
      commentId: data.commentId.present ? data.commentId.value : this.commentId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentReaction(')
          ..write('commentId: $commentId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(commentId, membershipId, kind, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentReaction &&
          other.commentId == this.commentId &&
          other.membershipId == this.membershipId &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt);
}

class CommentReactionsCompanion extends UpdateCompanion<CommentReaction> {
  final Value<String> commentId;
  final Value<String> membershipId;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CommentReactionsCompanion({
    this.commentId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentReactionsCompanion.insert({
    required String commentId,
    required String membershipId,
    required String kind,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : commentId = Value(commentId),
       membershipId = Value(membershipId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CommentReaction> custom({
    Expression<String>? commentId,
    Expression<String>? membershipId,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (commentId != null) 'comment_id': commentId,
      if (membershipId != null) 'membership_id': membershipId,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentReactionsCompanion copyWith({
    Value<String>? commentId,
    Value<String>? membershipId,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CommentReactionsCompanion(
      commentId: commentId ?? this.commentId,
      membershipId: membershipId ?? this.membershipId,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (commentId.present) {
      map['comment_id'] = Variable<String>(commentId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentReactionsCompanion(')
          ..write('commentId: $commentId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StickersTable extends Stickers with TableInfo<$StickersTable, Sticker> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StickersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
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
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMembershipIdMeta =
      const VerificationMeta('createdByMembershipId');
  @override
  late final GeneratedColumn<String> createdByMembershipId =
      GeneratedColumn<String>(
        'created_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    name,
    photoPath,
    createdByMembershipId,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stickers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sticker> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('created_by_membership_id')) {
      context.handle(
        _createdByMembershipIdMeta,
        createdByMembershipId.isAcceptableOrUnknown(
          data['created_by_membership_id']!,
          _createdByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByMembershipIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sticker map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sticker(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      createdByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_membership_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $StickersTable createAlias(String alias) {
    return $StickersTable(attachedDatabase, alias);
  }
}

class Sticker extends DataClass implements Insertable<Sticker> {
  final String id;
  final String familyId;
  final String name;
  final String photoPath;
  final String createdByMembershipId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const Sticker({
    required this.id,
    required this.familyId,
    required this.name,
    required this.photoPath,
    required this.createdByMembershipId,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['name'] = Variable<String>(name);
    map['photo_path'] = Variable<String>(photoPath);
    map['created_by_membership_id'] = Variable<String>(createdByMembershipId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StickersCompanion toCompanion(bool nullToAbsent) {
    return StickersCompanion(
      id: Value(id),
      familyId: Value(familyId),
      name: Value(name),
      photoPath: Value(photoPath),
      createdByMembershipId: Value(createdByMembershipId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Sticker.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sticker(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      name: serializer.fromJson<String>(json['name']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      createdByMembershipId: serializer.fromJson<String>(
        json['createdByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'name': serializer.toJson<String>(name),
      'photoPath': serializer.toJson<String>(photoPath),
      'createdByMembershipId': serializer.toJson<String>(createdByMembershipId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Sticker copyWith({
    String? id,
    String? familyId,
    String? name,
    String? photoPath,
    String? createdByMembershipId,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Sticker(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    name: name ?? this.name,
    photoPath: photoPath ?? this.photoPath,
    createdByMembershipId: createdByMembershipId ?? this.createdByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Sticker copyWithCompanion(StickersCompanion data) {
    return Sticker(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      name: data.name.present ? data.name.value : this.name,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      createdByMembershipId: data.createdByMembershipId.present
          ? data.createdByMembershipId.value
          : this.createdByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sticker(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    name,
    photoPath,
    createdByMembershipId,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sticker &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.name == this.name &&
          other.photoPath == this.photoPath &&
          other.createdByMembershipId == this.createdByMembershipId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class StickersCompanion extends UpdateCompanion<Sticker> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> name;
  final Value<String> photoPath;
  final Value<String> createdByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StickersCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.name = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.createdByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StickersCompanion.insert({
    required String id,
    required String familyId,
    required String name,
    required String photoPath,
    required String createdByMembershipId,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       name = Value(name),
       photoPath = Value(photoPath),
       createdByMembershipId = Value(createdByMembershipId),
       createdAt = Value(createdAt);
  static Insertable<Sticker> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? name,
    Expression<String>? photoPath,
    Expression<String>? createdByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (name != null) 'name': name,
      if (photoPath != null) 'photo_path': photoPath,
      if (createdByMembershipId != null)
        'created_by_membership_id': createdByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StickersCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? name,
    Value<String>? photoPath,
    Value<String>? createdByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return StickersCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      name: name ?? this.name,
      photoPath: photoPath ?? this.photoPath,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (createdByMembershipId.present) {
      map['created_by_membership_id'] = Variable<String>(
        createdByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StickersCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('name: $name, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WallSharesTable extends WallShares
    with TableInfo<$WallSharesTable, WallShare> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WallSharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [postId, personId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wall_shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<WallShare> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId, personId};
  @override
  WallShare map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WallShare(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WallSharesTable createAlias(String alias) {
    return $WallSharesTable(attachedDatabase, alias);
  }
}

class WallShare extends DataClass implements Insertable<WallShare> {
  final String postId;
  final String personId;
  final DateTime createdAt;
  const WallShare({
    required this.postId,
    required this.personId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['person_id'] = Variable<String>(personId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WallSharesCompanion toCompanion(bool nullToAbsent) {
    return WallSharesCompanion(
      postId: Value(postId),
      personId: Value(personId),
      createdAt: Value(createdAt),
    );
  }

  factory WallShare.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WallShare(
      postId: serializer.fromJson<String>(json['postId']),
      personId: serializer.fromJson<String>(json['personId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'personId': serializer.toJson<String>(personId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WallShare copyWith({String? postId, String? personId, DateTime? createdAt}) =>
      WallShare(
        postId: postId ?? this.postId,
        personId: personId ?? this.personId,
        createdAt: createdAt ?? this.createdAt,
      );
  WallShare copyWithCompanion(WallSharesCompanion data) {
    return WallShare(
      postId: data.postId.present ? data.postId.value : this.postId,
      personId: data.personId.present ? data.personId.value : this.personId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WallShare(')
          ..write('postId: $postId, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(postId, personId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WallShare &&
          other.postId == this.postId &&
          other.personId == this.personId &&
          other.createdAt == this.createdAt);
}

class WallSharesCompanion extends UpdateCompanion<WallShare> {
  final Value<String> postId;
  final Value<String> personId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WallSharesCompanion({
    this.postId = const Value.absent(),
    this.personId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WallSharesCompanion.insert({
    required String postId,
    required String personId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       personId = Value(personId),
       createdAt = Value(createdAt);
  static Insertable<WallShare> custom({
    Expression<String>? postId,
    Expression<String>? personId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (personId != null) 'person_id': personId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WallSharesCompanion copyWith({
    Value<String>? postId,
    Value<String>? personId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WallSharesCompanion(
      postId: postId ?? this.postId,
      personId: personId ?? this.personId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WallSharesCompanion(')
          ..write('postId: $postId, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventDateOptionsTable extends EventDateOptions
    with TableInfo<$EventDateOptionsTable, EventDateOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventDateOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, eventId, startsAt, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_date_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventDateOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventDateOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventDateOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EventDateOptionsTable createAlias(String alias) {
    return $EventDateOptionsTable(attachedDatabase, alias);
  }
}

class EventDateOption extends DataClass implements Insertable<EventDateOption> {
  final String id;
  final String eventId;
  final DateTime startsAt;
  final DateTime createdAt;
  const EventDateOption({
    required this.id,
    required this.eventId,
    required this.startsAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EventDateOptionsCompanion toCompanion(bool nullToAbsent) {
    return EventDateOptionsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      startsAt: Value(startsAt),
      createdAt: Value(createdAt),
    );
  }

  factory EventDateOption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventDateOption(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EventDateOption copyWith({
    String? id,
    String? eventId,
    DateTime? startsAt,
    DateTime? createdAt,
  }) => EventDateOption(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    startsAt: startsAt ?? this.startsAt,
    createdAt: createdAt ?? this.createdAt,
  );
  EventDateOption copyWithCompanion(EventDateOptionsCompanion data) {
    return EventDateOption(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventDateOption(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('startsAt: $startsAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, startsAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventDateOption &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.startsAt == this.startsAt &&
          other.createdAt == this.createdAt);
}

class EventDateOptionsCompanion extends UpdateCompanion<EventDateOption> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<DateTime> startsAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EventDateOptionsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventDateOptionsCompanion.insert({
    required String id,
    required String eventId,
    required DateTime startsAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       startsAt = Value(startsAt),
       createdAt = Value(createdAt);
  static Insertable<EventDateOption> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (startsAt != null) 'starts_at': startsAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventDateOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<DateTime>? startsAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EventDateOptionsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      startsAt: startsAt ?? this.startsAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventDateOptionsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('startsAt: $startsAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventDateVotesTable extends EventDateVotes
    with TableInfo<$EventDateVotesTable, EventDateVote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventDateVotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _optionIdMeta = const VerificationMeta(
    'optionId',
  );
  @override
  late final GeneratedColumn<String> optionId = GeneratedColumn<String>(
    'option_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [optionId, personId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_date_votes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventDateVote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('option_id')) {
      context.handle(
        _optionIdMeta,
        optionId.isAcceptableOrUnknown(data['option_id']!, _optionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_optionIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {optionId, personId};
  @override
  EventDateVote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventDateVote(
      optionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EventDateVotesTable createAlias(String alias) {
    return $EventDateVotesTable(attachedDatabase, alias);
  }
}

class EventDateVote extends DataClass implements Insertable<EventDateVote> {
  final String optionId;
  final String personId;
  final DateTime createdAt;
  const EventDateVote({
    required this.optionId,
    required this.personId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['option_id'] = Variable<String>(optionId);
    map['person_id'] = Variable<String>(personId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EventDateVotesCompanion toCompanion(bool nullToAbsent) {
    return EventDateVotesCompanion(
      optionId: Value(optionId),
      personId: Value(personId),
      createdAt: Value(createdAt),
    );
  }

  factory EventDateVote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventDateVote(
      optionId: serializer.fromJson<String>(json['optionId']),
      personId: serializer.fromJson<String>(json['personId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'optionId': serializer.toJson<String>(optionId),
      'personId': serializer.toJson<String>(personId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EventDateVote copyWith({
    String? optionId,
    String? personId,
    DateTime? createdAt,
  }) => EventDateVote(
    optionId: optionId ?? this.optionId,
    personId: personId ?? this.personId,
    createdAt: createdAt ?? this.createdAt,
  );
  EventDateVote copyWithCompanion(EventDateVotesCompanion data) {
    return EventDateVote(
      optionId: data.optionId.present ? data.optionId.value : this.optionId,
      personId: data.personId.present ? data.personId.value : this.personId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventDateVote(')
          ..write('optionId: $optionId, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(optionId, personId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventDateVote &&
          other.optionId == this.optionId &&
          other.personId == this.personId &&
          other.createdAt == this.createdAt);
}

class EventDateVotesCompanion extends UpdateCompanion<EventDateVote> {
  final Value<String> optionId;
  final Value<String> personId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EventDateVotesCompanion({
    this.optionId = const Value.absent(),
    this.personId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventDateVotesCompanion.insert({
    required String optionId,
    required String personId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : optionId = Value(optionId),
       personId = Value(personId),
       createdAt = Value(createdAt);
  static Insertable<EventDateVote> custom({
    Expression<String>? optionId,
    Expression<String>? personId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (optionId != null) 'option_id': optionId,
      if (personId != null) 'person_id': personId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventDateVotesCompanion copyWith({
    Value<String>? optionId,
    Value<String>? personId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EventDateVotesCompanion(
      optionId: optionId ?? this.optionId,
      personId: personId ?? this.personId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (optionId.present) {
      map['option_id'] = Variable<String>(optionId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventDateVotesCompanion(')
          ..write('optionId: $optionId, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamiliesTable extends Families with TableInfo<$FamiliesTable, Family> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamiliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionsPerWeekMeta = const VerificationMeta(
    'questionsPerWeek',
  );
  @override
  late final GeneratedColumn<int> questionsPerWeek = GeneratedColumn<int>(
    'questions_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt, questionsPerWeek];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'families';
  @override
  VerificationContext validateIntegrity(
    Insertable<Family> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('questions_per_week')) {
      context.handle(
        _questionsPerWeekMeta,
        questionsPerWeek.isAcceptableOrUnknown(
          data['questions_per_week']!,
          _questionsPerWeekMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Family map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Family(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      questionsPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}questions_per_week'],
      )!,
    );
  }

  @override
  $FamiliesTable createAlias(String alias) {
    return $FamiliesTable(attachedDatabase, alias);
  }
}

class Family extends DataClass implements Insertable<Family> {
  final String id;
  final String name;
  final DateTime createdAt;
  final int questionsPerWeek;
  const Family({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.questionsPerWeek,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['questions_per_week'] = Variable<int>(questionsPerWeek);
    return map;
  }

  FamiliesCompanion toCompanion(bool nullToAbsent) {
    return FamiliesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      questionsPerWeek: Value(questionsPerWeek),
    );
  }

  factory Family.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Family(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      questionsPerWeek: serializer.fromJson<int>(json['questionsPerWeek']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'questionsPerWeek': serializer.toJson<int>(questionsPerWeek),
    };
  }

  Family copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    int? questionsPerWeek,
  }) => Family(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    questionsPerWeek: questionsPerWeek ?? this.questionsPerWeek,
  );
  Family copyWithCompanion(FamiliesCompanion data) {
    return Family(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      questionsPerWeek: data.questionsPerWeek.present
          ? data.questionsPerWeek.value
          : this.questionsPerWeek,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Family(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('questionsPerWeek: $questionsPerWeek')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt, questionsPerWeek);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Family &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.questionsPerWeek == this.questionsPerWeek);
}

class FamiliesCompanion extends UpdateCompanion<Family> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> questionsPerWeek;
  final Value<int> rowid;
  const FamiliesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.questionsPerWeek = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamiliesCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    this.questionsPerWeek = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Family> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? questionsPerWeek,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (questionsPerWeek != null) 'questions_per_week': questionsPerWeek,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamiliesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? questionsPerWeek,
    Value<int>? rowid,
  }) {
    return FamiliesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      questionsPerWeek: questionsPerWeek ?? this.questionsPerWeek,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (questionsPerWeek.present) {
      map['questions_per_week'] = Variable<int>(questionsPerWeek.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamiliesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('questionsPerWeek: $questionsPerWeek, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonsTable extends Persons with TableInfo<$PersonsTable, Person> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deceasedMeta = const VerificationMeta(
    'deceased',
  );
  @override
  late final GeneratedColumn<bool> deceased = GeneratedColumn<bool>(
    'deceased',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deceased" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _treeOnlyMeta = const VerificationMeta(
    'treeOnly',
  );
  @override
  late final GeneratedColumn<bool> treeOnly = GeneratedColumn<bool>(
    'tree_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tree_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grampsRefMeta = const VerificationMeta(
    'grampsRef',
  );
  @override
  late final GeneratedColumn<String> grampsRef = GeneratedColumn<String>(
    'gramps_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nickname,
    birthDate,
    deceased,
    photoPath,
    treeOnly,
    createdAt,
    gender,
    notes,
    grampsRef,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Person> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    }
    if (data.containsKey('deceased')) {
      context.handle(
        _deceasedMeta,
        deceased.isAcceptableOrUnknown(data['deceased']!, _deceasedMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('tree_only')) {
      context.handle(
        _treeOnlyMeta,
        treeOnly.isAcceptableOrUnknown(data['tree_only']!, _treeOnlyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('gramps_ref')) {
      context.handle(
        _grampsRefMeta,
        grampsRef.isAcceptableOrUnknown(data['gramps_ref']!, _grampsRefMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Person map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Person(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      ),
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}birth_date'],
      ),
      deceased: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deceased'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      treeOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tree_only'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      grampsRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gramps_ref'],
      ),
    );
  }

  @override
  $PersonsTable createAlias(String alias) {
    return $PersonsTable(attachedDatabase, alias);
  }
}

class Person extends DataClass implements Insertable<Person> {
  final String id;
  final String name;
  final String? nickname;
  final DateTime? birthDate;
  final bool deceased;
  final String? photoPath;

  /// Solo está en el árbol genealógico (p. ej. un bisabuelo importado):
  /// no sale en el carrusel, ni en la lista de Familia, ni en avisos.
  final bool treeOnly;
  final DateTime createdAt;

  /// 'M', 'F' o null (sin dato). Lo usa el árbol para decir padre/madre.
  final String? gender;

  /// Notas de la historia familiar (p. ej. importadas de Gramps).
  final String? notes;

  /// Identificador de la persona en Gramps: al volver a importar el mismo
  /// árbol se reconoce a cada uno aunque haya cambiado el nombre.
  final String? grampsRef;
  const Person({
    required this.id,
    required this.name,
    this.nickname,
    this.birthDate,
    required this.deceased,
    this.photoPath,
    required this.treeOnly,
    required this.createdAt,
    this.gender,
    this.notes,
    this.grampsRef,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<DateTime>(birthDate);
    }
    map['deceased'] = Variable<bool>(deceased);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['tree_only'] = Variable<bool>(treeOnly);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || grampsRef != null) {
      map['gramps_ref'] = Variable<String>(grampsRef);
    }
    return map;
  }

  PersonsCompanion toCompanion(bool nullToAbsent) {
    return PersonsCompanion(
      id: Value(id),
      name: Value(name),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      deceased: Value(deceased),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      treeOnly: Value(treeOnly),
      createdAt: Value(createdAt),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      grampsRef: grampsRef == null && nullToAbsent
          ? const Value.absent()
          : Value(grampsRef),
    );
  }

  factory Person.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Person(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      birthDate: serializer.fromJson<DateTime?>(json['birthDate']),
      deceased: serializer.fromJson<bool>(json['deceased']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      treeOnly: serializer.fromJson<bool>(json['treeOnly']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      gender: serializer.fromJson<String?>(json['gender']),
      notes: serializer.fromJson<String?>(json['notes']),
      grampsRef: serializer.fromJson<String?>(json['grampsRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nickname': serializer.toJson<String?>(nickname),
      'birthDate': serializer.toJson<DateTime?>(birthDate),
      'deceased': serializer.toJson<bool>(deceased),
      'photoPath': serializer.toJson<String?>(photoPath),
      'treeOnly': serializer.toJson<bool>(treeOnly),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'gender': serializer.toJson<String?>(gender),
      'notes': serializer.toJson<String?>(notes),
      'grampsRef': serializer.toJson<String?>(grampsRef),
    };
  }

  Person copyWith({
    String? id,
    String? name,
    Value<String?> nickname = const Value.absent(),
    Value<DateTime?> birthDate = const Value.absent(),
    bool? deceased,
    Value<String?> photoPath = const Value.absent(),
    bool? treeOnly,
    DateTime? createdAt,
    Value<String?> gender = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> grampsRef = const Value.absent(),
  }) => Person(
    id: id ?? this.id,
    name: name ?? this.name,
    nickname: nickname.present ? nickname.value : this.nickname,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    deceased: deceased ?? this.deceased,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    treeOnly: treeOnly ?? this.treeOnly,
    createdAt: createdAt ?? this.createdAt,
    gender: gender.present ? gender.value : this.gender,
    notes: notes.present ? notes.value : this.notes,
    grampsRef: grampsRef.present ? grampsRef.value : this.grampsRef,
  );
  Person copyWithCompanion(PersonsCompanion data) {
    return Person(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      deceased: data.deceased.present ? data.deceased.value : this.deceased,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      treeOnly: data.treeOnly.present ? data.treeOnly.value : this.treeOnly,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      gender: data.gender.present ? data.gender.value : this.gender,
      notes: data.notes.present ? data.notes.value : this.notes,
      grampsRef: data.grampsRef.present ? data.grampsRef.value : this.grampsRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Person(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('birthDate: $birthDate, ')
          ..write('deceased: $deceased, ')
          ..write('photoPath: $photoPath, ')
          ..write('treeOnly: $treeOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('gender: $gender, ')
          ..write('notes: $notes, ')
          ..write('grampsRef: $grampsRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nickname,
    birthDate,
    deceased,
    photoPath,
    treeOnly,
    createdAt,
    gender,
    notes,
    grampsRef,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Person &&
          other.id == this.id &&
          other.name == this.name &&
          other.nickname == this.nickname &&
          other.birthDate == this.birthDate &&
          other.deceased == this.deceased &&
          other.photoPath == this.photoPath &&
          other.treeOnly == this.treeOnly &&
          other.createdAt == this.createdAt &&
          other.gender == this.gender &&
          other.notes == this.notes &&
          other.grampsRef == this.grampsRef);
}

class PersonsCompanion extends UpdateCompanion<Person> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> nickname;
  final Value<DateTime?> birthDate;
  final Value<bool> deceased;
  final Value<String?> photoPath;
  final Value<bool> treeOnly;
  final Value<DateTime> createdAt;
  final Value<String?> gender;
  final Value<String?> notes;
  final Value<String?> grampsRef;
  final Value<int> rowid;
  const PersonsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nickname = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.deceased = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.treeOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.gender = const Value.absent(),
    this.notes = const Value.absent(),
    this.grampsRef = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonsCompanion.insert({
    required String id,
    required String name,
    this.nickname = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.deceased = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.treeOnly = const Value.absent(),
    required DateTime createdAt,
    this.gender = const Value.absent(),
    this.notes = const Value.absent(),
    this.grampsRef = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Person> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nickname,
    Expression<DateTime>? birthDate,
    Expression<bool>? deceased,
    Expression<String>? photoPath,
    Expression<bool>? treeOnly,
    Expression<DateTime>? createdAt,
    Expression<String>? gender,
    Expression<String>? notes,
    Expression<String>? grampsRef,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nickname != null) 'nickname': nickname,
      if (birthDate != null) 'birth_date': birthDate,
      if (deceased != null) 'deceased': deceased,
      if (photoPath != null) 'photo_path': photoPath,
      if (treeOnly != null) 'tree_only': treeOnly,
      if (createdAt != null) 'created_at': createdAt,
      if (gender != null) 'gender': gender,
      if (notes != null) 'notes': notes,
      if (grampsRef != null) 'gramps_ref': grampsRef,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? nickname,
    Value<DateTime?>? birthDate,
    Value<bool>? deceased,
    Value<String?>? photoPath,
    Value<bool>? treeOnly,
    Value<DateTime>? createdAt,
    Value<String?>? gender,
    Value<String?>? notes,
    Value<String?>? grampsRef,
    Value<int>? rowid,
  }) {
    return PersonsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      birthDate: birthDate ?? this.birthDate,
      deceased: deceased ?? this.deceased,
      photoPath: photoPath ?? this.photoPath,
      treeOnly: treeOnly ?? this.treeOnly,
      createdAt: createdAt ?? this.createdAt,
      gender: gender ?? this.gender,
      notes: notes ?? this.notes,
      grampsRef: grampsRef ?? this.grampsRef,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (deceased.present) {
      map['deceased'] = Variable<bool>(deceased.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (treeOnly.present) {
      map['tree_only'] = Variable<bool>(treeOnly.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (grampsRef.present) {
      map['gramps_ref'] = Variable<String>(grampsRef.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('birthDate: $birthDate, ')
          ..write('deceased: $deceased, ')
          ..write('photoPath: $photoPath, ')
          ..write('treeOnly: $treeOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('gender: $gender, ')
          ..write('notes: $notes, ')
          ..write('grampsRef: $grampsRef, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrivateDetailsTable extends PrivateDetails
    with TableInfo<$PrivateDetailsTable, PrivateDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrivateDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allergiesMeta = const VerificationMeta(
    'allergies',
  );
  @override
  late final GeneratedColumn<String> allergies = GeneratedColumn<String>(
    'allergies',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizesMeta = const VerificationMeta('sizes');
  @override
  late final GeneratedColumn<String> sizes = GeneratedColumn<String>(
    'sizes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    personId,
    allergies,
    sizes,
    address,
    phone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'private_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrivateDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('allergies')) {
      context.handle(
        _allergiesMeta,
        allergies.isAcceptableOrUnknown(data['allergies']!, _allergiesMeta),
      );
    }
    if (data.containsKey('sizes')) {
      context.handle(
        _sizesMeta,
        sizes.isAcceptableOrUnknown(data['sizes']!, _sizesMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId};
  @override
  PrivateDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrivateDetail(
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      allergies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergies'],
      ),
      sizes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sizes'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
    );
  }

  @override
  $PrivateDetailsTable createAlias(String alias) {
    return $PrivateDetailsTable(attachedDatabase, alias);
  }
}

class PrivateDetail extends DataClass implements Insertable<PrivateDetail> {
  final String personId;
  final String? allergies;
  final String? sizes;
  final String? address;
  final String? phone;
  const PrivateDetail({
    required this.personId,
    this.allergies,
    this.sizes,
    this.address,
    this.phone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_id'] = Variable<String>(personId);
    if (!nullToAbsent || allergies != null) {
      map['allergies'] = Variable<String>(allergies);
    }
    if (!nullToAbsent || sizes != null) {
      map['sizes'] = Variable<String>(sizes);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    return map;
  }

  PrivateDetailsCompanion toCompanion(bool nullToAbsent) {
    return PrivateDetailsCompanion(
      personId: Value(personId),
      allergies: allergies == null && nullToAbsent
          ? const Value.absent()
          : Value(allergies),
      sizes: sizes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizes),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
    );
  }

  factory PrivateDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrivateDetail(
      personId: serializer.fromJson<String>(json['personId']),
      allergies: serializer.fromJson<String?>(json['allergies']),
      sizes: serializer.fromJson<String?>(json['sizes']),
      address: serializer.fromJson<String?>(json['address']),
      phone: serializer.fromJson<String?>(json['phone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personId': serializer.toJson<String>(personId),
      'allergies': serializer.toJson<String?>(allergies),
      'sizes': serializer.toJson<String?>(sizes),
      'address': serializer.toJson<String?>(address),
      'phone': serializer.toJson<String?>(phone),
    };
  }

  PrivateDetail copyWith({
    String? personId,
    Value<String?> allergies = const Value.absent(),
    Value<String?> sizes = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> phone = const Value.absent(),
  }) => PrivateDetail(
    personId: personId ?? this.personId,
    allergies: allergies.present ? allergies.value : this.allergies,
    sizes: sizes.present ? sizes.value : this.sizes,
    address: address.present ? address.value : this.address,
    phone: phone.present ? phone.value : this.phone,
  );
  PrivateDetail copyWithCompanion(PrivateDetailsCompanion data) {
    return PrivateDetail(
      personId: data.personId.present ? data.personId.value : this.personId,
      allergies: data.allergies.present ? data.allergies.value : this.allergies,
      sizes: data.sizes.present ? data.sizes.value : this.sizes,
      address: data.address.present ? data.address.value : this.address,
      phone: data.phone.present ? data.phone.value : this.phone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrivateDetail(')
          ..write('personId: $personId, ')
          ..write('allergies: $allergies, ')
          ..write('sizes: $sizes, ')
          ..write('address: $address, ')
          ..write('phone: $phone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(personId, allergies, sizes, address, phone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrivateDetail &&
          other.personId == this.personId &&
          other.allergies == this.allergies &&
          other.sizes == this.sizes &&
          other.address == this.address &&
          other.phone == this.phone);
}

class PrivateDetailsCompanion extends UpdateCompanion<PrivateDetail> {
  final Value<String> personId;
  final Value<String?> allergies;
  final Value<String?> sizes;
  final Value<String?> address;
  final Value<String?> phone;
  final Value<int> rowid;
  const PrivateDetailsCompanion({
    this.personId = const Value.absent(),
    this.allergies = const Value.absent(),
    this.sizes = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrivateDetailsCompanion.insert({
    required String personId,
    this.allergies = const Value.absent(),
    this.sizes = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : personId = Value(personId);
  static Insertable<PrivateDetail> custom({
    Expression<String>? personId,
    Expression<String>? allergies,
    Expression<String>? sizes,
    Expression<String>? address,
    Expression<String>? phone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personId != null) 'person_id': personId,
      if (allergies != null) 'allergies': allergies,
      if (sizes != null) 'sizes': sizes,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrivateDetailsCompanion copyWith({
    Value<String>? personId,
    Value<String?>? allergies,
    Value<String?>? sizes,
    Value<String?>? address,
    Value<String?>? phone,
    Value<int>? rowid,
  }) {
    return PrivateDetailsCompanion(
      personId: personId ?? this.personId,
      allergies: allergies ?? this.allergies,
      sizes: sizes ?? this.sizes,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (allergies.present) {
      map['allergies'] = Variable<String>(allergies.value);
    }
    if (sizes.present) {
      map['sizes'] = Variable<String>(sizes.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrivateDetailsCompanion(')
          ..write('personId: $personId, ')
          ..write('allergies: $allergies, ')
          ..write('sizes: $sizes, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, AppUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, personId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class AppUser extends DataClass implements Insertable<AppUser> {
  final String id;
  final String personId;
  final DateTime createdAt;
  const AppUser({
    required this.id,
    required this.personId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      personId: Value(personId),
      createdAt: Value(createdAt),
    );
  }

  factory AppUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppUser(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AppUser copyWith({String? id, String? personId, DateTime? createdAt}) =>
      AppUser(
        id: id ?? this.id,
        personId: personId ?? this.personId,
        createdAt: createdAt ?? this.createdAt,
      );
  AppUser copyWithCompanion(UsersCompanion data) {
    return AppUser(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppUser(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppUser &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<AppUser> {
  final Value<String> id;
  final Value<String> personId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String personId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId),
       createdAt = Value(createdAt);
  static Insertable<AppUser> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembershipsTable extends Memberships
    with TableInfo<$MembershipsTable, Membership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftAtMeta = const VerificationMeta('leftAt');
  @override
  late final GeneratedColumn<DateTime> leftAt = GeneratedColumn<DateTime>(
    'left_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    familyId,
    role,
    joinedAt,
    leftAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<Membership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('left_at')) {
      context.handle(
        _leftAtMeta,
        leftAt.isAcceptableOrUnknown(data['left_at']!, _leftAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Membership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Membership(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_at'],
      )!,
      leftAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}left_at'],
      ),
    );
  }

  @override
  $MembershipsTable createAlias(String alias) {
    return $MembershipsTable(attachedDatabase, alias);
  }
}

class Membership extends DataClass implements Insertable<Membership> {
  final String id;
  final String personId;
  final String familyId;
  final String role;
  final DateTime joinedAt;
  final DateTime? leftAt;
  const Membership({
    required this.id,
    required this.personId,
    required this.familyId,
    required this.role,
    required this.joinedAt,
    this.leftAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['family_id'] = Variable<String>(familyId);
    map['role'] = Variable<String>(role);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    if (!nullToAbsent || leftAt != null) {
      map['left_at'] = Variable<DateTime>(leftAt);
    }
    return map;
  }

  MembershipsCompanion toCompanion(bool nullToAbsent) {
    return MembershipsCompanion(
      id: Value(id),
      personId: Value(personId),
      familyId: Value(familyId),
      role: Value(role),
      joinedAt: Value(joinedAt),
      leftAt: leftAt == null && nullToAbsent
          ? const Value.absent()
          : Value(leftAt),
    );
  }

  factory Membership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Membership(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      familyId: serializer.fromJson<String>(json['familyId']),
      role: serializer.fromJson<String>(json['role']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      leftAt: serializer.fromJson<DateTime?>(json['leftAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'familyId': serializer.toJson<String>(familyId),
      'role': serializer.toJson<String>(role),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'leftAt': serializer.toJson<DateTime?>(leftAt),
    };
  }

  Membership copyWith({
    String? id,
    String? personId,
    String? familyId,
    String? role,
    DateTime? joinedAt,
    Value<DateTime?> leftAt = const Value.absent(),
  }) => Membership(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    familyId: familyId ?? this.familyId,
    role: role ?? this.role,
    joinedAt: joinedAt ?? this.joinedAt,
    leftAt: leftAt.present ? leftAt.value : this.leftAt,
  );
  Membership copyWithCompanion(MembershipsCompanion data) {
    return Membership(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      role: data.role.present ? data.role.value : this.role,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      leftAt: data.leftAt.present ? data.leftAt.value : this.leftAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Membership(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('familyId: $familyId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('leftAt: $leftAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personId, familyId, role, joinedAt, leftAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Membership &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.familyId == this.familyId &&
          other.role == this.role &&
          other.joinedAt == this.joinedAt &&
          other.leftAt == this.leftAt);
}

class MembershipsCompanion extends UpdateCompanion<Membership> {
  final Value<String> id;
  final Value<String> personId;
  final Value<String> familyId;
  final Value<String> role;
  final Value<DateTime> joinedAt;
  final Value<DateTime?> leftAt;
  final Value<int> rowid;
  const MembershipsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.familyId = const Value.absent(),
    this.role = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.leftAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembershipsCompanion.insert({
    required String id,
    required String personId,
    required String familyId,
    required String role,
    required DateTime joinedAt,
    this.leftAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId),
       familyId = Value(familyId),
       role = Value(role),
       joinedAt = Value(joinedAt);
  static Insertable<Membership> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<String>? familyId,
    Expression<String>? role,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? leftAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (familyId != null) 'family_id': familyId,
      if (role != null) 'role': role,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (leftAt != null) 'left_at': leftAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembershipsCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<String>? familyId,
    Value<String>? role,
    Value<DateTime>? joinedAt,
    Value<DateTime?>? leftAt,
    Value<int>? rowid,
  }) {
    return MembershipsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      familyId: familyId ?? this.familyId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (leftAt.present) {
      map['left_at'] = Variable<DateTime>(leftAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembershipsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('familyId: $familyId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('leftAt: $leftAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuardianshipsTable extends Guardianships
    with TableInfo<$GuardianshipsTable, Guardianship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuardianshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _guardianIdMeta = const VerificationMeta(
    'guardianId',
  );
  @override
  late final GeneratedColumn<String> guardianId = GeneratedColumn<String>(
    'guardian_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wardIdMeta = const VerificationMeta('wardId');
  @override
  late final GeneratedColumn<String> wardId = GeneratedColumn<String>(
    'ward_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [guardianId, wardId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guardianships';
  @override
  VerificationContext validateIntegrity(
    Insertable<Guardianship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('guardian_id')) {
      context.handle(
        _guardianIdMeta,
        guardianId.isAcceptableOrUnknown(data['guardian_id']!, _guardianIdMeta),
      );
    } else if (isInserting) {
      context.missing(_guardianIdMeta);
    }
    if (data.containsKey('ward_id')) {
      context.handle(
        _wardIdMeta,
        wardId.isAcceptableOrUnknown(data['ward_id']!, _wardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wardIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {guardianId, wardId};
  @override
  Guardianship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Guardianship(
      guardianId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guardian_id'],
      )!,
      wardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ward_id'],
      )!,
    );
  }

  @override
  $GuardianshipsTable createAlias(String alias) {
    return $GuardianshipsTable(attachedDatabase, alias);
  }
}

class Guardianship extends DataClass implements Insertable<Guardianship> {
  final String guardianId;
  final String wardId;
  const Guardianship({required this.guardianId, required this.wardId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['guardian_id'] = Variable<String>(guardianId);
    map['ward_id'] = Variable<String>(wardId);
    return map;
  }

  GuardianshipsCompanion toCompanion(bool nullToAbsent) {
    return GuardianshipsCompanion(
      guardianId: Value(guardianId),
      wardId: Value(wardId),
    );
  }

  factory Guardianship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Guardianship(
      guardianId: serializer.fromJson<String>(json['guardianId']),
      wardId: serializer.fromJson<String>(json['wardId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'guardianId': serializer.toJson<String>(guardianId),
      'wardId': serializer.toJson<String>(wardId),
    };
  }

  Guardianship copyWith({String? guardianId, String? wardId}) => Guardianship(
    guardianId: guardianId ?? this.guardianId,
    wardId: wardId ?? this.wardId,
  );
  Guardianship copyWithCompanion(GuardianshipsCompanion data) {
    return Guardianship(
      guardianId: data.guardianId.present
          ? data.guardianId.value
          : this.guardianId,
      wardId: data.wardId.present ? data.wardId.value : this.wardId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Guardianship(')
          ..write('guardianId: $guardianId, ')
          ..write('wardId: $wardId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(guardianId, wardId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Guardianship &&
          other.guardianId == this.guardianId &&
          other.wardId == this.wardId);
}

class GuardianshipsCompanion extends UpdateCompanion<Guardianship> {
  final Value<String> guardianId;
  final Value<String> wardId;
  final Value<int> rowid;
  const GuardianshipsCompanion({
    this.guardianId = const Value.absent(),
    this.wardId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuardianshipsCompanion.insert({
    required String guardianId,
    required String wardId,
    this.rowid = const Value.absent(),
  }) : guardianId = Value(guardianId),
       wardId = Value(wardId);
  static Insertable<Guardianship> custom({
    Expression<String>? guardianId,
    Expression<String>? wardId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (guardianId != null) 'guardian_id': guardianId,
      if (wardId != null) 'ward_id': wardId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuardianshipsCompanion copyWith({
    Value<String>? guardianId,
    Value<String>? wardId,
    Value<int>? rowid,
  }) {
    return GuardianshipsCompanion(
      guardianId: guardianId ?? this.guardianId,
      wardId: wardId ?? this.wardId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (guardianId.present) {
      map['guardian_id'] = Variable<String>(guardianId.value);
    }
    if (wardId.present) {
      map['ward_id'] = Variable<String>(wardId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuardianshipsCompanion(')
          ..write('guardianId: $guardianId, ')
          ..write('wardId: $wardId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _isThisDeviceMeta = const VerificationMeta(
    'isThisDevice',
  );
  @override
  late final GeneratedColumn<bool> isThisDevice = GeneratedColumn<bool>(
    'is_this_device',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_this_device" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, isThisDevice, lastSyncAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_this_device')) {
      context.handle(
        _isThisDeviceMeta,
        isThisDevice.isAcceptableOrUnknown(
          data['is_this_device']!,
          _isThisDeviceMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isThisDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_this_device'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class Device extends DataClass implements Insertable<Device> {
  final String id;
  final String name;
  final bool isThisDevice;
  final DateTime? lastSyncAt;
  const Device({
    required this.id,
    required this.name,
    required this.isThisDevice,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_this_device'] = Variable<bool>(isThisDevice);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      name: Value(name),
      isThisDevice: Value(isThisDevice),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isThisDevice: serializer.fromJson<bool>(json['isThisDevice']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isThisDevice': serializer.toJson<bool>(isThisDevice),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
    };
  }

  Device copyWith({
    String? id,
    String? name,
    bool? isThisDevice,
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => Device(
    id: id ?? this.id,
    name: name ?? this.name,
    isThisDevice: isThisDevice ?? this.isThisDevice,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isThisDevice: data.isThisDevice.present
          ? data.isThisDevice.value
          : this.isThisDevice,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isThisDevice: $isThisDevice, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isThisDevice, lastSyncAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.id == this.id &&
          other.name == this.name &&
          other.isThisDevice == this.isThisDevice &&
          other.lastSyncAt == this.lastSyncAt);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isThisDevice;
  final Value<DateTime?> lastSyncAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isThisDevice = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String id,
    required String name,
    this.isThisDevice = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Device> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isThisDevice,
    Expression<DateTime>? lastSyncAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isThisDevice != null) 'is_this_device': isThisDevice,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isThisDevice,
    Value<DateTime?>? lastSyncAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isThisDevice: isThisDevice ?? this.isThisDevice,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isThisDevice.present) {
      map['is_this_device'] = Variable<bool>(isThisDevice.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isThisDevice: $isThisDevice, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PostsTable extends Posts with TableInfo<$PostsTable, Post> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _memoryDateMeta = const VerificationMeta(
    'memoryDate',
  );
  @override
  late final GeneratedColumn<DateTime> memoryDate = GeneratedColumn<DateTime>(
    'memory_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datePrecisionMeta = const VerificationMeta(
    'datePrecision',
  );
  @override
  late final GeneratedColumn<String> datePrecision = GeneratedColumn<String>(
    'date_precision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    authorMembershipId,
    body,
    memoryDate,
    publishedAt,
    editedAt,
    deletedAt,
    datePrecision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Post> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('memory_date')) {
      context.handle(
        _memoryDateMeta,
        memoryDate.isAcceptableOrUnknown(data['memory_date']!, _memoryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_memoryDateMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('date_precision')) {
      context.handle(
        _datePrecisionMeta,
        datePrecision.isAcceptableOrUnknown(
          data['date_precision']!,
          _datePrecisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Post map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Post(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      memoryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}memory_date'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      datePrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_precision'],
      ),
    );
  }

  @override
  $PostsTable createAlias(String alias) {
    return $PostsTable(attachedDatabase, alias);
  }
}

class Post extends DataClass implements Insertable<Post> {
  final String id;
  final String familyId;
  final String authorMembershipId;
  final String body;
  final DateTime memoryDate;
  final DateTime publishedAt;
  final DateTime? editedAt;
  final DateTime? deletedAt;
  final String? datePrecision;
  const Post({
    required this.id,
    required this.familyId,
    required this.authorMembershipId,
    required this.body,
    required this.memoryDate,
    required this.publishedAt,
    this.editedAt,
    this.deletedAt,
    this.datePrecision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['body'] = Variable<String>(body);
    map['memory_date'] = Variable<DateTime>(memoryDate);
    map['published_at'] = Variable<DateTime>(publishedAt);
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || datePrecision != null) {
      map['date_precision'] = Variable<String>(datePrecision);
    }
    return map;
  }

  PostsCompanion toCompanion(bool nullToAbsent) {
    return PostsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      authorMembershipId: Value(authorMembershipId),
      body: Value(body),
      memoryDate: Value(memoryDate),
      publishedAt: Value(publishedAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      datePrecision: datePrecision == null && nullToAbsent
          ? const Value.absent()
          : Value(datePrecision),
    );
  }

  factory Post.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Post(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      body: serializer.fromJson<String>(json['body']),
      memoryDate: serializer.fromJson<DateTime>(json['memoryDate']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      datePrecision: serializer.fromJson<String?>(json['datePrecision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'body': serializer.toJson<String>(body),
      'memoryDate': serializer.toJson<DateTime>(memoryDate),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'datePrecision': serializer.toJson<String?>(datePrecision),
    };
  }

  Post copyWith({
    String? id,
    String? familyId,
    String? authorMembershipId,
    String? body,
    DateTime? memoryDate,
    DateTime? publishedAt,
    Value<DateTime?> editedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> datePrecision = const Value.absent(),
  }) => Post(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    body: body ?? this.body,
    memoryDate: memoryDate ?? this.memoryDate,
    publishedAt: publishedAt ?? this.publishedAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    datePrecision: datePrecision.present
        ? datePrecision.value
        : this.datePrecision,
  );
  Post copyWithCompanion(PostsCompanion data) {
    return Post(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      body: data.body.present ? data.body.value : this.body,
      memoryDate: data.memoryDate.present
          ? data.memoryDate.value
          : this.memoryDate,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      datePrecision: data.datePrecision.present
          ? data.datePrecision.value
          : this.datePrecision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Post(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('memoryDate: $memoryDate, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('datePrecision: $datePrecision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    authorMembershipId,
    body,
    memoryDate,
    publishedAt,
    editedAt,
    deletedAt,
    datePrecision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Post &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.body == this.body &&
          other.memoryDate == this.memoryDate &&
          other.publishedAt == this.publishedAt &&
          other.editedAt == this.editedAt &&
          other.deletedAt == this.deletedAt &&
          other.datePrecision == this.datePrecision);
}

class PostsCompanion extends UpdateCompanion<Post> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> authorMembershipId;
  final Value<String> body;
  final Value<DateTime> memoryDate;
  final Value<DateTime> publishedAt;
  final Value<DateTime?> editedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> datePrecision;
  final Value<int> rowid;
  const PostsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.body = const Value.absent(),
    this.memoryDate = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostsCompanion.insert({
    required String id,
    required String familyId,
    required String authorMembershipId,
    this.body = const Value.absent(),
    required DateTime memoryDate,
    required DateTime publishedAt,
    this.editedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       authorMembershipId = Value(authorMembershipId),
       memoryDate = Value(memoryDate),
       publishedAt = Value(publishedAt);
  static Insertable<Post> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? authorMembershipId,
    Expression<String>? body,
    Expression<DateTime>? memoryDate,
    Expression<DateTime>? publishedAt,
    Expression<DateTime>? editedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? datePrecision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (body != null) 'body': body,
      if (memoryDate != null) 'memory_date': memoryDate,
      if (publishedAt != null) 'published_at': publishedAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (datePrecision != null) 'date_precision': datePrecision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? authorMembershipId,
    Value<String>? body,
    Value<DateTime>? memoryDate,
    Value<DateTime>? publishedAt,
    Value<DateTime?>? editedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? datePrecision,
    Value<int>? rowid,
  }) {
    return PostsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      body: body ?? this.body,
      memoryDate: memoryDate ?? this.memoryDate,
      publishedAt: publishedAt ?? this.publishedAt,
      editedAt: editedAt ?? this.editedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      datePrecision: datePrecision ?? this.datePrecision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (memoryDate.present) {
      map['memory_date'] = Variable<DateTime>(memoryDate.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (datePrecision.present) {
      map['date_precision'] = Variable<String>(datePrecision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('memoryDate: $memoryDate, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaFilesTable extends MediaFiles
    with TableInfo<$MediaFilesTable, MediaFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memoryDateMeta = const VerificationMeta(
    'memoryDate',
  );
  @override
  late final GeneratedColumn<DateTime> memoryDate = GeneratedColumn<DateTime>(
    'memory_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalPathMeta = const VerificationMeta(
    'originalPath',
  );
  @override
  late final GeneratedColumn<String> originalPath = GeneratedColumn<String>(
    'original_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbPathMeta = const VerificationMeta(
    'thumbPath',
  );
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
    'thumb_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datePrecisionMeta = const VerificationMeta(
    'datePrecision',
  );
  @override
  late final GeneratedColumn<String> datePrecision = GeneratedColumn<String>(
    'date_precision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    authorMembershipId,
    sha256,
    mimeType,
    sizeBytes,
    capturedAt,
    memoryDate,
    createdAt,
    originalPath,
    thumbPath,
    deletedAt,
    datePrecision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    }
    if (data.containsKey('memory_date')) {
      context.handle(
        _memoryDateMeta,
        memoryDate.isAcceptableOrUnknown(data['memory_date']!, _memoryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_memoryDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('original_path')) {
      context.handle(
        _originalPathMeta,
        originalPath.isAcceptableOrUnknown(
          data['original_path']!,
          _originalPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalPathMeta);
    }
    if (data.containsKey('thumb_path')) {
      context.handle(
        _thumbPathMeta,
        thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta),
      );
    } else if (isInserting) {
      context.missing(_thumbPathMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('date_precision')) {
      context.handle(
        _datePrecisionMeta,
        datePrecision.isAcceptableOrUnknown(
          data['date_precision']!,
          _datePrecisionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      ),
      memoryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}memory_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      originalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_path'],
      )!,
      thumbPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_path'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      datePrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_precision'],
      ),
    );
  }

  @override
  $MediaFilesTable createAlias(String alias) {
    return $MediaFilesTable(attachedDatabase, alias);
  }
}

class MediaFile extends DataClass implements Insertable<MediaFile> {
  final String id;
  final String familyId;
  final String authorMembershipId;
  final String sha256;
  final String mimeType;
  final int sizeBytes;
  final DateTime? capturedAt;
  final DateTime memoryDate;
  final DateTime createdAt;
  final String originalPath;
  final String thumbPath;
  final DateTime? deletedAt;
  final String? datePrecision;
  const MediaFile({
    required this.id,
    required this.familyId,
    required this.authorMembershipId,
    required this.sha256,
    required this.mimeType,
    required this.sizeBytes,
    this.capturedAt,
    required this.memoryDate,
    required this.createdAt,
    required this.originalPath,
    required this.thumbPath,
    this.deletedAt,
    this.datePrecision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['sha256'] = Variable<String>(sha256);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || capturedAt != null) {
      map['captured_at'] = Variable<DateTime>(capturedAt);
    }
    map['memory_date'] = Variable<DateTime>(memoryDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['original_path'] = Variable<String>(originalPath);
    map['thumb_path'] = Variable<String>(thumbPath);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || datePrecision != null) {
      map['date_precision'] = Variable<String>(datePrecision);
    }
    return map;
  }

  MediaFilesCompanion toCompanion(bool nullToAbsent) {
    return MediaFilesCompanion(
      id: Value(id),
      familyId: Value(familyId),
      authorMembershipId: Value(authorMembershipId),
      sha256: Value(sha256),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      capturedAt: capturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(capturedAt),
      memoryDate: Value(memoryDate),
      createdAt: Value(createdAt),
      originalPath: Value(originalPath),
      thumbPath: Value(thumbPath),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      datePrecision: datePrecision == null && nullToAbsent
          ? const Value.absent()
          : Value(datePrecision),
    );
  }

  factory MediaFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaFile(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      sha256: serializer.fromJson<String>(json['sha256']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      capturedAt: serializer.fromJson<DateTime?>(json['capturedAt']),
      memoryDate: serializer.fromJson<DateTime>(json['memoryDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      originalPath: serializer.fromJson<String>(json['originalPath']),
      thumbPath: serializer.fromJson<String>(json['thumbPath']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      datePrecision: serializer.fromJson<String?>(json['datePrecision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'sha256': serializer.toJson<String>(sha256),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'capturedAt': serializer.toJson<DateTime?>(capturedAt),
      'memoryDate': serializer.toJson<DateTime>(memoryDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'originalPath': serializer.toJson<String>(originalPath),
      'thumbPath': serializer.toJson<String>(thumbPath),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'datePrecision': serializer.toJson<String?>(datePrecision),
    };
  }

  MediaFile copyWith({
    String? id,
    String? familyId,
    String? authorMembershipId,
    String? sha256,
    String? mimeType,
    int? sizeBytes,
    Value<DateTime?> capturedAt = const Value.absent(),
    DateTime? memoryDate,
    DateTime? createdAt,
    String? originalPath,
    String? thumbPath,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> datePrecision = const Value.absent(),
  }) => MediaFile(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    sha256: sha256 ?? this.sha256,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    capturedAt: capturedAt.present ? capturedAt.value : this.capturedAt,
    memoryDate: memoryDate ?? this.memoryDate,
    createdAt: createdAt ?? this.createdAt,
    originalPath: originalPath ?? this.originalPath,
    thumbPath: thumbPath ?? this.thumbPath,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    datePrecision: datePrecision.present
        ? datePrecision.value
        : this.datePrecision,
  );
  MediaFile copyWithCompanion(MediaFilesCompanion data) {
    return MediaFile(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      memoryDate: data.memoryDate.present
          ? data.memoryDate.value
          : this.memoryDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      originalPath: data.originalPath.present
          ? data.originalPath.value
          : this.originalPath,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      datePrecision: data.datePrecision.present
          ? data.datePrecision.value
          : this.datePrecision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaFile(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('sha256: $sha256, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('memoryDate: $memoryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('originalPath: $originalPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('datePrecision: $datePrecision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    authorMembershipId,
    sha256,
    mimeType,
    sizeBytes,
    capturedAt,
    memoryDate,
    createdAt,
    originalPath,
    thumbPath,
    deletedAt,
    datePrecision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaFile &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.sha256 == this.sha256 &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.capturedAt == this.capturedAt &&
          other.memoryDate == this.memoryDate &&
          other.createdAt == this.createdAt &&
          other.originalPath == this.originalPath &&
          other.thumbPath == this.thumbPath &&
          other.deletedAt == this.deletedAt &&
          other.datePrecision == this.datePrecision);
}

class MediaFilesCompanion extends UpdateCompanion<MediaFile> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> authorMembershipId;
  final Value<String> sha256;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<DateTime?> capturedAt;
  final Value<DateTime> memoryDate;
  final Value<DateTime> createdAt;
  final Value<String> originalPath;
  final Value<String> thumbPath;
  final Value<DateTime?> deletedAt;
  final Value<String?> datePrecision;
  final Value<int> rowid;
  const MediaFilesCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.memoryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.originalPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaFilesCompanion.insert({
    required String id,
    required String familyId,
    required String authorMembershipId,
    required String sha256,
    required String mimeType,
    required int sizeBytes,
    this.capturedAt = const Value.absent(),
    required DateTime memoryDate,
    required DateTime createdAt,
    required String originalPath,
    required String thumbPath,
    this.deletedAt = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       authorMembershipId = Value(authorMembershipId),
       sha256 = Value(sha256),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes),
       memoryDate = Value(memoryDate),
       createdAt = Value(createdAt),
       originalPath = Value(originalPath),
       thumbPath = Value(thumbPath);
  static Insertable<MediaFile> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? authorMembershipId,
    Expression<String>? sha256,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<DateTime>? capturedAt,
    Expression<DateTime>? memoryDate,
    Expression<DateTime>? createdAt,
    Expression<String>? originalPath,
    Expression<String>? thumbPath,
    Expression<DateTime>? deletedAt,
    Expression<String>? datePrecision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (sha256 != null) 'sha256': sha256,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (memoryDate != null) 'memory_date': memoryDate,
      if (createdAt != null) 'created_at': createdAt,
      if (originalPath != null) 'original_path': originalPath,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (datePrecision != null) 'date_precision': datePrecision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaFilesCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? authorMembershipId,
    Value<String>? sha256,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<DateTime?>? capturedAt,
    Value<DateTime>? memoryDate,
    Value<DateTime>? createdAt,
    Value<String>? originalPath,
    Value<String>? thumbPath,
    Value<DateTime?>? deletedAt,
    Value<String?>? datePrecision,
    Value<int>? rowid,
  }) {
    return MediaFilesCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      sha256: sha256 ?? this.sha256,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      memoryDate: memoryDate ?? this.memoryDate,
      createdAt: createdAt ?? this.createdAt,
      originalPath: originalPath ?? this.originalPath,
      thumbPath: thumbPath ?? this.thumbPath,
      deletedAt: deletedAt ?? this.deletedAt,
      datePrecision: datePrecision ?? this.datePrecision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (memoryDate.present) {
      map['memory_date'] = Variable<DateTime>(memoryDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (originalPath.present) {
      map['original_path'] = Variable<String>(originalPath.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (datePrecision.present) {
      map['date_precision'] = Variable<String>(datePrecision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaFilesCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('sha256: $sha256, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('memoryDate: $memoryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('originalPath: $originalPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PostMediaTable extends PostMedia
    with TableInfo<$PostMediaTable, PostMediaLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [postId, mediaId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'post_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<PostMediaLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId, mediaId};
  @override
  PostMediaLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostMediaLink(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PostMediaTable createAlias(String alias) {
    return $PostMediaTable(attachedDatabase, alias);
  }
}

class PostMediaLink extends DataClass implements Insertable<PostMediaLink> {
  final String postId;
  final String mediaId;
  final int position;
  const PostMediaLink({
    required this.postId,
    required this.mediaId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    return map;
  }

  PostMediaCompanion toCompanion(bool nullToAbsent) {
    return PostMediaCompanion(
      postId: Value(postId),
      mediaId: Value(mediaId),
      position: Value(position),
    );
  }

  factory PostMediaLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostMediaLink(
      postId: serializer.fromJson<String>(json['postId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'mediaId': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
    };
  }

  PostMediaLink copyWith({String? postId, String? mediaId, int? position}) =>
      PostMediaLink(
        postId: postId ?? this.postId,
        mediaId: mediaId ?? this.mediaId,
        position: position ?? this.position,
      );
  PostMediaLink copyWithCompanion(PostMediaCompanion data) {
    return PostMediaLink(
      postId: data.postId.present ? data.postId.value : this.postId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostMediaLink(')
          ..write('postId: $postId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(postId, mediaId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostMediaLink &&
          other.postId == this.postId &&
          other.mediaId == this.mediaId &&
          other.position == this.position);
}

class PostMediaCompanion extends UpdateCompanion<PostMediaLink> {
  final Value<String> postId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<int> rowid;
  const PostMediaCompanion({
    this.postId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostMediaCompanion.insert({
    required String postId,
    required String mediaId,
    required int position,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       mediaId = Value(mediaId),
       position = Value(position);
  static Insertable<PostMediaLink> custom({
    Expression<String>? postId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostMediaCompanion copyWith({
    Value<String>? postId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return PostMediaCompanion(
      postId: postId ?? this.postId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostMediaCompanion(')
          ..write('postId: $postId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileLocationsTable extends FileLocations
    with TableInfo<$FileLocationsTable, FileLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mediaId, deviceId, verifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<FileLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId, deviceId};
  @override
  FileLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileLocation(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      )!,
    );
  }

  @override
  $FileLocationsTable createAlias(String alias) {
    return $FileLocationsTable(attachedDatabase, alias);
  }
}

class FileLocation extends DataClass implements Insertable<FileLocation> {
  final String mediaId;
  final String deviceId;
  final DateTime verifiedAt;
  const FileLocation({
    required this.mediaId,
    required this.deviceId,
    required this.verifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['device_id'] = Variable<String>(deviceId);
    map['verified_at'] = Variable<DateTime>(verifiedAt);
    return map;
  }

  FileLocationsCompanion toCompanion(bool nullToAbsent) {
    return FileLocationsCompanion(
      mediaId: Value(mediaId),
      deviceId: Value(deviceId),
      verifiedAt: Value(verifiedAt),
    );
  }

  factory FileLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileLocation(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      verifiedAt: serializer.fromJson<DateTime>(json['verifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'deviceId': serializer.toJson<String>(deviceId),
      'verifiedAt': serializer.toJson<DateTime>(verifiedAt),
    };
  }

  FileLocation copyWith({
    String? mediaId,
    String? deviceId,
    DateTime? verifiedAt,
  }) => FileLocation(
    mediaId: mediaId ?? this.mediaId,
    deviceId: deviceId ?? this.deviceId,
    verifiedAt: verifiedAt ?? this.verifiedAt,
  );
  FileLocation copyWithCompanion(FileLocationsCompanion data) {
    return FileLocation(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileLocation(')
          ..write('mediaId: $mediaId, ')
          ..write('deviceId: $deviceId, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, deviceId, verifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileLocation &&
          other.mediaId == this.mediaId &&
          other.deviceId == this.deviceId &&
          other.verifiedAt == this.verifiedAt);
}

class FileLocationsCompanion extends UpdateCompanion<FileLocation> {
  final Value<String> mediaId;
  final Value<String> deviceId;
  final Value<DateTime> verifiedAt;
  final Value<int> rowid;
  const FileLocationsCompanion({
    this.mediaId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileLocationsCompanion.insert({
    required String mediaId,
    required String deviceId,
    required DateTime verifiedAt,
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       deviceId = Value(deviceId),
       verifiedAt = Value(verifiedAt);
  static Insertable<FileLocation> custom({
    Expression<String>? mediaId,
    Expression<String>? deviceId,
    Expression<DateTime>? verifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (deviceId != null) 'device_id': deviceId,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileLocationsCompanion copyWith({
    Value<String>? mediaId,
    Value<String>? deviceId,
    Value<DateTime>? verifiedAt,
    Value<int>? rowid,
  }) {
    return FileLocationsCompanion(
      mediaId: mediaId ?? this.mediaId,
      deviceId: deviceId ?? this.deviceId,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileLocationsCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('deviceId: $deviceId, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumsTable extends Albums with TableInfo<$AlbumsTable, Album> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collaborativeMeta = const VerificationMeta(
    'collaborative',
  );
  @override
  late final GeneratedColumn<bool> collaborative = GeneratedColumn<bool>(
    'collaborative',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("collaborative" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortModeMeta = const VerificationMeta(
    'sortMode',
  );
  @override
  late final GeneratedColumn<String> sortMode = GeneratedColumn<String>(
    'sort_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('date'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    authorMembershipId,
    title,
    collaborative,
    sortMode,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<Album> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('collaborative')) {
      context.handle(
        _collaborativeMeta,
        collaborative.isAcceptableOrUnknown(
          data['collaborative']!,
          _collaborativeMeta,
        ),
      );
    }
    if (data.containsKey('sort_mode')) {
      context.handle(
        _sortModeMeta,
        sortMode.isAcceptableOrUnknown(data['sort_mode']!, _sortModeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Album map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Album(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      collaborative: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}collaborative'],
      )!,
      sortMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_mode'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AlbumsTable createAlias(String alias) {
    return $AlbumsTable(attachedDatabase, alias);
  }
}

class Album extends DataClass implements Insertable<Album> {
  final String id;
  final String familyId;
  final String authorMembershipId;
  final String title;
  final bool collaborative;
  final String sortMode;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const Album({
    required this.id,
    required this.familyId,
    required this.authorMembershipId,
    required this.title,
    required this.collaborative,
    required this.sortMode,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['title'] = Variable<String>(title);
    map['collaborative'] = Variable<bool>(collaborative);
    map['sort_mode'] = Variable<String>(sortMode);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      authorMembershipId: Value(authorMembershipId),
      title: Value(title),
      collaborative: Value(collaborative),
      sortMode: Value(sortMode),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Album.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Album(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      title: serializer.fromJson<String>(json['title']),
      collaborative: serializer.fromJson<bool>(json['collaborative']),
      sortMode: serializer.fromJson<String>(json['sortMode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'title': serializer.toJson<String>(title),
      'collaborative': serializer.toJson<bool>(collaborative),
      'sortMode': serializer.toJson<String>(sortMode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Album copyWith({
    String? id,
    String? familyId,
    String? authorMembershipId,
    String? title,
    bool? collaborative,
    String? sortMode,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Album(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    title: title ?? this.title,
    collaborative: collaborative ?? this.collaborative,
    sortMode: sortMode ?? this.sortMode,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      title: data.title.present ? data.title.value : this.title,
      collaborative: data.collaborative.present
          ? data.collaborative.value
          : this.collaborative,
      sortMode: data.sortMode.present ? data.sortMode.value : this.sortMode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('collaborative: $collaborative, ')
          ..write('sortMode: $sortMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    authorMembershipId,
    title,
    collaborative,
    sortMode,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.title == this.title &&
          other.collaborative == this.collaborative &&
          other.sortMode == this.sortMode &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> authorMembershipId;
  final Value<String> title;
  final Value<bool> collaborative;
  final Value<String> sortMode;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.title = const Value.absent(),
    this.collaborative = const Value.absent(),
    this.sortMode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String id,
    required String familyId,
    required String authorMembershipId,
    required String title,
    this.collaborative = const Value.absent(),
    this.sortMode = const Value.absent(),
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       authorMembershipId = Value(authorMembershipId),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<Album> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? authorMembershipId,
    Expression<String>? title,
    Expression<bool>? collaborative,
    Expression<String>? sortMode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (title != null) 'title': title,
      if (collaborative != null) 'collaborative': collaborative,
      if (sortMode != null) 'sort_mode': sortMode,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? authorMembershipId,
    Value<String>? title,
    Value<bool>? collaborative,
    Value<String>? sortMode,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      title: title ?? this.title,
      collaborative: collaborative ?? this.collaborative,
      sortMode: sortMode ?? this.sortMode,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (collaborative.present) {
      map['collaborative'] = Variable<bool>(collaborative.value);
    }
    if (sortMode.present) {
      map['sort_mode'] = Variable<String>(sortMode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('collaborative: $collaborative, ')
          ..write('sortMode: $sortMode, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumMediaTable extends AlbumMedia
    with TableInfo<$AlbumMediaTable, AlbumMediaLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedByMembershipIdMeta =
      const VerificationMeta('addedByMembershipId');
  @override
  late final GeneratedColumn<String> addedByMembershipId =
      GeneratedColumn<String>(
        'added_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    albumId,
    mediaId,
    position,
    addedByMembershipId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumMediaLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('added_by_membership_id')) {
      context.handle(
        _addedByMembershipIdMeta,
        addedByMembershipId.isAcceptableOrUnknown(
          data['added_by_membership_id']!,
          _addedByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addedByMembershipIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, mediaId};
  @override
  AlbumMediaLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumMediaLink(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      addedByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_by_membership_id'],
      )!,
    );
  }

  @override
  $AlbumMediaTable createAlias(String alias) {
    return $AlbumMediaTable(attachedDatabase, alias);
  }
}

class AlbumMediaLink extends DataClass implements Insertable<AlbumMediaLink> {
  final String albumId;
  final String mediaId;
  final int position;
  final String addedByMembershipId;
  const AlbumMediaLink({
    required this.albumId,
    required this.mediaId,
    required this.position,
    required this.addedByMembershipId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    map['added_by_membership_id'] = Variable<String>(addedByMembershipId);
    return map;
  }

  AlbumMediaCompanion toCompanion(bool nullToAbsent) {
    return AlbumMediaCompanion(
      albumId: Value(albumId),
      mediaId: Value(mediaId),
      position: Value(position),
      addedByMembershipId: Value(addedByMembershipId),
    );
  }

  factory AlbumMediaLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumMediaLink(
      albumId: serializer.fromJson<String>(json['albumId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      position: serializer.fromJson<int>(json['position']),
      addedByMembershipId: serializer.fromJson<String>(
        json['addedByMembershipId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'albumId': serializer.toJson<String>(albumId),
      'mediaId': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
      'addedByMembershipId': serializer.toJson<String>(addedByMembershipId),
    };
  }

  AlbumMediaLink copyWith({
    String? albumId,
    String? mediaId,
    int? position,
    String? addedByMembershipId,
  }) => AlbumMediaLink(
    albumId: albumId ?? this.albumId,
    mediaId: mediaId ?? this.mediaId,
    position: position ?? this.position,
    addedByMembershipId: addedByMembershipId ?? this.addedByMembershipId,
  );
  AlbumMediaLink copyWithCompanion(AlbumMediaCompanion data) {
    return AlbumMediaLink(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
      addedByMembershipId: data.addedByMembershipId.present
          ? data.addedByMembershipId.value
          : this.addedByMembershipId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumMediaLink(')
          ..write('albumId: $albumId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('addedByMembershipId: $addedByMembershipId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(albumId, mediaId, position, addedByMembershipId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumMediaLink &&
          other.albumId == this.albumId &&
          other.mediaId == this.mediaId &&
          other.position == this.position &&
          other.addedByMembershipId == this.addedByMembershipId);
}

class AlbumMediaCompanion extends UpdateCompanion<AlbumMediaLink> {
  final Value<String> albumId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<String> addedByMembershipId;
  final Value<int> rowid;
  const AlbumMediaCompanion({
    this.albumId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedByMembershipId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumMediaCompanion.insert({
    required String albumId,
    required String mediaId,
    required int position,
    required String addedByMembershipId,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       mediaId = Value(mediaId),
       position = Value(position),
       addedByMembershipId = Value(addedByMembershipId);
  static Insertable<AlbumMediaLink> custom({
    Expression<String>? albumId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<String>? addedByMembershipId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (addedByMembershipId != null)
        'added_by_membership_id': addedByMembershipId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumMediaCompanion copyWith({
    Value<String>? albumId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<String>? addedByMembershipId,
    Value<int>? rowid,
  }) {
    return AlbumMediaCompanion(
      albumId: albumId ?? this.albumId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      addedByMembershipId: addedByMembershipId ?? this.addedByMembershipId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (addedByMembershipId.present) {
      map['added_by_membership_id'] = Variable<String>(
        addedByMembershipId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumMediaCompanion(')
          ..write('albumId: $albumId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('addedByMembershipId: $addedByMembershipId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, personId, postId, mediaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      ),
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      ),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String personId;
  final String? postId;
  final String? mediaId;
  const Tag({
    required this.id,
    required this.personId,
    this.postId,
    this.mediaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    if (!nullToAbsent || postId != null) {
      map['post_id'] = Variable<String>(postId);
    }
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<String>(mediaId);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      personId: Value(personId),
      postId: postId == null && nullToAbsent
          ? const Value.absent()
          : Value(postId),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      postId: serializer.fromJson<String?>(json['postId']),
      mediaId: serializer.fromJson<String?>(json['mediaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'postId': serializer.toJson<String?>(postId),
      'mediaId': serializer.toJson<String?>(mediaId),
    };
  }

  Tag copyWith({
    String? id,
    String? personId,
    Value<String?> postId = const Value.absent(),
    Value<String?> mediaId = const Value.absent(),
  }) => Tag(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    postId: postId.present ? postId.value : this.postId,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      postId: data.postId.present ? data.postId.value : this.postId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('postId: $postId, ')
          ..write('mediaId: $mediaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personId, postId, mediaId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.postId == this.postId &&
          other.mediaId == this.mediaId);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> personId;
  final Value<String?> postId;
  final Value<String?> mediaId;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.postId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String personId,
    this.postId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personId = Value(personId);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<String>? postId,
    Expression<String>? mediaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (postId != null) 'post_id': postId,
      if (mediaId != null) 'media_id': mediaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? personId,
    Value<String?>? postId,
    Value<String?>? mediaId,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      postId: postId ?? this.postId,
      mediaId: mediaId ?? this.mediaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('postId: $postId, ')
          ..write('mediaId: $mediaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentsTable extends Comments with TableInfo<$CommentsTable, Comment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioSecondsMeta = const VerificationMeta(
    'audioSeconds',
  );
  @override
  late final GeneratedColumn<int> audioSeconds = GeneratedColumn<int>(
    'audio_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    postId,
    authorMembershipId,
    body,
    createdAt,
    deletedAt,
    audioPath,
    audioSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Comment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('audio_seconds')) {
      context.handle(
        _audioSecondsMeta,
        audioSeconds.isAcceptableOrUnknown(
          data['audio_seconds']!,
          _audioSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Comment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Comment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      audioSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_seconds'],
      ),
    );
  }

  @override
  $CommentsTable createAlias(String alias) {
    return $CommentsTable(attachedDatabase, alias);
  }
}

class Comment extends DataClass implements Insertable<Comment> {
  final String id;
  final String postId;
  final String authorMembershipId;
  final String body;
  final DateTime createdAt;
  final DateTime? deletedAt;
  final String? audioPath;
  final int? audioSeconds;
  const Comment({
    required this.id,
    required this.postId,
    required this.authorMembershipId,
    required this.body,
    required this.createdAt,
    this.deletedAt,
    this.audioPath,
    this.audioSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['post_id'] = Variable<String>(postId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || audioSeconds != null) {
      map['audio_seconds'] = Variable<int>(audioSeconds);
    }
    return map;
  }

  CommentsCompanion toCompanion(bool nullToAbsent) {
    return CommentsCompanion(
      id: Value(id),
      postId: Value(postId),
      authorMembershipId: Value(authorMembershipId),
      body: Value(body),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      audioSeconds: audioSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(audioSeconds),
    );
  }

  factory Comment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Comment(
      id: serializer.fromJson<String>(json['id']),
      postId: serializer.fromJson<String>(json['postId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      audioSeconds: serializer.fromJson<int?>(json['audioSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'postId': serializer.toJson<String>(postId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'audioPath': serializer.toJson<String?>(audioPath),
      'audioSeconds': serializer.toJson<int?>(audioSeconds),
    };
  }

  Comment copyWith({
    String? id,
    String? postId,
    String? authorMembershipId,
    String? body,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> audioPath = const Value.absent(),
    Value<int?> audioSeconds = const Value.absent(),
  }) => Comment(
    id: id ?? this.id,
    postId: postId ?? this.postId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    audioSeconds: audioSeconds.present ? audioSeconds.value : this.audioSeconds,
  );
  Comment copyWithCompanion(CommentsCompanion data) {
    return Comment(
      id: data.id.present ? data.id.value : this.id,
      postId: data.postId.present ? data.postId.value : this.postId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      audioSeconds: data.audioSeconds.present
          ? data.audioSeconds.value
          : this.audioSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Comment(')
          ..write('id: $id, ')
          ..write('postId: $postId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioSeconds: $audioSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    postId,
    authorMembershipId,
    body,
    createdAt,
    deletedAt,
    audioPath,
    audioSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Comment &&
          other.id == this.id &&
          other.postId == this.postId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt &&
          other.audioPath == this.audioPath &&
          other.audioSeconds == this.audioSeconds);
}

class CommentsCompanion extends UpdateCompanion<Comment> {
  final Value<String> id;
  final Value<String> postId;
  final Value<String> authorMembershipId;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> audioPath;
  final Value<int?> audioSeconds;
  final Value<int> rowid;
  const CommentsCompanion({
    this.id = const Value.absent(),
    this.postId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentsCompanion.insert({
    required String id,
    required String postId,
    required String authorMembershipId,
    required String body,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       postId = Value(postId),
       authorMembershipId = Value(authorMembershipId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<Comment> custom({
    Expression<String>? id,
    Expression<String>? postId,
    Expression<String>? authorMembershipId,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? audioPath,
    Expression<int>? audioSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (postId != null) 'post_id': postId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (audioPath != null) 'audio_path': audioPath,
      if (audioSeconds != null) 'audio_seconds': audioSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentsCompanion copyWith({
    Value<String>? id,
    Value<String>? postId,
    Value<String>? authorMembershipId,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? audioPath,
    Value<int?>? audioSeconds,
    Value<int>? rowid,
  }) {
    return CommentsCompanion(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      audioPath: audioPath ?? this.audioPath,
      audioSeconds: audioSeconds ?? this.audioSeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (audioSeconds.present) {
      map['audio_seconds'] = Variable<int>(audioSeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentsCompanion(')
          ..write('id: $id, ')
          ..write('postId: $postId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioSeconds: $audioSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReactionsTable extends Reactions
    with TableInfo<$ReactionsTable, Reaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _postIdMeta = const VerificationMeta('postId');
  @override
  late final GeneratedColumn<String> postId = GeneratedColumn<String>(
    'post_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('❤️'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [postId, membershipId, kind, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('post_id')) {
      context.handle(
        _postIdMeta,
        postId.isAcceptableOrUnknown(data['post_id']!, _postIdMeta),
      );
    } else if (isInserting) {
      context.missing(_postIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {postId, membershipId};
  @override
  Reaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reaction(
      postId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReactionsTable createAlias(String alias) {
    return $ReactionsTable(attachedDatabase, alias);
  }
}

class Reaction extends DataClass implements Insertable<Reaction> {
  final String postId;
  final String membershipId;
  final String kind;
  final DateTime createdAt;
  const Reaction({
    required this.postId,
    required this.membershipId,
    required this.kind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['post_id'] = Variable<String>(postId);
    map['membership_id'] = Variable<String>(membershipId);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReactionsCompanion toCompanion(bool nullToAbsent) {
    return ReactionsCompanion(
      postId: Value(postId),
      membershipId: Value(membershipId),
      kind: Value(kind),
      createdAt: Value(createdAt),
    );
  }

  factory Reaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reaction(
      postId: serializer.fromJson<String>(json['postId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'postId': serializer.toJson<String>(postId),
      'membershipId': serializer.toJson<String>(membershipId),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Reaction copyWith({
    String? postId,
    String? membershipId,
    String? kind,
    DateTime? createdAt,
  }) => Reaction(
    postId: postId ?? this.postId,
    membershipId: membershipId ?? this.membershipId,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
  );
  Reaction copyWithCompanion(ReactionsCompanion data) {
    return Reaction(
      postId: data.postId.present ? data.postId.value : this.postId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reaction(')
          ..write('postId: $postId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(postId, membershipId, kind, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reaction &&
          other.postId == this.postId &&
          other.membershipId == this.membershipId &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt);
}

class ReactionsCompanion extends UpdateCompanion<Reaction> {
  final Value<String> postId;
  final Value<String> membershipId;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReactionsCompanion({
    this.postId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReactionsCompanion.insert({
    required String postId,
    required String membershipId,
    this.kind = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : postId = Value(postId),
       membershipId = Value(membershipId),
       createdAt = Value(createdAt);
  static Insertable<Reaction> custom({
    Expression<String>? postId,
    Expression<String>? membershipId,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (postId != null) 'post_id': postId,
      if (membershipId != null) 'membership_id': membershipId,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReactionsCompanion copyWith({
    Value<String>? postId,
    Value<String>? membershipId,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReactionsCompanion(
      postId: postId ?? this.postId,
      membershipId: membershipId ?? this.membershipId,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (postId.present) {
      map['post_id'] = Variable<String>(postId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReactionsCompanion(')
          ..write('postId: $postId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, FamilyEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdByMembershipIdMeta =
      const VerificationMeta('createdByMembershipId');
  @override
  late final GeneratedColumn<String> createdByMembershipId =
      GeneratedColumn<String>(
        'created_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedByMembershipIdMeta =
      const VerificationMeta('updatedByMembershipId');
  @override
  late final GeneratedColumn<String> updatedByMembershipId =
      GeneratedColumn<String>(
        'updated_by_membership_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _inviteesMeta = const VerificationMeta(
    'invitees',
  );
  @override
  late final GeneratedColumn<String> invitees = GeneratedColumn<String>(
    'invitees',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta(
    'cancelledAt',
  );
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousStartsAtMeta = const VerificationMeta(
    'previousStartsAt',
  );
  @override
  late final GeneratedColumn<DateTime> previousStartsAt =
      GeneratedColumn<DateTime>(
        'previous_starts_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousLocationMeta = const VerificationMeta(
    'previousLocation',
  );
  @override
  late final GeneratedColumn<String> previousLocation = GeneratedColumn<String>(
    'previous_location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelNoteMeta = const VerificationMeta(
    'cancelNote',
  );
  @override
  late final GeneratedColumn<String> cancelNote = GeneratedColumn<String>(
    'cancel_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateOpenMeta = const VerificationMeta(
    'dateOpen',
  );
  @override
  late final GeneratedColumn<bool> dateOpen = GeneratedColumn<bool>(
    'date_open',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("date_open" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    title,
    location,
    startsAt,
    allDay,
    createdByMembershipId,
    createdAt,
    deletedAt,
    notes,
    updatedAt,
    updatedByMembershipId,
    invitees,
    cancelledAt,
    previousStartsAt,
    previousLocation,
    cancelNote,
    dateOpen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    }
    if (data.containsKey('created_by_membership_id')) {
      context.handle(
        _createdByMembershipIdMeta,
        createdByMembershipId.isAcceptableOrUnknown(
          data['created_by_membership_id']!,
          _createdByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByMembershipIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('updated_by_membership_id')) {
      context.handle(
        _updatedByMembershipIdMeta,
        updatedByMembershipId.isAcceptableOrUnknown(
          data['updated_by_membership_id']!,
          _updatedByMembershipIdMeta,
        ),
      );
    }
    if (data.containsKey('invitees')) {
      context.handle(
        _inviteesMeta,
        invitees.isAcceptableOrUnknown(data['invitees']!, _inviteesMeta),
      );
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
        _cancelledAtMeta,
        cancelledAt.isAcceptableOrUnknown(
          data['cancelled_at']!,
          _cancelledAtMeta,
        ),
      );
    }
    if (data.containsKey('previous_starts_at')) {
      context.handle(
        _previousStartsAtMeta,
        previousStartsAt.isAcceptableOrUnknown(
          data['previous_starts_at']!,
          _previousStartsAtMeta,
        ),
      );
    }
    if (data.containsKey('previous_location')) {
      context.handle(
        _previousLocationMeta,
        previousLocation.isAcceptableOrUnknown(
          data['previous_location']!,
          _previousLocationMeta,
        ),
      );
    }
    if (data.containsKey('cancel_note')) {
      context.handle(
        _cancelNoteMeta,
        cancelNote.isAcceptableOrUnknown(data['cancel_note']!, _cancelNoteMeta),
      );
    }
    if (data.containsKey('date_open')) {
      context.handle(
        _dateOpenMeta,
        dateOpen.isAcceptableOrUnknown(data['date_open']!, _dateOpenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      )!,
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      createdByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_membership_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      updatedByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by_membership_id'],
      ),
      invitees: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invitees'],
      ),
      cancelledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cancelled_at'],
      ),
      previousStartsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}previous_starts_at'],
      ),
      previousLocation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_location'],
      ),
      cancelNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancel_note'],
      ),
      dateOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}date_open'],
      )!,
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class FamilyEvent extends DataClass implements Insertable<FamilyEvent> {
  final String id;
  final String familyId;
  final String title;
  final String? location;
  final DateTime startsAt;
  final bool allDay;
  final String createdByMembershipId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  final String? notes;
  final DateTime? updatedAt;
  final String? updatedByMembershipId;
  final String? invitees;
  final DateTime? cancelledAt;
  final DateTime? previousStartsAt;
  final String? previousLocation;
  final String? cancelNote;
  final bool dateOpen;
  const FamilyEvent({
    required this.id,
    required this.familyId,
    required this.title,
    this.location,
    required this.startsAt,
    required this.allDay,
    required this.createdByMembershipId,
    required this.createdAt,
    this.deletedAt,
    this.notes,
    this.updatedAt,
    this.updatedByMembershipId,
    this.invitees,
    this.cancelledAt,
    this.previousStartsAt,
    this.previousLocation,
    this.cancelNote,
    required this.dateOpen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    map['starts_at'] = Variable<DateTime>(startsAt);
    map['all_day'] = Variable<bool>(allDay);
    map['created_by_membership_id'] = Variable<String>(createdByMembershipId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || updatedByMembershipId != null) {
      map['updated_by_membership_id'] = Variable<String>(updatedByMembershipId);
    }
    if (!nullToAbsent || invitees != null) {
      map['invitees'] = Variable<String>(invitees);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    if (!nullToAbsent || previousStartsAt != null) {
      map['previous_starts_at'] = Variable<DateTime>(previousStartsAt);
    }
    if (!nullToAbsent || previousLocation != null) {
      map['previous_location'] = Variable<String>(previousLocation);
    }
    if (!nullToAbsent || cancelNote != null) {
      map['cancel_note'] = Variable<String>(cancelNote);
    }
    map['date_open'] = Variable<bool>(dateOpen);
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      title: Value(title),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      startsAt: Value(startsAt),
      allDay: Value(allDay),
      createdByMembershipId: Value(createdByMembershipId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      updatedByMembershipId: updatedByMembershipId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedByMembershipId),
      invitees: invitees == null && nullToAbsent
          ? const Value.absent()
          : Value(invitees),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      previousStartsAt: previousStartsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStartsAt),
      previousLocation: previousLocation == null && nullToAbsent
          ? const Value.absent()
          : Value(previousLocation),
      cancelNote: cancelNote == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelNote),
      dateOpen: Value(dateOpen),
    );
  }

  factory FamilyEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyEvent(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      title: serializer.fromJson<String>(json['title']),
      location: serializer.fromJson<String?>(json['location']),
      startsAt: serializer.fromJson<DateTime>(json['startsAt']),
      allDay: serializer.fromJson<bool>(json['allDay']),
      createdByMembershipId: serializer.fromJson<String>(
        json['createdByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      updatedByMembershipId: serializer.fromJson<String?>(
        json['updatedByMembershipId'],
      ),
      invitees: serializer.fromJson<String?>(json['invitees']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      previousStartsAt: serializer.fromJson<DateTime?>(
        json['previousStartsAt'],
      ),
      previousLocation: serializer.fromJson<String?>(json['previousLocation']),
      cancelNote: serializer.fromJson<String?>(json['cancelNote']),
      dateOpen: serializer.fromJson<bool>(json['dateOpen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'title': serializer.toJson<String>(title),
      'location': serializer.toJson<String?>(location),
      'startsAt': serializer.toJson<DateTime>(startsAt),
      'allDay': serializer.toJson<bool>(allDay),
      'createdByMembershipId': serializer.toJson<String>(createdByMembershipId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'updatedByMembershipId': serializer.toJson<String?>(
        updatedByMembershipId,
      ),
      'invitees': serializer.toJson<String?>(invitees),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'previousStartsAt': serializer.toJson<DateTime?>(previousStartsAt),
      'previousLocation': serializer.toJson<String?>(previousLocation),
      'cancelNote': serializer.toJson<String?>(cancelNote),
      'dateOpen': serializer.toJson<bool>(dateOpen),
    };
  }

  FamilyEvent copyWith({
    String? id,
    String? familyId,
    String? title,
    Value<String?> location = const Value.absent(),
    DateTime? startsAt,
    bool? allDay,
    String? createdByMembershipId,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<String?> updatedByMembershipId = const Value.absent(),
    Value<String?> invitees = const Value.absent(),
    Value<DateTime?> cancelledAt = const Value.absent(),
    Value<DateTime?> previousStartsAt = const Value.absent(),
    Value<String?> previousLocation = const Value.absent(),
    Value<String?> cancelNote = const Value.absent(),
    bool? dateOpen,
  }) => FamilyEvent(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    title: title ?? this.title,
    location: location.present ? location.value : this.location,
    startsAt: startsAt ?? this.startsAt,
    allDay: allDay ?? this.allDay,
    createdByMembershipId: createdByMembershipId ?? this.createdByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    notes: notes.present ? notes.value : this.notes,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    updatedByMembershipId: updatedByMembershipId.present
        ? updatedByMembershipId.value
        : this.updatedByMembershipId,
    invitees: invitees.present ? invitees.value : this.invitees,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    previousStartsAt: previousStartsAt.present
        ? previousStartsAt.value
        : this.previousStartsAt,
    previousLocation: previousLocation.present
        ? previousLocation.value
        : this.previousLocation,
    cancelNote: cancelNote.present ? cancelNote.value : this.cancelNote,
    dateOpen: dateOpen ?? this.dateOpen,
  );
  FamilyEvent copyWithCompanion(EventsCompanion data) {
    return FamilyEvent(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      title: data.title.present ? data.title.value : this.title,
      location: data.location.present ? data.location.value : this.location,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      createdByMembershipId: data.createdByMembershipId.present
          ? data.createdByMembershipId.value
          : this.createdByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedByMembershipId: data.updatedByMembershipId.present
          ? data.updatedByMembershipId.value
          : this.updatedByMembershipId,
      invitees: data.invitees.present ? data.invitees.value : this.invitees,
      cancelledAt: data.cancelledAt.present
          ? data.cancelledAt.value
          : this.cancelledAt,
      previousStartsAt: data.previousStartsAt.present
          ? data.previousStartsAt.value
          : this.previousStartsAt,
      previousLocation: data.previousLocation.present
          ? data.previousLocation.value
          : this.previousLocation,
      cancelNote: data.cancelNote.present
          ? data.cancelNote.value
          : this.cancelNote,
      dateOpen: data.dateOpen.present ? data.dateOpen.value : this.dateOpen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyEvent(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('location: $location, ')
          ..write('startsAt: $startsAt, ')
          ..write('allDay: $allDay, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedByMembershipId: $updatedByMembershipId, ')
          ..write('invitees: $invitees, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('previousStartsAt: $previousStartsAt, ')
          ..write('previousLocation: $previousLocation, ')
          ..write('cancelNote: $cancelNote, ')
          ..write('dateOpen: $dateOpen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    title,
    location,
    startsAt,
    allDay,
    createdByMembershipId,
    createdAt,
    deletedAt,
    notes,
    updatedAt,
    updatedByMembershipId,
    invitees,
    cancelledAt,
    previousStartsAt,
    previousLocation,
    cancelNote,
    dateOpen,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyEvent &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.title == this.title &&
          other.location == this.location &&
          other.startsAt == this.startsAt &&
          other.allDay == this.allDay &&
          other.createdByMembershipId == this.createdByMembershipId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.updatedByMembershipId == this.updatedByMembershipId &&
          other.invitees == this.invitees &&
          other.cancelledAt == this.cancelledAt &&
          other.previousStartsAt == this.previousStartsAt &&
          other.previousLocation == this.previousLocation &&
          other.cancelNote == this.cancelNote &&
          other.dateOpen == this.dateOpen);
}

class EventsCompanion extends UpdateCompanion<FamilyEvent> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> title;
  final Value<String?> location;
  final Value<DateTime> startsAt;
  final Value<bool> allDay;
  final Value<String> createdByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> notes;
  final Value<DateTime?> updatedAt;
  final Value<String?> updatedByMembershipId;
  final Value<String?> invitees;
  final Value<DateTime?> cancelledAt;
  final Value<DateTime?> previousStartsAt;
  final Value<String?> previousLocation;
  final Value<String?> cancelNote;
  final Value<bool> dateOpen;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.title = const Value.absent(),
    this.location = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.allDay = const Value.absent(),
    this.createdByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedByMembershipId = const Value.absent(),
    this.invitees = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.previousStartsAt = const Value.absent(),
    this.previousLocation = const Value.absent(),
    this.cancelNote = const Value.absent(),
    this.dateOpen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String familyId,
    required String title,
    this.location = const Value.absent(),
    required DateTime startsAt,
    this.allDay = const Value.absent(),
    required String createdByMembershipId,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedByMembershipId = const Value.absent(),
    this.invitees = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.previousStartsAt = const Value.absent(),
    this.previousLocation = const Value.absent(),
    this.cancelNote = const Value.absent(),
    this.dateOpen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       title = Value(title),
       startsAt = Value(startsAt),
       createdByMembershipId = Value(createdByMembershipId),
       createdAt = Value(createdAt);
  static Insertable<FamilyEvent> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? title,
    Expression<String>? location,
    Expression<DateTime>? startsAt,
    Expression<bool>? allDay,
    Expression<String>? createdByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<String>? updatedByMembershipId,
    Expression<String>? invitees,
    Expression<DateTime>? cancelledAt,
    Expression<DateTime>? previousStartsAt,
    Expression<String>? previousLocation,
    Expression<String>? cancelNote,
    Expression<bool>? dateOpen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (title != null) 'title': title,
      if (location != null) 'location': location,
      if (startsAt != null) 'starts_at': startsAt,
      if (allDay != null) 'all_day': allDay,
      if (createdByMembershipId != null)
        'created_by_membership_id': createdByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedByMembershipId != null)
        'updated_by_membership_id': updatedByMembershipId,
      if (invitees != null) 'invitees': invitees,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (previousStartsAt != null) 'previous_starts_at': previousStartsAt,
      if (previousLocation != null) 'previous_location': previousLocation,
      if (cancelNote != null) 'cancel_note': cancelNote,
      if (dateOpen != null) 'date_open': dateOpen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? title,
    Value<String?>? location,
    Value<DateTime>? startsAt,
    Value<bool>? allDay,
    Value<String>? createdByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? notes,
    Value<DateTime?>? updatedAt,
    Value<String?>? updatedByMembershipId,
    Value<String?>? invitees,
    Value<DateTime?>? cancelledAt,
    Value<DateTime?>? previousStartsAt,
    Value<String?>? previousLocation,
    Value<String?>? cancelNote,
    Value<bool>? dateOpen,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      title: title ?? this.title,
      location: location ?? this.location,
      startsAt: startsAt ?? this.startsAt,
      allDay: allDay ?? this.allDay,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByMembershipId:
          updatedByMembershipId ?? this.updatedByMembershipId,
      invitees: invitees ?? this.invitees,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      previousStartsAt: previousStartsAt ?? this.previousStartsAt,
      previousLocation: previousLocation ?? this.previousLocation,
      cancelNote: cancelNote ?? this.cancelNote,
      dateOpen: dateOpen ?? this.dateOpen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (createdByMembershipId.present) {
      map['created_by_membership_id'] = Variable<String>(
        createdByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (updatedByMembershipId.present) {
      map['updated_by_membership_id'] = Variable<String>(
        updatedByMembershipId.value,
      );
    }
    if (invitees.present) {
      map['invitees'] = Variable<String>(invitees.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (previousStartsAt.present) {
      map['previous_starts_at'] = Variable<DateTime>(previousStartsAt.value);
    }
    if (previousLocation.present) {
      map['previous_location'] = Variable<String>(previousLocation.value);
    }
    if (cancelNote.present) {
      map['cancel_note'] = Variable<String>(cancelNote.value);
    }
    if (dateOpen.present) {
      map['date_open'] = Variable<bool>(dateOpen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('location: $location, ')
          ..write('startsAt: $startsAt, ')
          ..write('allDay: $allDay, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedByMembershipId: $updatedByMembershipId, ')
          ..write('invitees: $invitees, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('previousStartsAt: $previousStartsAt, ')
          ..write('previousLocation: $previousLocation, ')
          ..write('cancelNote: $cancelNote, ')
          ..write('dateOpen: $dateOpen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendancesTable extends Attendances
    with TableInfo<$AttendancesTable, Attendance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMeta = const VerificationMeta(
    'response',
  );
  @override
  late final GeneratedColumn<String> response = GeneratedColumn<String>(
    'response',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    personId,
    response,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendances';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attendance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('response')) {
      context.handle(
        _responseMeta,
        response.isAcceptableOrUnknown(data['response']!, _responseMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, personId};
  @override
  Attendance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attendance(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      response: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AttendancesTable createAlias(String alias) {
    return $AttendancesTable(attachedDatabase, alias);
  }
}

class Attendance extends DataClass implements Insertable<Attendance> {
  final String eventId;
  final String personId;
  final String response;
  final DateTime updatedAt;
  const Attendance({
    required this.eventId,
    required this.personId,
    required this.response,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['person_id'] = Variable<String>(personId);
    map['response'] = Variable<String>(response);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttendancesCompanion toCompanion(bool nullToAbsent) {
    return AttendancesCompanion(
      eventId: Value(eventId),
      personId: Value(personId),
      response: Value(response),
      updatedAt: Value(updatedAt),
    );
  }

  factory Attendance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attendance(
      eventId: serializer.fromJson<String>(json['eventId']),
      personId: serializer.fromJson<String>(json['personId']),
      response: serializer.fromJson<String>(json['response']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'personId': serializer.toJson<String>(personId),
      'response': serializer.toJson<String>(response),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Attendance copyWith({
    String? eventId,
    String? personId,
    String? response,
    DateTime? updatedAt,
  }) => Attendance(
    eventId: eventId ?? this.eventId,
    personId: personId ?? this.personId,
    response: response ?? this.response,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Attendance copyWithCompanion(AttendancesCompanion data) {
    return Attendance(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      personId: data.personId.present ? data.personId.value : this.personId,
      response: data.response.present ? data.response.value : this.response,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attendance(')
          ..write('eventId: $eventId, ')
          ..write('personId: $personId, ')
          ..write('response: $response, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, personId, response, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attendance &&
          other.eventId == this.eventId &&
          other.personId == this.personId &&
          other.response == this.response &&
          other.updatedAt == this.updatedAt);
}

class AttendancesCompanion extends UpdateCompanion<Attendance> {
  final Value<String> eventId;
  final Value<String> personId;
  final Value<String> response;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AttendancesCompanion({
    this.eventId = const Value.absent(),
    this.personId = const Value.absent(),
    this.response = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendancesCompanion.insert({
    required String eventId,
    required String personId,
    required String response,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       personId = Value(personId),
       response = Value(response),
       updatedAt = Value(updatedAt);
  static Insertable<Attendance> custom({
    Expression<String>? eventId,
    Expression<String>? personId,
    Expression<String>? response,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (personId != null) 'person_id': personId,
      if (response != null) 'response': response,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendancesCompanion copyWith({
    Value<String>? eventId,
    Value<String>? personId,
    Value<String>? response,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AttendancesCompanion(
      eventId: eventId ?? this.eventId,
      personId: personId ?? this.personId,
      response: response ?? this.response,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (response.present) {
      map['response'] = Variable<String>(response.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendancesCompanion(')
          ..write('eventId: $eventId, ')
          ..write('personId: $personId, ')
          ..write('response: $response, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditEntriesTable extends AuditEntries
    with TableInfo<$AuditEntriesTable, AuditEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    membershipId,
    action,
    targetId,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $AuditEntriesTable createAlias(String alias) {
    return $AuditEntriesTable(attachedDatabase, alias);
  }
}

class AuditEntry extends DataClass implements Insertable<AuditEntry> {
  final String id;
  final String membershipId;
  final String action;
  final String? targetId;
  final DateTime at;
  const AuditEntry({
    required this.id,
    required this.membershipId,
    required this.action,
    this.targetId,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['membership_id'] = Variable<String>(membershipId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  AuditEntriesCompanion toCompanion(bool nullToAbsent) {
    return AuditEntriesCompanion(
      id: Value(id),
      membershipId: Value(membershipId),
      action: Value(action),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
      at: Value(at),
    );
  }

  factory AuditEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEntry(
      id: serializer.fromJson<String>(json['id']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      action: serializer.fromJson<String>(json['action']),
      targetId: serializer.fromJson<String?>(json['targetId']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'membershipId': serializer.toJson<String>(membershipId),
      'action': serializer.toJson<String>(action),
      'targetId': serializer.toJson<String?>(targetId),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  AuditEntry copyWith({
    String? id,
    String? membershipId,
    String? action,
    Value<String?> targetId = const Value.absent(),
    DateTime? at,
  }) => AuditEntry(
    id: id ?? this.id,
    membershipId: membershipId ?? this.membershipId,
    action: action ?? this.action,
    targetId: targetId.present ? targetId.value : this.targetId,
    at: at ?? this.at,
  );
  AuditEntry copyWithCompanion(AuditEntriesCompanion data) {
    return AuditEntry(
      id: data.id.present ? data.id.value : this.id,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      action: data.action.present ? data.action.value : this.action,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntry(')
          ..write('id: $id, ')
          ..write('membershipId: $membershipId, ')
          ..write('action: $action, ')
          ..write('targetId: $targetId, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, membershipId, action, targetId, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEntry &&
          other.id == this.id &&
          other.membershipId == this.membershipId &&
          other.action == this.action &&
          other.targetId == this.targetId &&
          other.at == this.at);
}

class AuditEntriesCompanion extends UpdateCompanion<AuditEntry> {
  final Value<String> id;
  final Value<String> membershipId;
  final Value<String> action;
  final Value<String?> targetId;
  final Value<DateTime> at;
  final Value<int> rowid;
  const AuditEntriesCompanion({
    this.id = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.action = const Value.absent(),
    this.targetId = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditEntriesCompanion.insert({
    required String id,
    required String membershipId,
    required String action,
    this.targetId = const Value.absent(),
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       membershipId = Value(membershipId),
       action = Value(action),
       at = Value(at);
  static Insertable<AuditEntry> custom({
    Expression<String>? id,
    Expression<String>? membershipId,
    Expression<String>? action,
    Expression<String>? targetId,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (membershipId != null) 'membership_id': membershipId,
      if (action != null) 'action': action,
      if (targetId != null) 'target_id': targetId,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? membershipId,
    Value<String>? action,
    Value<String?>? targetId,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return AuditEntriesCompanion(
      id: id ?? this.id,
      membershipId: membershipId ?? this.membershipId,
      action: action ?? this.action,
      targetId: targetId ?? this.targetId,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntriesCompanion(')
          ..write('id: $id, ')
          ..write('membershipId: $membershipId, ')
          ..write('action: $action, ')
          ..write('targetId: $targetId, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NodesTable extends Nodes with TableInfo<$NodesTable, FamilyNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _urlsMeta = const VerificationMeta('urls');
  @override
  late final GeneratedColumn<String> urls = GeneratedColumn<String>(
    'urls',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, urls, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyNode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('urls')) {
      context.handle(
        _urlsMeta,
        urls.isAcceptableOrUnknown(data['urls']!, _urlsMeta),
      );
    } else if (isInserting) {
      context.missing(_urlsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyNode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      urls: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urls'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NodesTable createAlias(String alias) {
    return $NodesTable(attachedDatabase, alias);
  }
}

class FamilyNode extends DataClass implements Insertable<FamilyNode> {
  final String id;
  final String name;
  final String urls;
  final DateTime updatedAt;
  const FamilyNode({
    required this.id,
    required this.name,
    required this.urls,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['urls'] = Variable<String>(urls);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NodesCompanion toCompanion(bool nullToAbsent) {
    return NodesCompanion(
      id: Value(id),
      name: Value(name),
      urls: Value(urls),
      updatedAt: Value(updatedAt),
    );
  }

  factory FamilyNode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyNode(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      urls: serializer.fromJson<String>(json['urls']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'urls': serializer.toJson<String>(urls),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FamilyNode copyWith({
    String? id,
    String? name,
    String? urls,
    DateTime? updatedAt,
  }) => FamilyNode(
    id: id ?? this.id,
    name: name ?? this.name,
    urls: urls ?? this.urls,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FamilyNode copyWithCompanion(NodesCompanion data) {
    return FamilyNode(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      urls: data.urls.present ? data.urls.value : this.urls,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyNode(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('urls: $urls, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, urls, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyNode &&
          other.id == this.id &&
          other.name == this.name &&
          other.urls == this.urls &&
          other.updatedAt == this.updatedAt);
}

class NodesCompanion extends UpdateCompanion<FamilyNode> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> urls;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NodesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.urls = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NodesCompanion.insert({
    required String id,
    required String name,
    required String urls,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       urls = Value(urls),
       updatedAt = Value(updatedAt);
  static Insertable<FamilyNode> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? urls,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (urls != null) 'urls': urls,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NodesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? urls,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NodesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      urls: urls ?? this.urls,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (urls.present) {
      map['urls'] = Variable<String>(urls.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NodesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('urls: $urls, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamilyListsTable extends FamilyLists
    with TableInfo<$FamilyListsTable, FamilyList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _ownerPersonIdMeta = const VerificationMeta(
    'ownerPersonId',
  );
  @override
  late final GeneratedColumn<String> ownerPersonId = GeneratedColumn<String>(
    'owner_person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    authorMembershipId,
    title,
    kind,
    ownerPersonId,
    createdAt,
    deletedAt,
    eventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('owner_person_id')) {
      context.handle(
        _ownerPersonIdMeta,
        ownerPersonId.isAcceptableOrUnknown(
          data['owner_person_id']!,
          _ownerPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ownerPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_person_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
    );
  }

  @override
  $FamilyListsTable createAlias(String alias) {
    return $FamilyListsTable(attachedDatabase, alias);
  }
}

class FamilyList extends DataClass implements Insertable<FamilyList> {
  final String id;
  final String familyId;
  final String authorMembershipId;
  final String title;
  final String kind;
  final String? ownerPersonId;
  final DateTime createdAt;
  final DateTime? deletedAt;

  /// v11: el plan al que pertenece («Qué lleva cada uno» de una comida).
  final String? eventId;
  const FamilyList({
    required this.id,
    required this.familyId,
    required this.authorMembershipId,
    required this.title,
    required this.kind,
    this.ownerPersonId,
    required this.createdAt,
    this.deletedAt,
    this.eventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['title'] = Variable<String>(title);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || ownerPersonId != null) {
      map['owner_person_id'] = Variable<String>(ownerPersonId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    return map;
  }

  FamilyListsCompanion toCompanion(bool nullToAbsent) {
    return FamilyListsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      authorMembershipId: Value(authorMembershipId),
      title: Value(title),
      kind: Value(kind),
      ownerPersonId: ownerPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerPersonId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
    );
  }

  factory FamilyList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyList(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      title: serializer.fromJson<String>(json['title']),
      kind: serializer.fromJson<String>(json['kind']),
      ownerPersonId: serializer.fromJson<String?>(json['ownerPersonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      eventId: serializer.fromJson<String?>(json['eventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(kind),
      'ownerPersonId': serializer.toJson<String?>(ownerPersonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'eventId': serializer.toJson<String?>(eventId),
    };
  }

  FamilyList copyWith({
    String? id,
    String? familyId,
    String? authorMembershipId,
    String? title,
    String? kind,
    Value<String?> ownerPersonId = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
  }) => FamilyList(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    ownerPersonId: ownerPersonId.present
        ? ownerPersonId.value
        : this.ownerPersonId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    eventId: eventId.present ? eventId.value : this.eventId,
  );
  FamilyList copyWithCompanion(FamilyListsCompanion data) {
    return FamilyList(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      ownerPersonId: data.ownerPersonId.present
          ? data.ownerPersonId.value
          : this.ownerPersonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyList(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('ownerPersonId: $ownerPersonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    authorMembershipId,
    title,
    kind,
    ownerPersonId,
    createdAt,
    deletedAt,
    eventId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyList &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.ownerPersonId == this.ownerPersonId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt &&
          other.eventId == this.eventId);
}

class FamilyListsCompanion extends UpdateCompanion<FamilyList> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> authorMembershipId;
  final Value<String> title;
  final Value<String> kind;
  final Value<String?> ownerPersonId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> eventId;
  final Value<int> rowid;
  const FamilyListsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.ownerPersonId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyListsCompanion.insert({
    required String id,
    required String familyId,
    required String authorMembershipId,
    required String title,
    this.kind = const Value.absent(),
    this.ownerPersonId = const Value.absent(),
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       authorMembershipId = Value(authorMembershipId),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<FamilyList> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? authorMembershipId,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? ownerPersonId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? eventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (ownerPersonId != null) 'owner_person_id': ownerPersonId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (eventId != null) 'event_id': eventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyListsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? authorMembershipId,
    Value<String>? title,
    Value<String>? kind,
    Value<String?>? ownerPersonId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? eventId,
    Value<int>? rowid,
  }) {
    return FamilyListsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      ownerPersonId: ownerPersonId ?? this.ownerPersonId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      eventId: eventId ?? this.eventId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ownerPersonId.present) {
      map['owner_person_id'] = Variable<String>(ownerPersonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyListsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('ownerPersonId: $ownerPersonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListItemsTable extends ListItems
    with TableInfo<$ListItemsTable, ListItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _assigneePersonIdMeta = const VerificationMeta(
    'assigneePersonId',
  );
  @override
  late final GeneratedColumn<String> assigneePersonId = GeneratedColumn<String>(
    'assignee_person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reservedByPersonIdMeta =
      const VerificationMeta('reservedByPersonId');
  @override
  late final GeneratedColumn<String> reservedByPersonId =
      GeneratedColumn<String>(
        'reserved_by_person_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMembershipIdMeta =
      const VerificationMeta('createdByMembershipId');
  @override
  late final GeneratedColumn<String> createdByMembershipId =
      GeneratedColumn<String>(
        'created_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listId,
    body,
    note,
    done,
    assigneePersonId,
    reservedByPersonId,
    position,
    createdByMembershipId,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('assignee_person_id')) {
      context.handle(
        _assigneePersonIdMeta,
        assigneePersonId.isAcceptableOrUnknown(
          data['assignee_person_id']!,
          _assigneePersonIdMeta,
        ),
      );
    }
    if (data.containsKey('reserved_by_person_id')) {
      context.handle(
        _reservedByPersonIdMeta,
        reservedByPersonId.isAcceptableOrUnknown(
          data['reserved_by_person_id']!,
          _reservedByPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('created_by_membership_id')) {
      context.handle(
        _createdByMembershipIdMeta,
        createdByMembershipId.isAcceptableOrUnknown(
          data['created_by_membership_id']!,
          _createdByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByMembershipIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      assigneePersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_person_id'],
      ),
      reservedByPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reserved_by_person_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_membership_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ListItemsTable createAlias(String alias) {
    return $ListItemsTable(attachedDatabase, alias);
  }
}

class ListItem extends DataClass implements Insertable<ListItem> {
  final String id;
  final String listId;
  final String body;
  final String? note;
  final bool done;
  final String? assigneePersonId;

  /// Solo en listas de deseos: quién se encarga del regalo. El dueño de la
  /// lista no lo ve.
  final String? reservedByPersonId;
  final int position;
  final String createdByMembershipId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const ListItem({
    required this.id,
    required this.listId,
    required this.body,
    this.note,
    required this.done,
    this.assigneePersonId,
    this.reservedByPersonId,
    required this.position,
    required this.createdByMembershipId,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['list_id'] = Variable<String>(listId);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || assigneePersonId != null) {
      map['assignee_person_id'] = Variable<String>(assigneePersonId);
    }
    if (!nullToAbsent || reservedByPersonId != null) {
      map['reserved_by_person_id'] = Variable<String>(reservedByPersonId);
    }
    map['position'] = Variable<int>(position);
    map['created_by_membership_id'] = Variable<String>(createdByMembershipId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ListItemsCompanion toCompanion(bool nullToAbsent) {
    return ListItemsCompanion(
      id: Value(id),
      listId: Value(listId),
      body: Value(body),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      done: Value(done),
      assigneePersonId: assigneePersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneePersonId),
      reservedByPersonId: reservedByPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(reservedByPersonId),
      position: Value(position),
      createdByMembershipId: Value(createdByMembershipId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ListItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListItem(
      id: serializer.fromJson<String>(json['id']),
      listId: serializer.fromJson<String>(json['listId']),
      body: serializer.fromJson<String>(json['body']),
      note: serializer.fromJson<String?>(json['note']),
      done: serializer.fromJson<bool>(json['done']),
      assigneePersonId: serializer.fromJson<String?>(json['assigneePersonId']),
      reservedByPersonId: serializer.fromJson<String?>(
        json['reservedByPersonId'],
      ),
      position: serializer.fromJson<int>(json['position']),
      createdByMembershipId: serializer.fromJson<String>(
        json['createdByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'listId': serializer.toJson<String>(listId),
      'body': serializer.toJson<String>(body),
      'note': serializer.toJson<String?>(note),
      'done': serializer.toJson<bool>(done),
      'assigneePersonId': serializer.toJson<String?>(assigneePersonId),
      'reservedByPersonId': serializer.toJson<String?>(reservedByPersonId),
      'position': serializer.toJson<int>(position),
      'createdByMembershipId': serializer.toJson<String>(createdByMembershipId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ListItem copyWith({
    String? id,
    String? listId,
    String? body,
    Value<String?> note = const Value.absent(),
    bool? done,
    Value<String?> assigneePersonId = const Value.absent(),
    Value<String?> reservedByPersonId = const Value.absent(),
    int? position,
    String? createdByMembershipId,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ListItem(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    body: body ?? this.body,
    note: note.present ? note.value : this.note,
    done: done ?? this.done,
    assigneePersonId: assigneePersonId.present
        ? assigneePersonId.value
        : this.assigneePersonId,
    reservedByPersonId: reservedByPersonId.present
        ? reservedByPersonId.value
        : this.reservedByPersonId,
    position: position ?? this.position,
    createdByMembershipId: createdByMembershipId ?? this.createdByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ListItem copyWithCompanion(ListItemsCompanion data) {
    return ListItem(
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      body: data.body.present ? data.body.value : this.body,
      note: data.note.present ? data.note.value : this.note,
      done: data.done.present ? data.done.value : this.done,
      assigneePersonId: data.assigneePersonId.present
          ? data.assigneePersonId.value
          : this.assigneePersonId,
      reservedByPersonId: data.reservedByPersonId.present
          ? data.reservedByPersonId.value
          : this.reservedByPersonId,
      position: data.position.present ? data.position.value : this.position,
      createdByMembershipId: data.createdByMembershipId.present
          ? data.createdByMembershipId.value
          : this.createdByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListItem(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('body: $body, ')
          ..write('note: $note, ')
          ..write('done: $done, ')
          ..write('assigneePersonId: $assigneePersonId, ')
          ..write('reservedByPersonId: $reservedByPersonId, ')
          ..write('position: $position, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    body,
    note,
    done,
    assigneePersonId,
    reservedByPersonId,
    position,
    createdByMembershipId,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListItem &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.body == this.body &&
          other.note == this.note &&
          other.done == this.done &&
          other.assigneePersonId == this.assigneePersonId &&
          other.reservedByPersonId == this.reservedByPersonId &&
          other.position == this.position &&
          other.createdByMembershipId == this.createdByMembershipId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class ListItemsCompanion extends UpdateCompanion<ListItem> {
  final Value<String> id;
  final Value<String> listId;
  final Value<String> body;
  final Value<String?> note;
  final Value<bool> done;
  final Value<String?> assigneePersonId;
  final Value<String?> reservedByPersonId;
  final Value<int> position;
  final Value<String> createdByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ListItemsCompanion({
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.body = const Value.absent(),
    this.note = const Value.absent(),
    this.done = const Value.absent(),
    this.assigneePersonId = const Value.absent(),
    this.reservedByPersonId = const Value.absent(),
    this.position = const Value.absent(),
    this.createdByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListItemsCompanion.insert({
    required String id,
    required String listId,
    required String body,
    this.note = const Value.absent(),
    this.done = const Value.absent(),
    this.assigneePersonId = const Value.absent(),
    this.reservedByPersonId = const Value.absent(),
    required int position,
    required String createdByMembershipId,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       listId = Value(listId),
       body = Value(body),
       position = Value(position),
       createdByMembershipId = Value(createdByMembershipId),
       createdAt = Value(createdAt);
  static Insertable<ListItem> custom({
    Expression<String>? id,
    Expression<String>? listId,
    Expression<String>? body,
    Expression<String>? note,
    Expression<bool>? done,
    Expression<String>? assigneePersonId,
    Expression<String>? reservedByPersonId,
    Expression<int>? position,
    Expression<String>? createdByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (body != null) 'body': body,
      if (note != null) 'note': note,
      if (done != null) 'done': done,
      if (assigneePersonId != null) 'assignee_person_id': assigneePersonId,
      if (reservedByPersonId != null)
        'reserved_by_person_id': reservedByPersonId,
      if (position != null) 'position': position,
      if (createdByMembershipId != null)
        'created_by_membership_id': createdByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? listId,
    Value<String>? body,
    Value<String?>? note,
    Value<bool>? done,
    Value<String?>? assigneePersonId,
    Value<String?>? reservedByPersonId,
    Value<int>? position,
    Value<String>? createdByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ListItemsCompanion(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      body: body ?? this.body,
      note: note ?? this.note,
      done: done ?? this.done,
      assigneePersonId: assigneePersonId ?? this.assigneePersonId,
      reservedByPersonId: reservedByPersonId ?? this.reservedByPersonId,
      position: position ?? this.position,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (assigneePersonId.present) {
      map['assignee_person_id'] = Variable<String>(assigneePersonId.value);
    }
    if (reservedByPersonId.present) {
      map['reserved_by_person_id'] = Variable<String>(reservedByPersonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdByMembershipId.present) {
      map['created_by_membership_id'] = Variable<String>(
        createdByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsCompanion(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('body: $body, ')
          ..write('note: $note, ')
          ..write('done: $done, ')
          ..write('assigneePersonId: $assigneePersonId, ')
          ..write('reservedByPersonId: $reservedByPersonId, ')
          ..write('position: $position, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CapsulesTable extends Capsules with TableInfo<$CapsulesTable, Capsule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CapsulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _opensAtMeta = const VerificationMeta(
    'opensAt',
  );
  @override
  late final GeneratedColumn<DateTime> opensAt = GeneratedColumn<DateTime>(
    'opens_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    authorMembershipId,
    title,
    message,
    opensAt,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capsules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Capsule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('opens_at')) {
      context.handle(
        _opensAtMeta,
        opensAt.isAcceptableOrUnknown(data['opens_at']!, _opensAtMeta),
      );
    } else if (isInserting) {
      context.missing(_opensAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Capsule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Capsule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      opensAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opens_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CapsulesTable createAlias(String alias) {
    return $CapsulesTable(attachedDatabase, alias);
  }
}

class Capsule extends DataClass implements Insertable<Capsule> {
  final String id;
  final String familyId;
  final String authorMembershipId;
  final String title;
  final String message;
  final DateTime opensAt;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const Capsule({
    required this.id,
    required this.familyId,
    required this.authorMembershipId,
    required this.title,
    required this.message,
    required this.opensAt,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['opens_at'] = Variable<DateTime>(opensAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  CapsulesCompanion toCompanion(bool nullToAbsent) {
    return CapsulesCompanion(
      id: Value(id),
      familyId: Value(familyId),
      authorMembershipId: Value(authorMembershipId),
      title: Value(title),
      message: Value(message),
      opensAt: Value(opensAt),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Capsule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Capsule(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      opensAt: serializer.fromJson<DateTime>(json['opensAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'opensAt': serializer.toJson<DateTime>(opensAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Capsule copyWith({
    String? id,
    String? familyId,
    String? authorMembershipId,
    String? title,
    String? message,
    DateTime? opensAt,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Capsule(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    title: title ?? this.title,
    message: message ?? this.message,
    opensAt: opensAt ?? this.opensAt,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Capsule copyWithCompanion(CapsulesCompanion data) {
    return Capsule(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      opensAt: data.opensAt.present ? data.opensAt.value : this.opensAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Capsule(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('opensAt: $opensAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    authorMembershipId,
    title,
    message,
    opensAt,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Capsule &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.title == this.title &&
          other.message == this.message &&
          other.opensAt == this.opensAt &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class CapsulesCompanion extends UpdateCompanion<Capsule> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> authorMembershipId;
  final Value<String> title;
  final Value<String> message;
  final Value<DateTime> opensAt;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const CapsulesCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.opensAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CapsulesCompanion.insert({
    required String id,
    required String familyId,
    required String authorMembershipId,
    required String title,
    this.message = const Value.absent(),
    required DateTime opensAt,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       authorMembershipId = Value(authorMembershipId),
       title = Value(title),
       opensAt = Value(opensAt),
       createdAt = Value(createdAt);
  static Insertable<Capsule> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? authorMembershipId,
    Expression<String>? title,
    Expression<String>? message,
    Expression<DateTime>? opensAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (opensAt != null) 'opens_at': opensAt,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CapsulesCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? authorMembershipId,
    Value<String>? title,
    Value<String>? message,
    Value<DateTime>? opensAt,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CapsulesCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      title: title ?? this.title,
      message: message ?? this.message,
      opensAt: opensAt ?? this.opensAt,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (opensAt.present) {
      map['opens_at'] = Variable<DateTime>(opensAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CapsulesCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('opensAt: $opensAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CapsuleRecipientsTable extends CapsuleRecipients
    with TableInfo<$CapsuleRecipientsTable, CapsuleRecipient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CapsuleRecipientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _capsuleIdMeta = const VerificationMeta(
    'capsuleId',
  );
  @override
  late final GeneratedColumn<String> capsuleId = GeneratedColumn<String>(
    'capsule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [capsuleId, personId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capsule_recipients';
  @override
  VerificationContext validateIntegrity(
    Insertable<CapsuleRecipient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('capsule_id')) {
      context.handle(
        _capsuleIdMeta,
        capsuleId.isAcceptableOrUnknown(data['capsule_id']!, _capsuleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_capsuleIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {capsuleId, personId};
  @override
  CapsuleRecipient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CapsuleRecipient(
      capsuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capsule_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
    );
  }

  @override
  $CapsuleRecipientsTable createAlias(String alias) {
    return $CapsuleRecipientsTable(attachedDatabase, alias);
  }
}

class CapsuleRecipient extends DataClass
    implements Insertable<CapsuleRecipient> {
  final String capsuleId;
  final String personId;
  const CapsuleRecipient({required this.capsuleId, required this.personId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['capsule_id'] = Variable<String>(capsuleId);
    map['person_id'] = Variable<String>(personId);
    return map;
  }

  CapsuleRecipientsCompanion toCompanion(bool nullToAbsent) {
    return CapsuleRecipientsCompanion(
      capsuleId: Value(capsuleId),
      personId: Value(personId),
    );
  }

  factory CapsuleRecipient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CapsuleRecipient(
      capsuleId: serializer.fromJson<String>(json['capsuleId']),
      personId: serializer.fromJson<String>(json['personId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'capsuleId': serializer.toJson<String>(capsuleId),
      'personId': serializer.toJson<String>(personId),
    };
  }

  CapsuleRecipient copyWith({String? capsuleId, String? personId}) =>
      CapsuleRecipient(
        capsuleId: capsuleId ?? this.capsuleId,
        personId: personId ?? this.personId,
      );
  CapsuleRecipient copyWithCompanion(CapsuleRecipientsCompanion data) {
    return CapsuleRecipient(
      capsuleId: data.capsuleId.present ? data.capsuleId.value : this.capsuleId,
      personId: data.personId.present ? data.personId.value : this.personId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CapsuleRecipient(')
          ..write('capsuleId: $capsuleId, ')
          ..write('personId: $personId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(capsuleId, personId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CapsuleRecipient &&
          other.capsuleId == this.capsuleId &&
          other.personId == this.personId);
}

class CapsuleRecipientsCompanion extends UpdateCompanion<CapsuleRecipient> {
  final Value<String> capsuleId;
  final Value<String> personId;
  final Value<int> rowid;
  const CapsuleRecipientsCompanion({
    this.capsuleId = const Value.absent(),
    this.personId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CapsuleRecipientsCompanion.insert({
    required String capsuleId,
    required String personId,
    this.rowid = const Value.absent(),
  }) : capsuleId = Value(capsuleId),
       personId = Value(personId);
  static Insertable<CapsuleRecipient> custom({
    Expression<String>? capsuleId,
    Expression<String>? personId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (capsuleId != null) 'capsule_id': capsuleId,
      if (personId != null) 'person_id': personId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CapsuleRecipientsCompanion copyWith({
    Value<String>? capsuleId,
    Value<String>? personId,
    Value<int>? rowid,
  }) {
    return CapsuleRecipientsCompanion(
      capsuleId: capsuleId ?? this.capsuleId,
      personId: personId ?? this.personId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (capsuleId.present) {
      map['capsule_id'] = Variable<String>(capsuleId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CapsuleRecipientsCompanion(')
          ..write('capsuleId: $capsuleId, ')
          ..write('personId: $personId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CapsuleMediaTable extends CapsuleMedia
    with TableInfo<$CapsuleMediaTable, CapsuleMediaLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CapsuleMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _capsuleIdMeta = const VerificationMeta(
    'capsuleId',
  );
  @override
  late final GeneratedColumn<String> capsuleId = GeneratedColumn<String>(
    'capsule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [capsuleId, mediaId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capsule_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<CapsuleMediaLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('capsule_id')) {
      context.handle(
        _capsuleIdMeta,
        capsuleId.isAcceptableOrUnknown(data['capsule_id']!, _capsuleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_capsuleIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {capsuleId, mediaId};
  @override
  CapsuleMediaLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CapsuleMediaLink(
      capsuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capsule_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $CapsuleMediaTable createAlias(String alias) {
    return $CapsuleMediaTable(attachedDatabase, alias);
  }
}

class CapsuleMediaLink extends DataClass
    implements Insertable<CapsuleMediaLink> {
  final String capsuleId;
  final String mediaId;
  final int position;
  const CapsuleMediaLink({
    required this.capsuleId,
    required this.mediaId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['capsule_id'] = Variable<String>(capsuleId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    return map;
  }

  CapsuleMediaCompanion toCompanion(bool nullToAbsent) {
    return CapsuleMediaCompanion(
      capsuleId: Value(capsuleId),
      mediaId: Value(mediaId),
      position: Value(position),
    );
  }

  factory CapsuleMediaLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CapsuleMediaLink(
      capsuleId: serializer.fromJson<String>(json['capsuleId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'capsuleId': serializer.toJson<String>(capsuleId),
      'mediaId': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
    };
  }

  CapsuleMediaLink copyWith({
    String? capsuleId,
    String? mediaId,
    int? position,
  }) => CapsuleMediaLink(
    capsuleId: capsuleId ?? this.capsuleId,
    mediaId: mediaId ?? this.mediaId,
    position: position ?? this.position,
  );
  CapsuleMediaLink copyWithCompanion(CapsuleMediaCompanion data) {
    return CapsuleMediaLink(
      capsuleId: data.capsuleId.present ? data.capsuleId.value : this.capsuleId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CapsuleMediaLink(')
          ..write('capsuleId: $capsuleId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(capsuleId, mediaId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CapsuleMediaLink &&
          other.capsuleId == this.capsuleId &&
          other.mediaId == this.mediaId &&
          other.position == this.position);
}

class CapsuleMediaCompanion extends UpdateCompanion<CapsuleMediaLink> {
  final Value<String> capsuleId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<int> rowid;
  const CapsuleMediaCompanion({
    this.capsuleId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CapsuleMediaCompanion.insert({
    required String capsuleId,
    required String mediaId,
    required int position,
    this.rowid = const Value.absent(),
  }) : capsuleId = Value(capsuleId),
       mediaId = Value(mediaId),
       position = Value(position);
  static Insertable<CapsuleMediaLink> custom({
    Expression<String>? capsuleId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (capsuleId != null) 'capsule_id': capsuleId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CapsuleMediaCompanion copyWith({
    Value<String>? capsuleId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return CapsuleMediaCompanion(
      capsuleId: capsuleId ?? this.capsuleId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (capsuleId.present) {
      map['capsule_id'] = Variable<String>(capsuleId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CapsuleMediaCompanion(')
          ..write('capsuleId: $capsuleId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReactionKindsTable extends ReactionKinds
    with TableInfo<$ReactionKindsTable, ReactionKind> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReactionKindsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    emoji,
    label,
    position,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reaction_kinds';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReactionKind> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReactionKind map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReactionKind(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ReactionKindsTable createAlias(String alias) {
    return $ReactionKindsTable(attachedDatabase, alias);
  }
}

class ReactionKind extends DataClass implements Insertable<ReactionKind> {
  final String id;
  final String familyId;
  final String emoji;
  final String label;
  final int position;
  final DateTime? deletedAt;
  const ReactionKind({
    required this.id,
    required this.familyId,
    required this.emoji,
    required this.label,
    required this.position,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['emoji'] = Variable<String>(emoji);
    map['label'] = Variable<String>(label);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ReactionKindsCompanion toCompanion(bool nullToAbsent) {
    return ReactionKindsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      emoji: Value(emoji),
      label: Value(label),
      position: Value(position),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ReactionKind.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReactionKind(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      emoji: serializer.fromJson<String>(json['emoji']),
      label: serializer.fromJson<String>(json['label']),
      position: serializer.fromJson<int>(json['position']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'emoji': serializer.toJson<String>(emoji),
      'label': serializer.toJson<String>(label),
      'position': serializer.toJson<int>(position),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ReactionKind copyWith({
    String? id,
    String? familyId,
    String? emoji,
    String? label,
    int? position,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ReactionKind(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    emoji: emoji ?? this.emoji,
    label: label ?? this.label,
    position: position ?? this.position,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ReactionKind copyWithCompanion(ReactionKindsCompanion data) {
    return ReactionKind(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      label: data.label.present ? data.label.value : this.label,
      position: data.position.present ? data.position.value : this.position,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReactionKind(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('emoji: $emoji, ')
          ..write('label: $label, ')
          ..write('position: $position, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, familyId, emoji, label, position, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReactionKind &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.emoji == this.emoji &&
          other.label == this.label &&
          other.position == this.position &&
          other.deletedAt == this.deletedAt);
}

class ReactionKindsCompanion extends UpdateCompanion<ReactionKind> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> emoji;
  final Value<String> label;
  final Value<int> position;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ReactionKindsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.emoji = const Value.absent(),
    this.label = const Value.absent(),
    this.position = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReactionKindsCompanion.insert({
    required String id,
    required String familyId,
    required String emoji,
    required String label,
    required int position,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       emoji = Value(emoji),
       label = Value(label),
       position = Value(position);
  static Insertable<ReactionKind> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? emoji,
    Expression<String>? label,
    Expression<int>? position,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (emoji != null) 'emoji': emoji,
      if (label != null) 'label': label,
      if (position != null) 'position': position,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReactionKindsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? emoji,
    Value<String>? label,
    Value<int>? position,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ReactionKindsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      emoji: emoji ?? this.emoji,
      label: label ?? this.label,
      position: position ?? this.position,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReactionKindsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('emoji: $emoji, ')
          ..write('label: $label, ')
          ..write('position: $position, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklyQuestionsTable extends WeeklyQuestions
    with TableInfo<$WeeklyQuestionsTable, WeeklyQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<DateTime> weekStart = GeneratedColumn<DateTime>(
    'week_start',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proposedByMembershipIdMeta =
      const VerificationMeta('proposedByMembershipId');
  @override
  late final GeneratedColumn<String> proposedByMembershipId =
      GeneratedColumn<String>(
        'proposed_by_membership_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    body,
    weekStart,
    proposedByMembershipId,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklyQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    }
    if (data.containsKey('proposed_by_membership_id')) {
      context.handle(
        _proposedByMembershipIdMeta,
        proposedByMembershipId.isAcceptableOrUnknown(
          data['proposed_by_membership_id']!,
          _proposedByMembershipIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklyQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}week_start'],
      ),
      proposedByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposed_by_membership_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $WeeklyQuestionsTable createAlias(String alias) {
    return $WeeklyQuestionsTable(attachedDatabase, alias);
  }
}

class WeeklyQuestion extends DataClass implements Insertable<WeeklyQuestion> {
  final String id;
  final String familyId;
  final String body;
  final DateTime? weekStart;
  final String? proposedByMembershipId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const WeeklyQuestion({
    required this.id,
    required this.familyId,
    required this.body,
    this.weekStart,
    this.proposedByMembershipId,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || weekStart != null) {
      map['week_start'] = Variable<DateTime>(weekStart);
    }
    if (!nullToAbsent || proposedByMembershipId != null) {
      map['proposed_by_membership_id'] = Variable<String>(
        proposedByMembershipId,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WeeklyQuestionsCompanion toCompanion(bool nullToAbsent) {
    return WeeklyQuestionsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      body: Value(body),
      weekStart: weekStart == null && nullToAbsent
          ? const Value.absent()
          : Value(weekStart),
      proposedByMembershipId: proposedByMembershipId == null && nullToAbsent
          ? const Value.absent()
          : Value(proposedByMembershipId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WeeklyQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyQuestion(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      body: serializer.fromJson<String>(json['body']),
      weekStart: serializer.fromJson<DateTime?>(json['weekStart']),
      proposedByMembershipId: serializer.fromJson<String?>(
        json['proposedByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'body': serializer.toJson<String>(body),
      'weekStart': serializer.toJson<DateTime?>(weekStart),
      'proposedByMembershipId': serializer.toJson<String?>(
        proposedByMembershipId,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  WeeklyQuestion copyWith({
    String? id,
    String? familyId,
    String? body,
    Value<DateTime?> weekStart = const Value.absent(),
    Value<String?> proposedByMembershipId = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => WeeklyQuestion(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    body: body ?? this.body,
    weekStart: weekStart.present ? weekStart.value : this.weekStart,
    proposedByMembershipId: proposedByMembershipId.present
        ? proposedByMembershipId.value
        : this.proposedByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  WeeklyQuestion copyWithCompanion(WeeklyQuestionsCompanion data) {
    return WeeklyQuestion(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      body: data.body.present ? data.body.value : this.body,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      proposedByMembershipId: data.proposedByMembershipId.present
          ? data.proposedByMembershipId.value
          : this.proposedByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyQuestion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('body: $body, ')
          ..write('weekStart: $weekStart, ')
          ..write('proposedByMembershipId: $proposedByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    body,
    weekStart,
    proposedByMembershipId,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyQuestion &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.body == this.body &&
          other.weekStart == this.weekStart &&
          other.proposedByMembershipId == this.proposedByMembershipId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class WeeklyQuestionsCompanion extends UpdateCompanion<WeeklyQuestion> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> body;
  final Value<DateTime?> weekStart;
  final Value<String?> proposedByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WeeklyQuestionsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.body = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.proposedByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklyQuestionsCompanion.insert({
    required String id,
    required String familyId,
    required String body,
    this.weekStart = const Value.absent(),
    this.proposedByMembershipId = const Value.absent(),
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<WeeklyQuestion> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? body,
    Expression<DateTime>? weekStart,
    Expression<String>? proposedByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (body != null) 'body': body,
      if (weekStart != null) 'week_start': weekStart,
      if (proposedByMembershipId != null)
        'proposed_by_membership_id': proposedByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklyQuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? body,
    Value<DateTime?>? weekStart,
    Value<String?>? proposedByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return WeeklyQuestionsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      body: body ?? this.body,
      weekStart: weekStart ?? this.weekStart,
      proposedByMembershipId:
          proposedByMembershipId ?? this.proposedByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<DateTime>(weekStart.value);
    }
    if (proposedByMembershipId.present) {
      map['proposed_by_membership_id'] = Variable<String>(
        proposedByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('body: $body, ')
          ..write('weekStart: $weekStart, ')
          ..write('proposedByMembershipId: $proposedByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionAnswersTable extends QuestionAnswers
    with TableInfo<$QuestionAnswersTable, QuestionAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    authorMembershipId,
    body,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $QuestionAnswersTable createAlias(String alias) {
    return $QuestionAnswersTable(attachedDatabase, alias);
  }
}

class QuestionAnswer extends DataClass implements Insertable<QuestionAnswer> {
  final String id;
  final String questionId;
  final String authorMembershipId;
  final String body;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const QuestionAnswer({
    required this.id,
    required this.questionId,
    required this.authorMembershipId,
    required this.body,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  QuestionAnswersCompanion toCompanion(bool nullToAbsent) {
    return QuestionAnswersCompanion(
      id: Value(id),
      questionId: Value(questionId),
      authorMembershipId: Value(authorMembershipId),
      body: Value(body),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory QuestionAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionAnswer(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  QuestionAnswer copyWith({
    String? id,
    String? questionId,
    String? authorMembershipId,
    String? body,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => QuestionAnswer(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  QuestionAnswer copyWithCompanion(QuestionAnswersCompanion data) {
    return QuestionAnswer(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAnswer(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    questionId,
    authorMembershipId,
    body,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionAnswer &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class QuestionAnswersCompanion extends UpdateCompanion<QuestionAnswer> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<String> authorMembershipId;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const QuestionAnswersCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionAnswersCompanion.insert({
    required String id,
    required String questionId,
    required String authorMembershipId,
    required String body,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       authorMembershipId = Value(authorMembershipId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<QuestionAnswer> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<String>? authorMembershipId,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionAnswersCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<String>? authorMembershipId,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return QuestionAnswersCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAnswersCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SecretSantasTable extends SecretSantas
    with TableInfo<$SecretSantasTable, SecretSanta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SecretSantasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _budgetMeta = const VerificationMeta('budget');
  @override
  late final GeneratedColumn<String> budget = GeneratedColumn<String>(
    'budget',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exchangeDateMeta = const VerificationMeta(
    'exchangeDate',
  );
  @override
  late final GeneratedColumn<DateTime> exchangeDate = GeneratedColumn<DateTime>(
    'exchange_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMembershipIdMeta =
      const VerificationMeta('createdByMembershipId');
  @override
  late final GeneratedColumn<String> createdByMembershipId =
      GeneratedColumn<String>(
        'created_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drawnAtMeta = const VerificationMeta(
    'drawnAt',
  );
  @override
  late final GeneratedColumn<DateTime> drawnAt = GeneratedColumn<DateTime>(
    'drawn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    title,
    budget,
    exchangeDate,
    createdByMembershipId,
    createdAt,
    drawnAt,
    deletedAt,
    eventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'secret_santas';
  @override
  VerificationContext validateIntegrity(
    Insertable<SecretSanta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('budget')) {
      context.handle(
        _budgetMeta,
        budget.isAcceptableOrUnknown(data['budget']!, _budgetMeta),
      );
    }
    if (data.containsKey('exchange_date')) {
      context.handle(
        _exchangeDateMeta,
        exchangeDate.isAcceptableOrUnknown(
          data['exchange_date']!,
          _exchangeDateMeta,
        ),
      );
    }
    if (data.containsKey('created_by_membership_id')) {
      context.handle(
        _createdByMembershipIdMeta,
        createdByMembershipId.isAcceptableOrUnknown(
          data['created_by_membership_id']!,
          _createdByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByMembershipIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('drawn_at')) {
      context.handle(
        _drawnAtMeta,
        drawnAt.isAcceptableOrUnknown(data['drawn_at']!, _drawnAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SecretSanta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SecretSanta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      budget: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}budget'],
      ),
      exchangeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exchange_date'],
      ),
      createdByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_membership_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      drawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}drawn_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
    );
  }

  @override
  $SecretSantasTable createAlias(String alias) {
    return $SecretSantasTable(attachedDatabase, alias);
  }
}

class SecretSanta extends DataClass implements Insertable<SecretSanta> {
  final String id;
  final String familyId;
  final String title;
  final String? budget;
  final DateTime? exchangeDate;
  final String createdByMembershipId;
  final DateTime createdAt;
  final DateTime? drawnAt;
  final DateTime? deletedAt;

  /// v11: el plan en el que se intercambian los regalos (Nochebuena).
  final String? eventId;
  const SecretSanta({
    required this.id,
    required this.familyId,
    required this.title,
    this.budget,
    this.exchangeDate,
    required this.createdByMembershipId,
    required this.createdAt,
    this.drawnAt,
    this.deletedAt,
    this.eventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || budget != null) {
      map['budget'] = Variable<String>(budget);
    }
    if (!nullToAbsent || exchangeDate != null) {
      map['exchange_date'] = Variable<DateTime>(exchangeDate);
    }
    map['created_by_membership_id'] = Variable<String>(createdByMembershipId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || drawnAt != null) {
      map['drawn_at'] = Variable<DateTime>(drawnAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    return map;
  }

  SecretSantasCompanion toCompanion(bool nullToAbsent) {
    return SecretSantasCompanion(
      id: Value(id),
      familyId: Value(familyId),
      title: Value(title),
      budget: budget == null && nullToAbsent
          ? const Value.absent()
          : Value(budget),
      exchangeDate: exchangeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeDate),
      createdByMembershipId: Value(createdByMembershipId),
      createdAt: Value(createdAt),
      drawnAt: drawnAt == null && nullToAbsent
          ? const Value.absent()
          : Value(drawnAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
    );
  }

  factory SecretSanta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SecretSanta(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      title: serializer.fromJson<String>(json['title']),
      budget: serializer.fromJson<String?>(json['budget']),
      exchangeDate: serializer.fromJson<DateTime?>(json['exchangeDate']),
      createdByMembershipId: serializer.fromJson<String>(
        json['createdByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      drawnAt: serializer.fromJson<DateTime?>(json['drawnAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      eventId: serializer.fromJson<String?>(json['eventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'title': serializer.toJson<String>(title),
      'budget': serializer.toJson<String?>(budget),
      'exchangeDate': serializer.toJson<DateTime?>(exchangeDate),
      'createdByMembershipId': serializer.toJson<String>(createdByMembershipId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'drawnAt': serializer.toJson<DateTime?>(drawnAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'eventId': serializer.toJson<String?>(eventId),
    };
  }

  SecretSanta copyWith({
    String? id,
    String? familyId,
    String? title,
    Value<String?> budget = const Value.absent(),
    Value<DateTime?> exchangeDate = const Value.absent(),
    String? createdByMembershipId,
    DateTime? createdAt,
    Value<DateTime?> drawnAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> eventId = const Value.absent(),
  }) => SecretSanta(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    title: title ?? this.title,
    budget: budget.present ? budget.value : this.budget,
    exchangeDate: exchangeDate.present ? exchangeDate.value : this.exchangeDate,
    createdByMembershipId: createdByMembershipId ?? this.createdByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    drawnAt: drawnAt.present ? drawnAt.value : this.drawnAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    eventId: eventId.present ? eventId.value : this.eventId,
  );
  SecretSanta copyWithCompanion(SecretSantasCompanion data) {
    return SecretSanta(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      title: data.title.present ? data.title.value : this.title,
      budget: data.budget.present ? data.budget.value : this.budget,
      exchangeDate: data.exchangeDate.present
          ? data.exchangeDate.value
          : this.exchangeDate,
      createdByMembershipId: data.createdByMembershipId.present
          ? data.createdByMembershipId.value
          : this.createdByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      drawnAt: data.drawnAt.present ? data.drawnAt.value : this.drawnAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SecretSanta(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('budget: $budget, ')
          ..write('exchangeDate: $exchangeDate, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('drawnAt: $drawnAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    title,
    budget,
    exchangeDate,
    createdByMembershipId,
    createdAt,
    drawnAt,
    deletedAt,
    eventId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SecretSanta &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.title == this.title &&
          other.budget == this.budget &&
          other.exchangeDate == this.exchangeDate &&
          other.createdByMembershipId == this.createdByMembershipId &&
          other.createdAt == this.createdAt &&
          other.drawnAt == this.drawnAt &&
          other.deletedAt == this.deletedAt &&
          other.eventId == this.eventId);
}

class SecretSantasCompanion extends UpdateCompanion<SecretSanta> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> title;
  final Value<String?> budget;
  final Value<DateTime?> exchangeDate;
  final Value<String> createdByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> drawnAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> eventId;
  final Value<int> rowid;
  const SecretSantasCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.title = const Value.absent(),
    this.budget = const Value.absent(),
    this.exchangeDate = const Value.absent(),
    this.createdByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.drawnAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SecretSantasCompanion.insert({
    required String id,
    required String familyId,
    required String title,
    this.budget = const Value.absent(),
    this.exchangeDate = const Value.absent(),
    required String createdByMembershipId,
    required DateTime createdAt,
    this.drawnAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       title = Value(title),
       createdByMembershipId = Value(createdByMembershipId),
       createdAt = Value(createdAt);
  static Insertable<SecretSanta> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? title,
    Expression<String>? budget,
    Expression<DateTime>? exchangeDate,
    Expression<String>? createdByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? drawnAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? eventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (title != null) 'title': title,
      if (budget != null) 'budget': budget,
      if (exchangeDate != null) 'exchange_date': exchangeDate,
      if (createdByMembershipId != null)
        'created_by_membership_id': createdByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (drawnAt != null) 'drawn_at': drawnAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (eventId != null) 'event_id': eventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SecretSantasCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? title,
    Value<String?>? budget,
    Value<DateTime?>? exchangeDate,
    Value<String>? createdByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? drawnAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? eventId,
    Value<int>? rowid,
  }) {
    return SecretSantasCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      title: title ?? this.title,
      budget: budget ?? this.budget,
      exchangeDate: exchangeDate ?? this.exchangeDate,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      drawnAt: drawnAt ?? this.drawnAt,
      deletedAt: deletedAt ?? this.deletedAt,
      eventId: eventId ?? this.eventId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (budget.present) {
      map['budget'] = Variable<String>(budget.value);
    }
    if (exchangeDate.present) {
      map['exchange_date'] = Variable<DateTime>(exchangeDate.value);
    }
    if (createdByMembershipId.present) {
      map['created_by_membership_id'] = Variable<String>(
        createdByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (drawnAt.present) {
      map['drawn_at'] = Variable<DateTime>(drawnAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SecretSantasCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('budget: $budget, ')
          ..write('exchangeDate: $exchangeDate, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('drawnAt: $drawnAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('eventId: $eventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SantaParticipantsTable extends SantaParticipants
    with TableInfo<$SantaParticipantsTable, SantaParticipant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SantaParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drawIdMeta = const VerificationMeta('drawId');
  @override
  late final GeneratedColumn<String> drawId = GeneratedColumn<String>(
    'draw_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [drawId, personId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'santa_participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<SantaParticipant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draw_id')) {
      context.handle(
        _drawIdMeta,
        drawId.isAcceptableOrUnknown(data['draw_id']!, _drawIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drawIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drawId, personId};
  @override
  SantaParticipant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SantaParticipant(
      drawId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
    );
  }

  @override
  $SantaParticipantsTable createAlias(String alias) {
    return $SantaParticipantsTable(attachedDatabase, alias);
  }
}

class SantaParticipant extends DataClass
    implements Insertable<SantaParticipant> {
  final String drawId;
  final String personId;
  const SantaParticipant({required this.drawId, required this.personId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draw_id'] = Variable<String>(drawId);
    map['person_id'] = Variable<String>(personId);
    return map;
  }

  SantaParticipantsCompanion toCompanion(bool nullToAbsent) {
    return SantaParticipantsCompanion(
      drawId: Value(drawId),
      personId: Value(personId),
    );
  }

  factory SantaParticipant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SantaParticipant(
      drawId: serializer.fromJson<String>(json['drawId']),
      personId: serializer.fromJson<String>(json['personId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drawId': serializer.toJson<String>(drawId),
      'personId': serializer.toJson<String>(personId),
    };
  }

  SantaParticipant copyWith({String? drawId, String? personId}) =>
      SantaParticipant(
        drawId: drawId ?? this.drawId,
        personId: personId ?? this.personId,
      );
  SantaParticipant copyWithCompanion(SantaParticipantsCompanion data) {
    return SantaParticipant(
      drawId: data.drawId.present ? data.drawId.value : this.drawId,
      personId: data.personId.present ? data.personId.value : this.personId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SantaParticipant(')
          ..write('drawId: $drawId, ')
          ..write('personId: $personId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drawId, personId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SantaParticipant &&
          other.drawId == this.drawId &&
          other.personId == this.personId);
}

class SantaParticipantsCompanion extends UpdateCompanion<SantaParticipant> {
  final Value<String> drawId;
  final Value<String> personId;
  final Value<int> rowid;
  const SantaParticipantsCompanion({
    this.drawId = const Value.absent(),
    this.personId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SantaParticipantsCompanion.insert({
    required String drawId,
    required String personId,
    this.rowid = const Value.absent(),
  }) : drawId = Value(drawId),
       personId = Value(personId);
  static Insertable<SantaParticipant> custom({
    Expression<String>? drawId,
    Expression<String>? personId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drawId != null) 'draw_id': drawId,
      if (personId != null) 'person_id': personId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SantaParticipantsCompanion copyWith({
    Value<String>? drawId,
    Value<String>? personId,
    Value<int>? rowid,
  }) {
    return SantaParticipantsCompanion(
      drawId: drawId ?? this.drawId,
      personId: personId ?? this.personId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drawId.present) {
      map['draw_id'] = Variable<String>(drawId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SantaParticipantsCompanion(')
          ..write('drawId: $drawId, ')
          ..write('personId: $personId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SantaExclusionsTable extends SantaExclusions
    with TableInfo<$SantaExclusionsTable, SantaExclusion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SantaExclusionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drawIdMeta = const VerificationMeta('drawId');
  @override
  late final GeneratedColumn<String> drawId = GeneratedColumn<String>(
    'draw_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAMeta = const VerificationMeta(
    'personA',
  );
  @override
  late final GeneratedColumn<String> personA = GeneratedColumn<String>(
    'person_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personBMeta = const VerificationMeta(
    'personB',
  );
  @override
  late final GeneratedColumn<String> personB = GeneratedColumn<String>(
    'person_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [drawId, personA, personB];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'santa_exclusions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SantaExclusion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draw_id')) {
      context.handle(
        _drawIdMeta,
        drawId.isAcceptableOrUnknown(data['draw_id']!, _drawIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drawIdMeta);
    }
    if (data.containsKey('person_a')) {
      context.handle(
        _personAMeta,
        personA.isAcceptableOrUnknown(data['person_a']!, _personAMeta),
      );
    } else if (isInserting) {
      context.missing(_personAMeta);
    }
    if (data.containsKey('person_b')) {
      context.handle(
        _personBMeta,
        personB.isAcceptableOrUnknown(data['person_b']!, _personBMeta),
      );
    } else if (isInserting) {
      context.missing(_personBMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drawId, personA, personB};
  @override
  SantaExclusion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SantaExclusion(
      drawId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw_id'],
      )!,
      personA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_a'],
      )!,
      personB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_b'],
      )!,
    );
  }

  @override
  $SantaExclusionsTable createAlias(String alias) {
    return $SantaExclusionsTable(attachedDatabase, alias);
  }
}

class SantaExclusion extends DataClass implements Insertable<SantaExclusion> {
  final String drawId;
  final String personA;
  final String personB;
  const SantaExclusion({
    required this.drawId,
    required this.personA,
    required this.personB,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draw_id'] = Variable<String>(drawId);
    map['person_a'] = Variable<String>(personA);
    map['person_b'] = Variable<String>(personB);
    return map;
  }

  SantaExclusionsCompanion toCompanion(bool nullToAbsent) {
    return SantaExclusionsCompanion(
      drawId: Value(drawId),
      personA: Value(personA),
      personB: Value(personB),
    );
  }

  factory SantaExclusion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SantaExclusion(
      drawId: serializer.fromJson<String>(json['drawId']),
      personA: serializer.fromJson<String>(json['personA']),
      personB: serializer.fromJson<String>(json['personB']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drawId': serializer.toJson<String>(drawId),
      'personA': serializer.toJson<String>(personA),
      'personB': serializer.toJson<String>(personB),
    };
  }

  SantaExclusion copyWith({String? drawId, String? personA, String? personB}) =>
      SantaExclusion(
        drawId: drawId ?? this.drawId,
        personA: personA ?? this.personA,
        personB: personB ?? this.personB,
      );
  SantaExclusion copyWithCompanion(SantaExclusionsCompanion data) {
    return SantaExclusion(
      drawId: data.drawId.present ? data.drawId.value : this.drawId,
      personA: data.personA.present ? data.personA.value : this.personA,
      personB: data.personB.present ? data.personB.value : this.personB,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SantaExclusion(')
          ..write('drawId: $drawId, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drawId, personA, personB);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SantaExclusion &&
          other.drawId == this.drawId &&
          other.personA == this.personA &&
          other.personB == this.personB);
}

class SantaExclusionsCompanion extends UpdateCompanion<SantaExclusion> {
  final Value<String> drawId;
  final Value<String> personA;
  final Value<String> personB;
  final Value<int> rowid;
  const SantaExclusionsCompanion({
    this.drawId = const Value.absent(),
    this.personA = const Value.absent(),
    this.personB = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SantaExclusionsCompanion.insert({
    required String drawId,
    required String personA,
    required String personB,
    this.rowid = const Value.absent(),
  }) : drawId = Value(drawId),
       personA = Value(personA),
       personB = Value(personB);
  static Insertable<SantaExclusion> custom({
    Expression<String>? drawId,
    Expression<String>? personA,
    Expression<String>? personB,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drawId != null) 'draw_id': drawId,
      if (personA != null) 'person_a': personA,
      if (personB != null) 'person_b': personB,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SantaExclusionsCompanion copyWith({
    Value<String>? drawId,
    Value<String>? personA,
    Value<String>? personB,
    Value<int>? rowid,
  }) {
    return SantaExclusionsCompanion(
      drawId: drawId ?? this.drawId,
      personA: personA ?? this.personA,
      personB: personB ?? this.personB,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drawId.present) {
      map['draw_id'] = Variable<String>(drawId.value);
    }
    if (personA.present) {
      map['person_a'] = Variable<String>(personA.value);
    }
    if (personB.present) {
      map['person_b'] = Variable<String>(personB.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SantaExclusionsCompanion(')
          ..write('drawId: $drawId, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SantaAssignmentsTable extends SantaAssignments
    with TableInfo<$SantaAssignmentsTable, SantaAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SantaAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drawIdMeta = const VerificationMeta('drawId');
  @override
  late final GeneratedColumn<String> drawId = GeneratedColumn<String>(
    'draw_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _giverPersonIdMeta = const VerificationMeta(
    'giverPersonId',
  );
  @override
  late final GeneratedColumn<String> giverPersonId = GeneratedColumn<String>(
    'giver_person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiverPersonIdMeta = const VerificationMeta(
    'receiverPersonId',
  );
  @override
  late final GeneratedColumn<String> receiverPersonId = GeneratedColumn<String>(
    'receiver_person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    drawId,
    giverPersonId,
    receiverPersonId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'santa_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SantaAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draw_id')) {
      context.handle(
        _drawIdMeta,
        drawId.isAcceptableOrUnknown(data['draw_id']!, _drawIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drawIdMeta);
    }
    if (data.containsKey('giver_person_id')) {
      context.handle(
        _giverPersonIdMeta,
        giverPersonId.isAcceptableOrUnknown(
          data['giver_person_id']!,
          _giverPersonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_giverPersonIdMeta);
    }
    if (data.containsKey('receiver_person_id')) {
      context.handle(
        _receiverPersonIdMeta,
        receiverPersonId.isAcceptableOrUnknown(
          data['receiver_person_id']!,
          _receiverPersonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receiverPersonIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drawId, giverPersonId};
  @override
  SantaAssignment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SantaAssignment(
      drawId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draw_id'],
      )!,
      giverPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}giver_person_id'],
      )!,
      receiverPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receiver_person_id'],
      )!,
    );
  }

  @override
  $SantaAssignmentsTable createAlias(String alias) {
    return $SantaAssignmentsTable(attachedDatabase, alias);
  }
}

class SantaAssignment extends DataClass implements Insertable<SantaAssignment> {
  final String drawId;
  final String giverPersonId;
  final String receiverPersonId;
  const SantaAssignment({
    required this.drawId,
    required this.giverPersonId,
    required this.receiverPersonId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draw_id'] = Variable<String>(drawId);
    map['giver_person_id'] = Variable<String>(giverPersonId);
    map['receiver_person_id'] = Variable<String>(receiverPersonId);
    return map;
  }

  SantaAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return SantaAssignmentsCompanion(
      drawId: Value(drawId),
      giverPersonId: Value(giverPersonId),
      receiverPersonId: Value(receiverPersonId),
    );
  }

  factory SantaAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SantaAssignment(
      drawId: serializer.fromJson<String>(json['drawId']),
      giverPersonId: serializer.fromJson<String>(json['giverPersonId']),
      receiverPersonId: serializer.fromJson<String>(json['receiverPersonId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drawId': serializer.toJson<String>(drawId),
      'giverPersonId': serializer.toJson<String>(giverPersonId),
      'receiverPersonId': serializer.toJson<String>(receiverPersonId),
    };
  }

  SantaAssignment copyWith({
    String? drawId,
    String? giverPersonId,
    String? receiverPersonId,
  }) => SantaAssignment(
    drawId: drawId ?? this.drawId,
    giverPersonId: giverPersonId ?? this.giverPersonId,
    receiverPersonId: receiverPersonId ?? this.receiverPersonId,
  );
  SantaAssignment copyWithCompanion(SantaAssignmentsCompanion data) {
    return SantaAssignment(
      drawId: data.drawId.present ? data.drawId.value : this.drawId,
      giverPersonId: data.giverPersonId.present
          ? data.giverPersonId.value
          : this.giverPersonId,
      receiverPersonId: data.receiverPersonId.present
          ? data.receiverPersonId.value
          : this.receiverPersonId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SantaAssignment(')
          ..write('drawId: $drawId, ')
          ..write('giverPersonId: $giverPersonId, ')
          ..write('receiverPersonId: $receiverPersonId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drawId, giverPersonId, receiverPersonId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SantaAssignment &&
          other.drawId == this.drawId &&
          other.giverPersonId == this.giverPersonId &&
          other.receiverPersonId == this.receiverPersonId);
}

class SantaAssignmentsCompanion extends UpdateCompanion<SantaAssignment> {
  final Value<String> drawId;
  final Value<String> giverPersonId;
  final Value<String> receiverPersonId;
  final Value<int> rowid;
  const SantaAssignmentsCompanion({
    this.drawId = const Value.absent(),
    this.giverPersonId = const Value.absent(),
    this.receiverPersonId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SantaAssignmentsCompanion.insert({
    required String drawId,
    required String giverPersonId,
    required String receiverPersonId,
    this.rowid = const Value.absent(),
  }) : drawId = Value(drawId),
       giverPersonId = Value(giverPersonId),
       receiverPersonId = Value(receiverPersonId);
  static Insertable<SantaAssignment> custom({
    Expression<String>? drawId,
    Expression<String>? giverPersonId,
    Expression<String>? receiverPersonId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drawId != null) 'draw_id': drawId,
      if (giverPersonId != null) 'giver_person_id': giverPersonId,
      if (receiverPersonId != null) 'receiver_person_id': receiverPersonId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SantaAssignmentsCompanion copyWith({
    Value<String>? drawId,
    Value<String>? giverPersonId,
    Value<String>? receiverPersonId,
    Value<int>? rowid,
  }) {
    return SantaAssignmentsCompanion(
      drawId: drawId ?? this.drawId,
      giverPersonId: giverPersonId ?? this.giverPersonId,
      receiverPersonId: receiverPersonId ?? this.receiverPersonId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drawId.present) {
      map['draw_id'] = Variable<String>(drawId.value);
    }
    if (giverPersonId.present) {
      map['giver_person_id'] = Variable<String>(giverPersonId.value);
    }
    if (receiverPersonId.present) {
      map['receiver_person_id'] = Variable<String>(receiverPersonId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SantaAssignmentsCompanion(')
          ..write('drawId: $drawId, ')
          ..write('giverPersonId: $giverPersonId, ')
          ..write('receiverPersonId: $receiverPersonId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VoiceStoriesTable extends VoiceStories
    with TableInfo<$VoiceStoriesTable, VoiceStory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceStoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _narratorPersonIdMeta = const VerificationMeta(
    'narratorPersonId',
  );
  @override
  late final GeneratedColumn<String> narratorPersonId = GeneratedColumn<String>(
    'narrator_person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedByMembershipIdMeta =
      const VerificationMeta('recordedByMembershipId');
  @override
  late final GeneratedColumn<String> recordedByMembershipId =
      GeneratedColumn<String>(
        'recorded_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    narratorPersonId,
    recordedByMembershipId,
    prompt,
    sha256,
    audioPath,
    durationSeconds,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceStory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('narrator_person_id')) {
      context.handle(
        _narratorPersonIdMeta,
        narratorPersonId.isAcceptableOrUnknown(
          data['narrator_person_id']!,
          _narratorPersonIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_narratorPersonIdMeta);
    }
    if (data.containsKey('recorded_by_membership_id')) {
      context.handle(
        _recordedByMembershipIdMeta,
        recordedByMembershipId.isAcceptableOrUnknown(
          data['recorded_by_membership_id']!,
          _recordedByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedByMembershipIdMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    } else if (isInserting) {
      context.missing(_audioPathMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceStory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceStory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      narratorPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}narrator_person_id'],
      )!,
      recordedByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by_membership_id'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $VoiceStoriesTable createAlias(String alias) {
    return $VoiceStoriesTable(attachedDatabase, alias);
  }
}

class VoiceStory extends DataClass implements Insertable<VoiceStory> {
  final String id;
  final String familyId;
  final String narratorPersonId;
  final String recordedByMembershipId;
  final String prompt;
  final String sha256;
  final String audioPath;
  final int durationSeconds;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const VoiceStory({
    required this.id,
    required this.familyId,
    required this.narratorPersonId,
    required this.recordedByMembershipId,
    required this.prompt,
    required this.sha256,
    required this.audioPath,
    required this.durationSeconds,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['narrator_person_id'] = Variable<String>(narratorPersonId);
    map['recorded_by_membership_id'] = Variable<String>(recordedByMembershipId);
    map['prompt'] = Variable<String>(prompt);
    map['sha256'] = Variable<String>(sha256);
    map['audio_path'] = Variable<String>(audioPath);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  VoiceStoriesCompanion toCompanion(bool nullToAbsent) {
    return VoiceStoriesCompanion(
      id: Value(id),
      familyId: Value(familyId),
      narratorPersonId: Value(narratorPersonId),
      recordedByMembershipId: Value(recordedByMembershipId),
      prompt: Value(prompt),
      sha256: Value(sha256),
      audioPath: Value(audioPath),
      durationSeconds: Value(durationSeconds),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory VoiceStory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceStory(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      narratorPersonId: serializer.fromJson<String>(json['narratorPersonId']),
      recordedByMembershipId: serializer.fromJson<String>(
        json['recordedByMembershipId'],
      ),
      prompt: serializer.fromJson<String>(json['prompt']),
      sha256: serializer.fromJson<String>(json['sha256']),
      audioPath: serializer.fromJson<String>(json['audioPath']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'narratorPersonId': serializer.toJson<String>(narratorPersonId),
      'recordedByMembershipId': serializer.toJson<String>(
        recordedByMembershipId,
      ),
      'prompt': serializer.toJson<String>(prompt),
      'sha256': serializer.toJson<String>(sha256),
      'audioPath': serializer.toJson<String>(audioPath),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  VoiceStory copyWith({
    String? id,
    String? familyId,
    String? narratorPersonId,
    String? recordedByMembershipId,
    String? prompt,
    String? sha256,
    String? audioPath,
    int? durationSeconds,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => VoiceStory(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    narratorPersonId: narratorPersonId ?? this.narratorPersonId,
    recordedByMembershipId:
        recordedByMembershipId ?? this.recordedByMembershipId,
    prompt: prompt ?? this.prompt,
    sha256: sha256 ?? this.sha256,
    audioPath: audioPath ?? this.audioPath,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  VoiceStory copyWithCompanion(VoiceStoriesCompanion data) {
    return VoiceStory(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      narratorPersonId: data.narratorPersonId.present
          ? data.narratorPersonId.value
          : this.narratorPersonId,
      recordedByMembershipId: data.recordedByMembershipId.present
          ? data.recordedByMembershipId.value
          : this.recordedByMembershipId,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceStory(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('narratorPersonId: $narratorPersonId, ')
          ..write('recordedByMembershipId: $recordedByMembershipId, ')
          ..write('prompt: $prompt, ')
          ..write('sha256: $sha256, ')
          ..write('audioPath: $audioPath, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    narratorPersonId,
    recordedByMembershipId,
    prompt,
    sha256,
    audioPath,
    durationSeconds,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceStory &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.narratorPersonId == this.narratorPersonId &&
          other.recordedByMembershipId == this.recordedByMembershipId &&
          other.prompt == this.prompt &&
          other.sha256 == this.sha256 &&
          other.audioPath == this.audioPath &&
          other.durationSeconds == this.durationSeconds &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class VoiceStoriesCompanion extends UpdateCompanion<VoiceStory> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> narratorPersonId;
  final Value<String> recordedByMembershipId;
  final Value<String> prompt;
  final Value<String> sha256;
  final Value<String> audioPath;
  final Value<int> durationSeconds;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const VoiceStoriesCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.narratorPersonId = const Value.absent(),
    this.recordedByMembershipId = const Value.absent(),
    this.prompt = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoiceStoriesCompanion.insert({
    required String id,
    required String familyId,
    required String narratorPersonId,
    required String recordedByMembershipId,
    required String prompt,
    required String sha256,
    required String audioPath,
    required int durationSeconds,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       narratorPersonId = Value(narratorPersonId),
       recordedByMembershipId = Value(recordedByMembershipId),
       prompt = Value(prompt),
       sha256 = Value(sha256),
       audioPath = Value(audioPath),
       durationSeconds = Value(durationSeconds),
       createdAt = Value(createdAt);
  static Insertable<VoiceStory> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? narratorPersonId,
    Expression<String>? recordedByMembershipId,
    Expression<String>? prompt,
    Expression<String>? sha256,
    Expression<String>? audioPath,
    Expression<int>? durationSeconds,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (narratorPersonId != null) 'narrator_person_id': narratorPersonId,
      if (recordedByMembershipId != null)
        'recorded_by_membership_id': recordedByMembershipId,
      if (prompt != null) 'prompt': prompt,
      if (sha256 != null) 'sha256': sha256,
      if (audioPath != null) 'audio_path': audioPath,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoiceStoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? narratorPersonId,
    Value<String>? recordedByMembershipId,
    Value<String>? prompt,
    Value<String>? sha256,
    Value<String>? audioPath,
    Value<int>? durationSeconds,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return VoiceStoriesCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      narratorPersonId: narratorPersonId ?? this.narratorPersonId,
      recordedByMembershipId:
          recordedByMembershipId ?? this.recordedByMembershipId,
      prompt: prompt ?? this.prompt,
      sha256: sha256 ?? this.sha256,
      audioPath: audioPath ?? this.audioPath,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (narratorPersonId.present) {
      map['narrator_person_id'] = Variable<String>(narratorPersonId.value);
    }
    if (recordedByMembershipId.present) {
      map['recorded_by_membership_id'] = Variable<String>(
        recordedByMembershipId.value,
      );
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceStoriesCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('narratorPersonId: $narratorPersonId, ')
          ..write('recordedByMembershipId: $recordedByMembershipId, ')
          ..write('prompt: $prompt, ')
          ..write('sha256: $sha256, ')
          ..write('audioPath: $audioPath, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationshipsTable extends Relationships
    with TableInfo<$RelationshipsTable, Relationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAMeta = const VerificationMeta(
    'personA',
  );
  @override
  late final GeneratedColumn<String> personA = GeneratedColumn<String>(
    'person_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personBMeta = const VerificationMeta(
    'personB',
  );
  @override
  late final GeneratedColumn<String> personB = GeneratedColumn<String>(
    'person_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    personA,
    personB,
    kind,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationships';
  @override
  VerificationContext validateIntegrity(
    Insertable<Relationship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('person_a')) {
      context.handle(
        _personAMeta,
        personA.isAcceptableOrUnknown(data['person_a']!, _personAMeta),
      );
    } else if (isInserting) {
      context.missing(_personAMeta);
    }
    if (data.containsKey('person_b')) {
      context.handle(
        _personBMeta,
        personB.isAcceptableOrUnknown(data['person_b']!, _personBMeta),
      );
    } else if (isInserting) {
      context.missing(_personBMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Relationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Relationship(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      personA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_a'],
      )!,
      personB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_b'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RelationshipsTable createAlias(String alias) {
    return $RelationshipsTable(attachedDatabase, alias);
  }
}

class Relationship extends DataClass implements Insertable<Relationship> {
  final String id;
  final String familyId;
  final String personA;
  final String personB;
  final String kind;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const Relationship({
    required this.id,
    required this.familyId,
    required this.personA,
    required this.personB,
    required this.kind,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['person_a'] = Variable<String>(personA);
    map['person_b'] = Variable<String>(personB);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RelationshipsCompanion toCompanion(bool nullToAbsent) {
    return RelationshipsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      personA: Value(personA),
      personB: Value(personB),
      kind: Value(kind),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Relationship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Relationship(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      personA: serializer.fromJson<String>(json['personA']),
      personB: serializer.fromJson<String>(json['personB']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'personA': serializer.toJson<String>(personA),
      'personB': serializer.toJson<String>(personB),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Relationship copyWith({
    String? id,
    String? familyId,
    String? personA,
    String? personB,
    String? kind,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Relationship(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    personA: personA ?? this.personA,
    personB: personB ?? this.personB,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Relationship copyWithCompanion(RelationshipsCompanion data) {
    return Relationship(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      personA: data.personA.present ? data.personA.value : this.personA,
      personB: data.personB.present ? data.personB.value : this.personB,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Relationship(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, familyId, personA, personB, kind, createdAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Relationship &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.personA == this.personA &&
          other.personB == this.personB &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class RelationshipsCompanion extends UpdateCompanion<Relationship> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> personA;
  final Value<String> personB;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RelationshipsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.personA = const Value.absent(),
    this.personB = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelationshipsCompanion.insert({
    required String id,
    required String familyId,
    required String personA,
    required String personB,
    required String kind,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       personA = Value(personA),
       personB = Value(personB),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<Relationship> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? personA,
    Expression<String>? personB,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (personA != null) 'person_a': personA,
      if (personB != null) 'person_b': personB,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelationshipsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? personA,
    Value<String>? personB,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RelationshipsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      personA: personA ?? this.personA,
      personB: personB ?? this.personB,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (personA.present) {
      map['person_a'] = Variable<String>(personA.value);
    }
    if (personB.present) {
      map['person_b'] = Variable<String>(personB.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatsTable extends Chats with TableInfo<$ChatsTable, Chat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyIdMeta = const VerificationMeta(
    'familyId',
  );
  @override
  late final GeneratedColumn<String> familyId = GeneratedColumn<String>(
    'family_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('💬'),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMembershipIdMeta =
      const VerificationMeta('createdByMembershipId');
  @override
  late final GeneratedColumn<String> createdByMembershipId =
      GeneratedColumn<String>(
        'created_by_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    familyId,
    title,
    emoji,
    photoPath,
    kind,
    createdByMembershipId,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chats';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family_id')) {
      context.handle(
        _familyIdMeta,
        familyId.isAcceptableOrUnknown(data['family_id']!, _familyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familyIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_by_membership_id')) {
      context.handle(
        _createdByMembershipIdMeta,
        createdByMembershipId.isAcceptableOrUnknown(
          data['created_by_membership_id']!,
          _createdByMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdByMembershipIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      familyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdByMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_membership_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ChatsTable createAlias(String alias) {
    return $ChatsTable(attachedDatabase, alias);
  }
}

class Chat extends DataClass implements Insertable<Chat> {
  final String id;
  final String familyId;
  final String title;
  final String emoji;
  final String? photoPath;
  final String kind;
  final String createdByMembershipId;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const Chat({
    required this.id,
    required this.familyId,
    required this.title,
    required this.emoji,
    this.photoPath,
    required this.kind,
    required this.createdByMembershipId,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family_id'] = Variable<String>(familyId);
    map['title'] = Variable<String>(title);
    map['emoji'] = Variable<String>(emoji);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['kind'] = Variable<String>(kind);
    map['created_by_membership_id'] = Variable<String>(createdByMembershipId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ChatsCompanion toCompanion(bool nullToAbsent) {
    return ChatsCompanion(
      id: Value(id),
      familyId: Value(familyId),
      title: Value(title),
      emoji: Value(emoji),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      kind: Value(kind),
      createdByMembershipId: Value(createdByMembershipId),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Chat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chat(
      id: serializer.fromJson<String>(json['id']),
      familyId: serializer.fromJson<String>(json['familyId']),
      title: serializer.fromJson<String>(json['title']),
      emoji: serializer.fromJson<String>(json['emoji']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      kind: serializer.fromJson<String>(json['kind']),
      createdByMembershipId: serializer.fromJson<String>(
        json['createdByMembershipId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'familyId': serializer.toJson<String>(familyId),
      'title': serializer.toJson<String>(title),
      'emoji': serializer.toJson<String>(emoji),
      'photoPath': serializer.toJson<String?>(photoPath),
      'kind': serializer.toJson<String>(kind),
      'createdByMembershipId': serializer.toJson<String>(createdByMembershipId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Chat copyWith({
    String? id,
    String? familyId,
    String? title,
    String? emoji,
    Value<String?> photoPath = const Value.absent(),
    String? kind,
    String? createdByMembershipId,
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Chat(
    id: id ?? this.id,
    familyId: familyId ?? this.familyId,
    title: title ?? this.title,
    emoji: emoji ?? this.emoji,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    kind: kind ?? this.kind,
    createdByMembershipId: createdByMembershipId ?? this.createdByMembershipId,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Chat copyWithCompanion(ChatsCompanion data) {
    return Chat(
      id: data.id.present ? data.id.value : this.id,
      familyId: data.familyId.present ? data.familyId.value : this.familyId,
      title: data.title.present ? data.title.value : this.title,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdByMembershipId: data.createdByMembershipId.present
          ? data.createdByMembershipId.value
          : this.createdByMembershipId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chat(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('photoPath: $photoPath, ')
          ..write('kind: $kind, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    familyId,
    title,
    emoji,
    photoPath,
    kind,
    createdByMembershipId,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chat &&
          other.id == this.id &&
          other.familyId == this.familyId &&
          other.title == this.title &&
          other.emoji == this.emoji &&
          other.photoPath == this.photoPath &&
          other.kind == this.kind &&
          other.createdByMembershipId == this.createdByMembershipId &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class ChatsCompanion extends UpdateCompanion<Chat> {
  final Value<String> id;
  final Value<String> familyId;
  final Value<String> title;
  final Value<String> emoji;
  final Value<String?> photoPath;
  final Value<String> kind;
  final Value<String> createdByMembershipId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ChatsCompanion({
    this.id = const Value.absent(),
    this.familyId = const Value.absent(),
    this.title = const Value.absent(),
    this.emoji = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdByMembershipId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatsCompanion.insert({
    required String id,
    required String familyId,
    required String title,
    this.emoji = const Value.absent(),
    this.photoPath = const Value.absent(),
    required String kind,
    required String createdByMembershipId,
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familyId = Value(familyId),
       title = Value(title),
       kind = Value(kind),
       createdByMembershipId = Value(createdByMembershipId),
       createdAt = Value(createdAt);
  static Insertable<Chat> custom({
    Expression<String>? id,
    Expression<String>? familyId,
    Expression<String>? title,
    Expression<String>? emoji,
    Expression<String>? photoPath,
    Expression<String>? kind,
    Expression<String>? createdByMembershipId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (familyId != null) 'family_id': familyId,
      if (title != null) 'title': title,
      if (emoji != null) 'emoji': emoji,
      if (photoPath != null) 'photo_path': photoPath,
      if (kind != null) 'kind': kind,
      if (createdByMembershipId != null)
        'created_by_membership_id': createdByMembershipId,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatsCompanion copyWith({
    Value<String>? id,
    Value<String>? familyId,
    Value<String>? title,
    Value<String>? emoji,
    Value<String?>? photoPath,
    Value<String>? kind,
    Value<String>? createdByMembershipId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ChatsCompanion(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      photoPath: photoPath ?? this.photoPath,
      kind: kind ?? this.kind,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (familyId.present) {
      map['family_id'] = Variable<String>(familyId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdByMembershipId.present) {
      map['created_by_membership_id'] = Variable<String>(
        createdByMembershipId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatsCompanion(')
          ..write('id: $id, ')
          ..write('familyId: $familyId, ')
          ..write('title: $title, ')
          ..write('emoji: $emoji, ')
          ..write('photoPath: $photoPath, ')
          ..write('kind: $kind, ')
          ..write('createdByMembershipId: $createdByMembershipId, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMembersTable extends ChatMembers
    with TableInfo<$ChatMembersTable, ChatMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftAtMeta = const VerificationMeta('leftAt');
  @override
  late final GeneratedColumn<DateTime> leftAt = GeneratedColumn<DateTime>(
    'left_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [chatId, personId, joinedAt, leftAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('left_at')) {
      context.handle(
        _leftAtMeta,
        leftAt.isAcceptableOrUnknown(data['left_at']!, _leftAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chatId, personId};
  @override
  ChatMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMember(
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_at'],
      )!,
      leftAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}left_at'],
      ),
    );
  }

  @override
  $ChatMembersTable createAlias(String alias) {
    return $ChatMembersTable(attachedDatabase, alias);
  }
}

class ChatMember extends DataClass implements Insertable<ChatMember> {
  final String chatId;
  final String personId;
  final DateTime joinedAt;
  final DateTime? leftAt;
  const ChatMember({
    required this.chatId,
    required this.personId,
    required this.joinedAt,
    this.leftAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chat_id'] = Variable<String>(chatId);
    map['person_id'] = Variable<String>(personId);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    if (!nullToAbsent || leftAt != null) {
      map['left_at'] = Variable<DateTime>(leftAt);
    }
    return map;
  }

  ChatMembersCompanion toCompanion(bool nullToAbsent) {
    return ChatMembersCompanion(
      chatId: Value(chatId),
      personId: Value(personId),
      joinedAt: Value(joinedAt),
      leftAt: leftAt == null && nullToAbsent
          ? const Value.absent()
          : Value(leftAt),
    );
  }

  factory ChatMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMember(
      chatId: serializer.fromJson<String>(json['chatId']),
      personId: serializer.fromJson<String>(json['personId']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      leftAt: serializer.fromJson<DateTime?>(json['leftAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chatId': serializer.toJson<String>(chatId),
      'personId': serializer.toJson<String>(personId),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'leftAt': serializer.toJson<DateTime?>(leftAt),
    };
  }

  ChatMember copyWith({
    String? chatId,
    String? personId,
    DateTime? joinedAt,
    Value<DateTime?> leftAt = const Value.absent(),
  }) => ChatMember(
    chatId: chatId ?? this.chatId,
    personId: personId ?? this.personId,
    joinedAt: joinedAt ?? this.joinedAt,
    leftAt: leftAt.present ? leftAt.value : this.leftAt,
  );
  ChatMember copyWithCompanion(ChatMembersCompanion data) {
    return ChatMember(
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      personId: data.personId.present ? data.personId.value : this.personId,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      leftAt: data.leftAt.present ? data.leftAt.value : this.leftAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMember(')
          ..write('chatId: $chatId, ')
          ..write('personId: $personId, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('leftAt: $leftAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chatId, personId, joinedAt, leftAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMember &&
          other.chatId == this.chatId &&
          other.personId == this.personId &&
          other.joinedAt == this.joinedAt &&
          other.leftAt == this.leftAt);
}

class ChatMembersCompanion extends UpdateCompanion<ChatMember> {
  final Value<String> chatId;
  final Value<String> personId;
  final Value<DateTime> joinedAt;
  final Value<DateTime?> leftAt;
  final Value<int> rowid;
  const ChatMembersCompanion({
    this.chatId = const Value.absent(),
    this.personId = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.leftAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatMembersCompanion.insert({
    required String chatId,
    required String personId,
    required DateTime joinedAt,
    this.leftAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : chatId = Value(chatId),
       personId = Value(personId),
       joinedAt = Value(joinedAt);
  static Insertable<ChatMember> custom({
    Expression<String>? chatId,
    Expression<String>? personId,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? leftAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chatId != null) 'chat_id': chatId,
      if (personId != null) 'person_id': personId,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (leftAt != null) 'left_at': leftAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatMembersCompanion copyWith({
    Value<String>? chatId,
    Value<String>? personId,
    Value<DateTime>? joinedAt,
    Value<DateTime?>? leftAt,
    Value<int>? rowid,
  }) {
    return ChatMembersCompanion(
      chatId: chatId ?? this.chatId,
      personId: personId ?? this.personId,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (leftAt.present) {
      map['left_at'] = Variable<DateTime>(leftAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMembersCompanion(')
          ..write('chatId: $chatId, ')
          ..write('personId: $personId, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('leftAt: $leftAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMembershipIdMeta =
      const VerificationMeta('authorMembershipId');
  @override
  late final GeneratedColumn<String> authorMembershipId =
      GeneratedColumn<String>(
        'author_membership_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replyToIdMeta = const VerificationMeta(
    'replyToId',
  );
  @override
  late final GeneratedColumn<String> replyToId = GeneratedColumn<String>(
    'reply_to_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioSecondsMeta = const VerificationMeta(
    'audioSeconds',
  );
  @override
  late final GeneratedColumn<int> audioSeconds = GeneratedColumn<int>(
    'audio_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    authorMembershipId,
    body,
    mediaId,
    replyToId,
    audioPath,
    audioSeconds,
    filePath,
    fileName,
    createdAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('author_membership_id')) {
      context.handle(
        _authorMembershipIdMeta,
        authorMembershipId.isAcceptableOrUnknown(
          data['author_membership_id']!,
          _authorMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorMembershipIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('reply_to_id')) {
      context.handle(
        _replyToIdMeta,
        replyToId.isAcceptableOrUnknown(data['reply_to_id']!, _replyToIdMeta),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('audio_seconds')) {
      context.handle(
        _audioSecondsMeta,
        audioSeconds.isAcceptableOrUnknown(
          data['audio_seconds']!,
          _audioSecondsMeta,
        ),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      authorMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_membership_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      ),
      replyToId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_to_id'],
      ),
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      audioSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_seconds'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final String id;
  final String chatId;
  final String authorMembershipId;
  final String body;
  final String? mediaId;
  final String? replyToId;
  final String? audioPath;
  final int? audioSeconds;
  final String? filePath;
  final String? fileName;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.authorMembershipId,
    required this.body,
    this.mediaId,
    this.replyToId,
    this.audioPath,
    this.audioSeconds,
    this.filePath,
    this.fileName,
    required this.createdAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['author_membership_id'] = Variable<String>(authorMembershipId);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<String>(mediaId);
    }
    if (!nullToAbsent || replyToId != null) {
      map['reply_to_id'] = Variable<String>(replyToId);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || audioSeconds != null) {
      map['audio_seconds'] = Variable<int>(audioSeconds);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || fileName != null) {
      map['file_name'] = Variable<String>(fileName);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      chatId: Value(chatId),
      authorMembershipId: Value(authorMembershipId),
      body: Value(body),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      replyToId: replyToId == null && nullToAbsent
          ? const Value.absent()
          : Value(replyToId),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      audioSeconds: audioSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(audioSeconds),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      fileName: fileName == null && nullToAbsent
          ? const Value.absent()
          : Value(fileName),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      authorMembershipId: serializer.fromJson<String>(
        json['authorMembershipId'],
      ),
      body: serializer.fromJson<String>(json['body']),
      mediaId: serializer.fromJson<String?>(json['mediaId']),
      replyToId: serializer.fromJson<String?>(json['replyToId']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      audioSeconds: serializer.fromJson<int?>(json['audioSeconds']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      fileName: serializer.fromJson<String?>(json['fileName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'authorMembershipId': serializer.toJson<String>(authorMembershipId),
      'body': serializer.toJson<String>(body),
      'mediaId': serializer.toJson<String?>(mediaId),
      'replyToId': serializer.toJson<String?>(replyToId),
      'audioPath': serializer.toJson<String?>(audioPath),
      'audioSeconds': serializer.toJson<int?>(audioSeconds),
      'filePath': serializer.toJson<String?>(filePath),
      'fileName': serializer.toJson<String?>(fileName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? chatId,
    String? authorMembershipId,
    String? body,
    Value<String?> mediaId = const Value.absent(),
    Value<String?> replyToId = const Value.absent(),
    Value<String?> audioPath = const Value.absent(),
    Value<int?> audioSeconds = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
    Value<String?> fileName = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ChatMessage(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    authorMembershipId: authorMembershipId ?? this.authorMembershipId,
    body: body ?? this.body,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    replyToId: replyToId.present ? replyToId.value : this.replyToId,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    audioSeconds: audioSeconds.present ? audioSeconds.value : this.audioSeconds,
    filePath: filePath.present ? filePath.value : this.filePath,
    fileName: fileName.present ? fileName.value : this.fileName,
    createdAt: createdAt ?? this.createdAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      authorMembershipId: data.authorMembershipId.present
          ? data.authorMembershipId.value
          : this.authorMembershipId,
      body: data.body.present ? data.body.value : this.body,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      replyToId: data.replyToId.present ? data.replyToId.value : this.replyToId,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      audioSeconds: data.audioSeconds.present
          ? data.audioSeconds.value
          : this.audioSeconds,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('mediaId: $mediaId, ')
          ..write('replyToId: $replyToId, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioSeconds: $audioSeconds, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chatId,
    authorMembershipId,
    body,
    mediaId,
    replyToId,
    audioPath,
    audioSeconds,
    filePath,
    fileName,
    createdAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.authorMembershipId == this.authorMembershipId &&
          other.body == this.body &&
          other.mediaId == this.mediaId &&
          other.replyToId == this.replyToId &&
          other.audioPath == this.audioPath &&
          other.audioSeconds == this.audioSeconds &&
          other.filePath == this.filePath &&
          other.fileName == this.fileName &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> authorMembershipId;
  final Value<String> body;
  final Value<String?> mediaId;
  final Value<String?> replyToId;
  final Value<String?> audioPath;
  final Value<int?> audioSeconds;
  final Value<String?> filePath;
  final Value<String?> fileName;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.authorMembershipId = const Value.absent(),
    this.body = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.replyToId = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioSeconds = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    required String id,
    required String chatId,
    required String authorMembershipId,
    required String body,
    this.mediaId = const Value.absent(),
    this.replyToId = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioSeconds = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileName = const Value.absent(),
    required DateTime createdAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       authorMembershipId = Value(authorMembershipId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<ChatMessage> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? authorMembershipId,
    Expression<String>? body,
    Expression<String>? mediaId,
    Expression<String>? replyToId,
    Expression<String>? audioPath,
    Expression<int>? audioSeconds,
    Expression<String>? filePath,
    Expression<String>? fileName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (authorMembershipId != null)
        'author_membership_id': authorMembershipId,
      if (body != null) 'body': body,
      if (mediaId != null) 'media_id': mediaId,
      if (replyToId != null) 'reply_to_id': replyToId,
      if (audioPath != null) 'audio_path': audioPath,
      if (audioSeconds != null) 'audio_seconds': audioSeconds,
      if (filePath != null) 'file_path': filePath,
      if (fileName != null) 'file_name': fileName,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? authorMembershipId,
    Value<String>? body,
    Value<String?>? mediaId,
    Value<String?>? replyToId,
    Value<String?>? audioPath,
    Value<int?>? audioSeconds,
    Value<String?>? filePath,
    Value<String?>? fileName,
    Value<DateTime>? createdAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      authorMembershipId: authorMembershipId ?? this.authorMembershipId,
      body: body ?? this.body,
      mediaId: mediaId ?? this.mediaId,
      replyToId: replyToId ?? this.replyToId,
      audioPath: audioPath ?? this.audioPath,
      audioSeconds: audioSeconds ?? this.audioSeconds,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (authorMembershipId.present) {
      map['author_membership_id'] = Variable<String>(authorMembershipId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (replyToId.present) {
      map['reply_to_id'] = Variable<String>(replyToId.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (audioSeconds.present) {
      map['audio_seconds'] = Variable<int>(audioSeconds.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('authorMembershipId: $authorMembershipId, ')
          ..write('body: $body, ')
          ..write('mediaId: $mediaId, ')
          ..write('replyToId: $replyToId, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioSeconds: $audioSeconds, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatReactionsTable extends ChatReactions
    with TableInfo<$ChatReactionsTable, ChatReaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    messageId,
    membershipId,
    kind,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatReaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, membershipId};
  @override
  ChatReaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatReaction(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChatReactionsTable createAlias(String alias) {
    return $ChatReactionsTable(attachedDatabase, alias);
  }
}

class ChatReaction extends DataClass implements Insertable<ChatReaction> {
  final String messageId;
  final String membershipId;
  final String kind;
  final DateTime createdAt;
  const ChatReaction({
    required this.messageId,
    required this.membershipId,
    required this.kind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['membership_id'] = Variable<String>(membershipId);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatReactionsCompanion toCompanion(bool nullToAbsent) {
    return ChatReactionsCompanion(
      messageId: Value(messageId),
      membershipId: Value(membershipId),
      kind: Value(kind),
      createdAt: Value(createdAt),
    );
  }

  factory ChatReaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatReaction(
      messageId: serializer.fromJson<String>(json['messageId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'membershipId': serializer.toJson<String>(membershipId),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatReaction copyWith({
    String? messageId,
    String? membershipId,
    String? kind,
    DateTime? createdAt,
  }) => ChatReaction(
    messageId: messageId ?? this.messageId,
    membershipId: membershipId ?? this.membershipId,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
  );
  ChatReaction copyWithCompanion(ChatReactionsCompanion data) {
    return ChatReaction(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatReaction(')
          ..write('messageId: $messageId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, membershipId, kind, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatReaction &&
          other.messageId == this.messageId &&
          other.membershipId == this.membershipId &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt);
}

class ChatReactionsCompanion extends UpdateCompanion<ChatReaction> {
  final Value<String> messageId;
  final Value<String> membershipId;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ChatReactionsCompanion({
    this.messageId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatReactionsCompanion.insert({
    required String messageId,
    required String membershipId,
    required String kind,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       membershipId = Value(membershipId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<ChatReaction> custom({
    Expression<String>? messageId,
    Expression<String>? membershipId,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (membershipId != null) 'membership_id': membershipId,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatReactionsCompanion copyWith({
    Value<String>? messageId,
    Value<String>? membershipId,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ChatReactionsCompanion(
      messageId: messageId ?? this.messageId,
      membershipId: membershipId ?? this.membershipId,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatReactionsCompanion(')
          ..write('messageId: $messageId, ')
          ..write('membershipId: $membershipId, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonSettingsTable extends PersonSettings
    with TableInfo<$PersonSettingsTable, PersonSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [personId, name, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId, name};
  @override
  PersonSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonSetting(
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $PersonSettingsTable createAlias(String alias) {
    return $PersonSettingsTable(attachedDatabase, alias);
  }
}

class PersonSetting extends DataClass implements Insertable<PersonSetting> {
  final String personId;
  final String name;
  final String content;
  const PersonSetting({
    required this.personId,
    required this.name,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_id'] = Variable<String>(personId);
    map['name'] = Variable<String>(name);
    map['content'] = Variable<String>(content);
    return map;
  }

  PersonSettingsCompanion toCompanion(bool nullToAbsent) {
    return PersonSettingsCompanion(
      personId: Value(personId),
      name: Value(name),
      content: Value(content),
    );
  }

  factory PersonSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonSetting(
      personId: serializer.fromJson<String>(json['personId']),
      name: serializer.fromJson<String>(json['name']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personId': serializer.toJson<String>(personId),
      'name': serializer.toJson<String>(name),
      'content': serializer.toJson<String>(content),
    };
  }

  PersonSetting copyWith({String? personId, String? name, String? content}) =>
      PersonSetting(
        personId: personId ?? this.personId,
        name: name ?? this.name,
        content: content ?? this.content,
      );
  PersonSetting copyWithCompanion(PersonSettingsCompanion data) {
    return PersonSetting(
      personId: data.personId.present ? data.personId.value : this.personId,
      name: data.name.present ? data.name.value : this.name,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonSetting(')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(personId, name, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonSetting &&
          other.personId == this.personId &&
          other.name == this.name &&
          other.content == this.content);
}

class PersonSettingsCompanion extends UpdateCompanion<PersonSetting> {
  final Value<String> personId;
  final Value<String> name;
  final Value<String> content;
  final Value<int> rowid;
  const PersonSettingsCompanion({
    this.personId = const Value.absent(),
    this.name = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonSettingsCompanion.insert({
    required String personId,
    required String name,
    required String content,
    this.rowid = const Value.absent(),
  }) : personId = Value(personId),
       name = Value(name),
       content = Value(content);
  static Insertable<PersonSetting> custom({
    Expression<String>? personId,
    Expression<String>? name,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personId != null) 'person_id': personId,
      if (name != null) 'name': name,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonSettingsCompanion copyWith({
    Value<String>? personId,
    Value<String>? name,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return PersonSettingsCompanion(
      personId: personId ?? this.personId,
      name: name ?? this.name,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonSettingsCompanion(')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String content;
  const Setting({required this.name, required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['content'] = Variable<String>(content);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), content: Value(content));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      name: serializer.fromJson<String>(json['name']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'content': serializer.toJson<String>(content),
    };
  }

  Setting copyWith({String? name, String? content}) =>
      Setting(name: name ?? this.name, content: content ?? this.content);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.name == this.name &&
          other.content == this.content);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> content;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String content,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       content = Value(content);
  static Insertable<Setting> custom({
    Expression<String>? name,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PersonFactsTable personFacts = $PersonFactsTable(this);
  late final $PersonLocationsTable personLocations = $PersonLocationsTable(
    this,
  );
  late final $CommentReactionsTable commentReactions = $CommentReactionsTable(
    this,
  );
  late final $StickersTable stickers = $StickersTable(this);
  late final $WallSharesTable wallShares = $WallSharesTable(this);
  late final $EventDateOptionsTable eventDateOptions = $EventDateOptionsTable(
    this,
  );
  late final $EventDateVotesTable eventDateVotes = $EventDateVotesTable(this);
  late final $FamiliesTable families = $FamiliesTable(this);
  late final $PersonsTable persons = $PersonsTable(this);
  late final $PrivateDetailsTable privateDetails = $PrivateDetailsTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $MembershipsTable memberships = $MembershipsTable(this);
  late final $GuardianshipsTable guardianships = $GuardianshipsTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $PostsTable posts = $PostsTable(this);
  late final $MediaFilesTable mediaFiles = $MediaFilesTable(this);
  late final $PostMediaTable postMedia = $PostMediaTable(this);
  late final $FileLocationsTable fileLocations = $FileLocationsTable(this);
  late final $AlbumsTable albums = $AlbumsTable(this);
  late final $AlbumMediaTable albumMedia = $AlbumMediaTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $CommentsTable comments = $CommentsTable(this);
  late final $ReactionsTable reactions = $ReactionsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $AttendancesTable attendances = $AttendancesTable(this);
  late final $AuditEntriesTable auditEntries = $AuditEntriesTable(this);
  late final $NodesTable nodes = $NodesTable(this);
  late final $FamilyListsTable familyLists = $FamilyListsTable(this);
  late final $ListItemsTable listItems = $ListItemsTable(this);
  late final $CapsulesTable capsules = $CapsulesTable(this);
  late final $CapsuleRecipientsTable capsuleRecipients =
      $CapsuleRecipientsTable(this);
  late final $CapsuleMediaTable capsuleMedia = $CapsuleMediaTable(this);
  late final $ReactionKindsTable reactionKinds = $ReactionKindsTable(this);
  late final $WeeklyQuestionsTable weeklyQuestions = $WeeklyQuestionsTable(
    this,
  );
  late final $QuestionAnswersTable questionAnswers = $QuestionAnswersTable(
    this,
  );
  late final $SecretSantasTable secretSantas = $SecretSantasTable(this);
  late final $SantaParticipantsTable santaParticipants =
      $SantaParticipantsTable(this);
  late final $SantaExclusionsTable santaExclusions = $SantaExclusionsTable(
    this,
  );
  late final $SantaAssignmentsTable santaAssignments = $SantaAssignmentsTable(
    this,
  );
  late final $VoiceStoriesTable voiceStories = $VoiceStoriesTable(this);
  late final $RelationshipsTable relationships = $RelationshipsTable(this);
  late final $ChatsTable chats = $ChatsTable(this);
  late final $ChatMembersTable chatMembers = $ChatMembersTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $ChatReactionsTable chatReactions = $ChatReactionsTable(this);
  late final $PersonSettingsTable personSettings = $PersonSettingsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    personFacts,
    personLocations,
    commentReactions,
    stickers,
    wallShares,
    eventDateOptions,
    eventDateVotes,
    families,
    persons,
    privateDetails,
    users,
    memberships,
    guardianships,
    devices,
    posts,
    mediaFiles,
    postMedia,
    fileLocations,
    albums,
    albumMedia,
    tags,
    comments,
    reactions,
    events,
    attendances,
    auditEntries,
    nodes,
    familyLists,
    listItems,
    capsules,
    capsuleRecipients,
    capsuleMedia,
    reactionKinds,
    weeklyQuestions,
    questionAnswers,
    secretSantas,
    santaParticipants,
    santaExclusions,
    santaAssignments,
    voiceStories,
    relationships,
    chats,
    chatMembers,
    chatMessages,
    chatReactions,
    personSettings,
    settings,
  ];
}

typedef $$PersonFactsTableCreateCompanionBuilder =
    PersonFactsCompanion Function({
      required String id,
      required String personId,
      required String kind,
      Value<String?> dateText,
      Value<String?> sortDate,
      Value<String?> place,
      Value<String?> description,
      Value<String?> withPersonId,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PersonFactsTableUpdateCompanionBuilder =
    PersonFactsCompanion Function({
      Value<String> id,
      Value<String> personId,
      Value<String> kind,
      Value<String?> dateText,
      Value<String?> sortDate,
      Value<String?> place,
      Value<String?> description,
      Value<String?> withPersonId,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PersonFactsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonFactsTable> {
  $$PersonFactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateText => $composableBuilder(
    column: $table.dateText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortDate => $composableBuilder(
    column: $table.sortDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get withPersonId => $composableBuilder(
    column: $table.withPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonFactsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonFactsTable> {
  $$PersonFactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateText => $composableBuilder(
    column: $table.dateText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortDate => $composableBuilder(
    column: $table.sortDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get withPersonId => $composableBuilder(
    column: $table.withPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonFactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonFactsTable> {
  $$PersonFactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get dateText =>
      $composableBuilder(column: $table.dateText, builder: (column) => column);

  GeneratedColumn<String> get sortDate =>
      $composableBuilder(column: $table.sortDate, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get withPersonId => $composableBuilder(
    column: $table.withPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PersonFactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonFactsTable,
          PersonFact,
          $$PersonFactsTableFilterComposer,
          $$PersonFactsTableOrderingComposer,
          $$PersonFactsTableAnnotationComposer,
          $$PersonFactsTableCreateCompanionBuilder,
          $$PersonFactsTableUpdateCompanionBuilder,
          (
            PersonFact,
            BaseReferences<_$AppDatabase, $PersonFactsTable, PersonFact>,
          ),
          PersonFact,
          PrefetchHooks Function()
        > {
  $$PersonFactsTableTableManager(_$AppDatabase db, $PersonFactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonFactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonFactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonFactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> dateText = const Value.absent(),
                Value<String?> sortDate = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> withPersonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonFactsCompanion(
                id: id,
                personId: personId,
                kind: kind,
                dateText: dateText,
                sortDate: sortDate,
                place: place,
                description: description,
                withPersonId: withPersonId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                required String kind,
                Value<String?> dateText = const Value.absent(),
                Value<String?> sortDate = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> withPersonId = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonFactsCompanion.insert(
                id: id,
                personId: personId,
                kind: kind,
                dateText: dateText,
                sortDate: sortDate,
                place: place,
                description: description,
                withPersonId: withPersonId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonFactsTable, PersonFact>(table),
                  BaseReferences<_$AppDatabase, $PersonFactsTable, PersonFact>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonFactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonFactsTable,
      PersonFact,
      $$PersonFactsTableFilterComposer,
      $$PersonFactsTableOrderingComposer,
      $$PersonFactsTableAnnotationComposer,
      $$PersonFactsTableCreateCompanionBuilder,
      $$PersonFactsTableUpdateCompanionBuilder,
      (
        PersonFact,
        BaseReferences<_$AppDatabase, $PersonFactsTable, PersonFact>,
      ),
      PersonFact,
      PrefetchHooks Function()
    >;
typedef $$PersonLocationsTableCreateCompanionBuilder =
    PersonLocationsCompanion Function({
      required String personId,
      required double latitude,
      required double longitude,
      Value<double?> accuracy,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PersonLocationsTableUpdateCompanionBuilder =
    PersonLocationsCompanion Function({
      Value<String> personId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double?> accuracy,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PersonLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonLocationsTable> {
  $$PersonLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonLocationsTable> {
  $$PersonLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonLocationsTable> {
  $$PersonLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonLocationsTable,
          PersonLocation,
          $$PersonLocationsTableFilterComposer,
          $$PersonLocationsTableOrderingComposer,
          $$PersonLocationsTableAnnotationComposer,
          $$PersonLocationsTableCreateCompanionBuilder,
          $$PersonLocationsTableUpdateCompanionBuilder,
          (
            PersonLocation,
            BaseReferences<
              _$AppDatabase,
              $PersonLocationsTable,
              PersonLocation
            >,
          ),
          PersonLocation,
          PrefetchHooks Function()
        > {
  $$PersonLocationsTableTableManager(
    _$AppDatabase db,
    $PersonLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> personId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double?> accuracy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonLocationsCompanion(
                personId: personId,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personId,
                required double latitude,
                required double longitude,
                Value<double?> accuracy = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PersonLocationsCompanion.insert(
                personId: personId,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonLocationsTable, PersonLocation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonLocationsTable,
                    PersonLocation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonLocationsTable,
      PersonLocation,
      $$PersonLocationsTableFilterComposer,
      $$PersonLocationsTableOrderingComposer,
      $$PersonLocationsTableAnnotationComposer,
      $$PersonLocationsTableCreateCompanionBuilder,
      $$PersonLocationsTableUpdateCompanionBuilder,
      (
        PersonLocation,
        BaseReferences<_$AppDatabase, $PersonLocationsTable, PersonLocation>,
      ),
      PersonLocation,
      PrefetchHooks Function()
    >;
typedef $$CommentReactionsTableCreateCompanionBuilder =
    CommentReactionsCompanion Function({
      required String commentId,
      required String membershipId,
      required String kind,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CommentReactionsTableUpdateCompanionBuilder =
    CommentReactionsCompanion Function({
      Value<String> commentId,
      Value<String> membershipId,
      Value<String> kind,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CommentReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $CommentReactionsTable> {
  $$CommentReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get commentId => $composableBuilder(
    column: $table.commentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommentReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentReactionsTable> {
  $$CommentReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get commentId => $composableBuilder(
    column: $table.commentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommentReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentReactionsTable> {
  $$CommentReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get commentId =>
      $composableBuilder(column: $table.commentId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CommentReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommentReactionsTable,
          CommentReaction,
          $$CommentReactionsTableFilterComposer,
          $$CommentReactionsTableOrderingComposer,
          $$CommentReactionsTableAnnotationComposer,
          $$CommentReactionsTableCreateCompanionBuilder,
          $$CommentReactionsTableUpdateCompanionBuilder,
          (
            CommentReaction,
            BaseReferences<
              _$AppDatabase,
              $CommentReactionsTable,
              CommentReaction
            >,
          ),
          CommentReaction,
          PrefetchHooks Function()
        > {
  $$CommentReactionsTableTableManager(
    _$AppDatabase db,
    $CommentReactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> commentId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommentReactionsCompanion(
                commentId: commentId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String commentId,
                required String membershipId,
                required String kind,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CommentReactionsCompanion.insert(
                commentId: commentId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommentReactionsTable, CommentReaction>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CommentReactionsTable,
                    CommentReaction
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommentReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommentReactionsTable,
      CommentReaction,
      $$CommentReactionsTableFilterComposer,
      $$CommentReactionsTableOrderingComposer,
      $$CommentReactionsTableAnnotationComposer,
      $$CommentReactionsTableCreateCompanionBuilder,
      $$CommentReactionsTableUpdateCompanionBuilder,
      (
        CommentReaction,
        BaseReferences<_$AppDatabase, $CommentReactionsTable, CommentReaction>,
      ),
      CommentReaction,
      PrefetchHooks Function()
    >;
typedef $$StickersTableCreateCompanionBuilder = StickersCompanion Function({
  required String id,
  required String familyId,
  required String name,
  required String photoPath,
  required String createdByMembershipId,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$StickersTableUpdateCompanionBuilder = StickersCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> name,
  Value<String> photoPath,
  Value<String> createdByMembershipId,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$StickersTableFilterComposer
    extends Composer<_$AppDatabase, $StickersTable> {
  $$StickersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StickersTableOrderingComposer
    extends Composer<_$AppDatabase, $StickersTable> {
  $$StickersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StickersTableAnnotationComposer
    extends Composer<_$AppDatabase, $StickersTable> {
  $$StickersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$StickersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StickersTable,
          Sticker,
          $$StickersTableFilterComposer,
          $$StickersTableOrderingComposer,
          $$StickersTableAnnotationComposer,
          $$StickersTableCreateCompanionBuilder,
          $$StickersTableUpdateCompanionBuilder,
          (Sticker, BaseReferences<_$AppDatabase, $StickersTable, Sticker>),
          Sticker,
          PrefetchHooks Function()
        > {
  $$StickersTableTableManager(_$AppDatabase db, $StickersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StickersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StickersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StickersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<String> createdByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StickersCompanion(
                id: id,
                familyId: familyId,
                name: name,
                photoPath: photoPath,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String name,
                required String photoPath,
                required String createdByMembershipId,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StickersCompanion.insert(
                id: id,
                familyId: familyId,
                name: name,
                photoPath: photoPath,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StickersTable, Sticker>(table),
                  BaseReferences<_$AppDatabase, $StickersTable, Sticker>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StickersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StickersTable,
      Sticker,
      $$StickersTableFilterComposer,
      $$StickersTableOrderingComposer,
      $$StickersTableAnnotationComposer,
      $$StickersTableCreateCompanionBuilder,
      $$StickersTableUpdateCompanionBuilder,
      (Sticker, BaseReferences<_$AppDatabase, $StickersTable, Sticker>),
      Sticker,
      PrefetchHooks Function()
    >;
typedef $$WallSharesTableCreateCompanionBuilder = WallSharesCompanion Function({
  required String postId,
  required String personId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$WallSharesTableUpdateCompanionBuilder = WallSharesCompanion Function({
  Value<String> postId,
  Value<String> personId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$WallSharesTableFilterComposer
    extends Composer<_$AppDatabase, $WallSharesTable> {
  $$WallSharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WallSharesTableOrderingComposer
    extends Composer<_$AppDatabase, $WallSharesTable> {
  $$WallSharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WallSharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WallSharesTable> {
  $$WallSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WallSharesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WallSharesTable,
          WallShare,
          $$WallSharesTableFilterComposer,
          $$WallSharesTableOrderingComposer,
          $$WallSharesTableAnnotationComposer,
          $$WallSharesTableCreateCompanionBuilder,
          $$WallSharesTableUpdateCompanionBuilder,
          (
            WallShare,
            BaseReferences<_$AppDatabase, $WallSharesTable, WallShare>,
          ),
          WallShare,
          PrefetchHooks Function()
        > {
  $$WallSharesTableTableManager(_$AppDatabase db, $WallSharesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WallSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WallSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WallSharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WallSharesCompanion(
                postId: postId,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required String personId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WallSharesCompanion.insert(
                postId: postId,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WallSharesTable, WallShare>(table),
                  BaseReferences<_$AppDatabase, $WallSharesTable, WallShare>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WallSharesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WallSharesTable,
      WallShare,
      $$WallSharesTableFilterComposer,
      $$WallSharesTableOrderingComposer,
      $$WallSharesTableAnnotationComposer,
      $$WallSharesTableCreateCompanionBuilder,
      $$WallSharesTableUpdateCompanionBuilder,
      (WallShare, BaseReferences<_$AppDatabase, $WallSharesTable, WallShare>),
      WallShare,
      PrefetchHooks Function()
    >;
typedef $$EventDateOptionsTableCreateCompanionBuilder =
    EventDateOptionsCompanion Function({
      required String id,
      required String eventId,
      required DateTime startsAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$EventDateOptionsTableUpdateCompanionBuilder =
    EventDateOptionsCompanion Function({
      Value<String> id,
      Value<String> eventId,
      Value<DateTime> startsAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$EventDateOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $EventDateOptionsTable> {
  $$EventDateOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventDateOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventDateOptionsTable> {
  $$EventDateOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventDateOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventDateOptionsTable> {
  $$EventDateOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EventDateOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventDateOptionsTable,
          EventDateOption,
          $$EventDateOptionsTableFilterComposer,
          $$EventDateOptionsTableOrderingComposer,
          $$EventDateOptionsTableAnnotationComposer,
          $$EventDateOptionsTableCreateCompanionBuilder,
          $$EventDateOptionsTableUpdateCompanionBuilder,
          (
            EventDateOption,
            BaseReferences<
              _$AppDatabase,
              $EventDateOptionsTable,
              EventDateOption
            >,
          ),
          EventDateOption,
          PrefetchHooks Function()
        > {
  $$EventDateOptionsTableTableManager(
    _$AppDatabase db,
    $EventDateOptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventDateOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventDateOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventDateOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventDateOptionsCompanion(
                id: id,
                eventId: eventId,
                startsAt: startsAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required DateTime startsAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => EventDateOptionsCompanion.insert(
                id: id,
                eventId: eventId,
                startsAt: startsAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventDateOptionsTable, EventDateOption>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EventDateOptionsTable,
                    EventDateOption
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventDateOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventDateOptionsTable,
      EventDateOption,
      $$EventDateOptionsTableFilterComposer,
      $$EventDateOptionsTableOrderingComposer,
      $$EventDateOptionsTableAnnotationComposer,
      $$EventDateOptionsTableCreateCompanionBuilder,
      $$EventDateOptionsTableUpdateCompanionBuilder,
      (
        EventDateOption,
        BaseReferences<_$AppDatabase, $EventDateOptionsTable, EventDateOption>,
      ),
      EventDateOption,
      PrefetchHooks Function()
    >;
typedef $$EventDateVotesTableCreateCompanionBuilder =
    EventDateVotesCompanion Function({
      required String optionId,
      required String personId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$EventDateVotesTableUpdateCompanionBuilder =
    EventDateVotesCompanion Function({
      Value<String> optionId,
      Value<String> personId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$EventDateVotesTableFilterComposer
    extends Composer<_$AppDatabase, $EventDateVotesTable> {
  $$EventDateVotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get optionId => $composableBuilder(
    column: $table.optionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventDateVotesTableOrderingComposer
    extends Composer<_$AppDatabase, $EventDateVotesTable> {
  $$EventDateVotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get optionId => $composableBuilder(
    column: $table.optionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventDateVotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventDateVotesTable> {
  $$EventDateVotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get optionId =>
      $composableBuilder(column: $table.optionId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EventDateVotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventDateVotesTable,
          EventDateVote,
          $$EventDateVotesTableFilterComposer,
          $$EventDateVotesTableOrderingComposer,
          $$EventDateVotesTableAnnotationComposer,
          $$EventDateVotesTableCreateCompanionBuilder,
          $$EventDateVotesTableUpdateCompanionBuilder,
          (
            EventDateVote,
            BaseReferences<_$AppDatabase, $EventDateVotesTable, EventDateVote>,
          ),
          EventDateVote,
          PrefetchHooks Function()
        > {
  $$EventDateVotesTableTableManager(
    _$AppDatabase db,
    $EventDateVotesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventDateVotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventDateVotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventDateVotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> optionId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventDateVotesCompanion(
                optionId: optionId,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String optionId,
                required String personId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => EventDateVotesCompanion.insert(
                optionId: optionId,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventDateVotesTable, EventDateVote>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EventDateVotesTable,
                    EventDateVote
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventDateVotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventDateVotesTable,
      EventDateVote,
      $$EventDateVotesTableFilterComposer,
      $$EventDateVotesTableOrderingComposer,
      $$EventDateVotesTableAnnotationComposer,
      $$EventDateVotesTableCreateCompanionBuilder,
      $$EventDateVotesTableUpdateCompanionBuilder,
      (
        EventDateVote,
        BaseReferences<_$AppDatabase, $EventDateVotesTable, EventDateVote>,
      ),
      EventDateVote,
      PrefetchHooks Function()
    >;
typedef $$FamiliesTableCreateCompanionBuilder = FamiliesCompanion Function({
  required String id,
  required String name,
  required DateTime createdAt,
  Value<int> questionsPerWeek,
  Value<int> rowid,
});
typedef $$FamiliesTableUpdateCompanionBuilder = FamiliesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<int> questionsPerWeek,
  Value<int> rowid,
});

class $$FamiliesTableFilterComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionsPerWeek => $composableBuilder(
    column: $table.questionsPerWeek,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamiliesTableOrderingComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionsPerWeek => $composableBuilder(
    column: $table.questionsPerWeek,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamiliesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamiliesTable> {
  $$FamiliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get questionsPerWeek => $composableBuilder(
    column: $table.questionsPerWeek,
    builder: (column) => column,
  );
}

class $$FamiliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamiliesTable,
          Family,
          $$FamiliesTableFilterComposer,
          $$FamiliesTableOrderingComposer,
          $$FamiliesTableAnnotationComposer,
          $$FamiliesTableCreateCompanionBuilder,
          $$FamiliesTableUpdateCompanionBuilder,
          (Family, BaseReferences<_$AppDatabase, $FamiliesTable, Family>),
          Family,
          PrefetchHooks Function()
        > {
  $$FamiliesTableTableManager(_$AppDatabase db, $FamiliesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamiliesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamiliesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamiliesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> questionsPerWeek = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                questionsPerWeek: questionsPerWeek,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                Value<int> questionsPerWeek = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                questionsPerWeek: questionsPerWeek,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamiliesTable, Family>(table),
                  BaseReferences<_$AppDatabase, $FamiliesTable, Family>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamiliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamiliesTable,
      Family,
      $$FamiliesTableFilterComposer,
      $$FamiliesTableOrderingComposer,
      $$FamiliesTableAnnotationComposer,
      $$FamiliesTableCreateCompanionBuilder,
      $$FamiliesTableUpdateCompanionBuilder,
      (Family, BaseReferences<_$AppDatabase, $FamiliesTable, Family>),
      Family,
      PrefetchHooks Function()
    >;
typedef $$PersonsTableCreateCompanionBuilder = PersonsCompanion Function({
  required String id,
  required String name,
  Value<String?> nickname,
  Value<DateTime?> birthDate,
  Value<bool> deceased,
  Value<String?> photoPath,
  Value<bool> treeOnly,
  required DateTime createdAt,
  Value<String?> gender,
  Value<String?> notes,
  Value<String?> grampsRef,
  Value<int> rowid,
});
typedef $$PersonsTableUpdateCompanionBuilder = PersonsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> nickname,
  Value<DateTime?> birthDate,
  Value<bool> deceased,
  Value<String?> photoPath,
  Value<bool> treeOnly,
  Value<DateTime> createdAt,
  Value<String?> gender,
  Value<String?> notes,
  Value<String?> grampsRef,
  Value<int> rowid,
});

class $$PersonsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deceased => $composableBuilder(
    column: $table.deceased,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get treeOnly => $composableBuilder(
    column: $table.treeOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grampsRef => $composableBuilder(
    column: $table.grampsRef,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deceased => $composableBuilder(
    column: $table.deceased,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get treeOnly => $composableBuilder(
    column: $table.treeOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grampsRef => $composableBuilder(
    column: $table.grampsRef,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<bool> get deceased =>
      $composableBuilder(column: $table.deceased, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<bool> get treeOnly =>
      $composableBuilder(column: $table.treeOnly, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get grampsRef =>
      $composableBuilder(column: $table.grampsRef, builder: (column) => column);
}

class $$PersonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonsTable,
          Person,
          $$PersonsTableFilterComposer,
          $$PersonsTableOrderingComposer,
          $$PersonsTableAnnotationComposer,
          $$PersonsTableCreateCompanionBuilder,
          $$PersonsTableUpdateCompanionBuilder,
          (Person, BaseReferences<_$AppDatabase, $PersonsTable, Person>),
          Person,
          PrefetchHooks Function()
        > {
  $$PersonsTableTableManager(_$AppDatabase db, $PersonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<DateTime?> birthDate = const Value.absent(),
                Value<bool> deceased = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<bool> treeOnly = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> grampsRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonsCompanion(
                id: id,
                name: name,
                nickname: nickname,
                birthDate: birthDate,
                deceased: deceased,
                photoPath: photoPath,
                treeOnly: treeOnly,
                createdAt: createdAt,
                gender: gender,
                notes: notes,
                grampsRef: grampsRef,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> nickname = const Value.absent(),
                Value<DateTime?> birthDate = const Value.absent(),
                Value<bool> deceased = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<bool> treeOnly = const Value.absent(),
                required DateTime createdAt,
                Value<String?> gender = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> grampsRef = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonsCompanion.insert(
                id: id,
                name: name,
                nickname: nickname,
                birthDate: birthDate,
                deceased: deceased,
                photoPath: photoPath,
                treeOnly: treeOnly,
                createdAt: createdAt,
                gender: gender,
                notes: notes,
                grampsRef: grampsRef,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonsTable, Person>(table),
                  BaseReferences<_$AppDatabase, $PersonsTable, Person>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonsTable,
      Person,
      $$PersonsTableFilterComposer,
      $$PersonsTableOrderingComposer,
      $$PersonsTableAnnotationComposer,
      $$PersonsTableCreateCompanionBuilder,
      $$PersonsTableUpdateCompanionBuilder,
      (Person, BaseReferences<_$AppDatabase, $PersonsTable, Person>),
      Person,
      PrefetchHooks Function()
    >;
typedef $$PrivateDetailsTableCreateCompanionBuilder =
    PrivateDetailsCompanion Function({
      required String personId,
      Value<String?> allergies,
      Value<String?> sizes,
      Value<String?> address,
      Value<String?> phone,
      Value<int> rowid,
    });
typedef $$PrivateDetailsTableUpdateCompanionBuilder =
    PrivateDetailsCompanion Function({
      Value<String> personId,
      Value<String?> allergies,
      Value<String?> sizes,
      Value<String?> address,
      Value<String?> phone,
      Value<int> rowid,
    });

class $$PrivateDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $PrivateDetailsTable> {
  $$PrivateDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sizes => $composableBuilder(
    column: $table.sizes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrivateDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrivateDetailsTable> {
  $$PrivateDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sizes => $composableBuilder(
    column: $table.sizes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrivateDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrivateDetailsTable> {
  $$PrivateDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get allergies =>
      $composableBuilder(column: $table.allergies, builder: (column) => column);

  GeneratedColumn<String> get sizes =>
      $composableBuilder(column: $table.sizes, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);
}

class $$PrivateDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrivateDetailsTable,
          PrivateDetail,
          $$PrivateDetailsTableFilterComposer,
          $$PrivateDetailsTableOrderingComposer,
          $$PrivateDetailsTableAnnotationComposer,
          $$PrivateDetailsTableCreateCompanionBuilder,
          $$PrivateDetailsTableUpdateCompanionBuilder,
          (
            PrivateDetail,
            BaseReferences<_$AppDatabase, $PrivateDetailsTable, PrivateDetail>,
          ),
          PrivateDetail,
          PrefetchHooks Function()
        > {
  $$PrivateDetailsTableTableManager(
    _$AppDatabase db,
    $PrivateDetailsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrivateDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrivateDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrivateDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> personId = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> sizes = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrivateDetailsCompanion(
                personId: personId,
                allergies: allergies,
                sizes: sizes,
                address: address,
                phone: phone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personId,
                Value<String?> allergies = const Value.absent(),
                Value<String?> sizes = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrivateDetailsCompanion.insert(
                personId: personId,
                allergies: allergies,
                sizes: sizes,
                address: address,
                phone: phone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrivateDetailsTable, PrivateDetail>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrivateDetailsTable,
                    PrivateDetail
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrivateDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrivateDetailsTable,
      PrivateDetail,
      $$PrivateDetailsTableFilterComposer,
      $$PrivateDetailsTableOrderingComposer,
      $$PrivateDetailsTableAnnotationComposer,
      $$PrivateDetailsTableCreateCompanionBuilder,
      $$PrivateDetailsTableUpdateCompanionBuilder,
      (
        PrivateDetail,
        BaseReferences<_$AppDatabase, $PrivateDetailsTable, PrivateDetail>,
      ),
      PrivateDetail,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String personId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> personId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          AppUser,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (AppUser, BaseReferences<_$AppDatabase, $UsersTable, AppUser>),
          AppUser,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                personId: personId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, AppUser>(table),
                  BaseReferences<_$AppDatabase, $UsersTable, AppUser>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      AppUser,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (AppUser, BaseReferences<_$AppDatabase, $UsersTable, AppUser>),
      AppUser,
      PrefetchHooks Function()
    >;
typedef $$MembershipsTableCreateCompanionBuilder =
    MembershipsCompanion Function({
      required String id,
      required String personId,
      required String familyId,
      required String role,
      required DateTime joinedAt,
      Value<DateTime?> leftAt,
      Value<int> rowid,
    });
typedef $$MembershipsTableUpdateCompanionBuilder =
    MembershipsCompanion Function({
      Value<String> id,
      Value<String> personId,
      Value<String> familyId,
      Value<String> role,
      Value<DateTime> joinedAt,
      Value<DateTime?> leftAt,
      Value<int> rowid,
    });

class $$MembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get leftAt =>
      $composableBuilder(column: $table.leftAt, builder: (column) => column);
}

class $$MembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembershipsTable,
          Membership,
          $$MembershipsTableFilterComposer,
          $$MembershipsTableOrderingComposer,
          $$MembershipsTableAnnotationComposer,
          $$MembershipsTableCreateCompanionBuilder,
          $$MembershipsTableUpdateCompanionBuilder,
          (
            Membership,
            BaseReferences<_$AppDatabase, $MembershipsTable, Membership>,
          ),
          Membership,
          PrefetchHooks Function()
        > {
  $$MembershipsTableTableManager(_$AppDatabase db, $MembershipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembershipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> joinedAt = const Value.absent(),
                Value<DateTime?> leftAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion(
                id: id,
                personId: personId,
                familyId: familyId,
                role: role,
                joinedAt: joinedAt,
                leftAt: leftAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                required String familyId,
                required String role,
                required DateTime joinedAt,
                Value<DateTime?> leftAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion.insert(
                id: id,
                personId: personId,
                familyId: familyId,
                role: role,
                joinedAt: joinedAt,
                leftAt: leftAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembershipsTable, Membership>(table),
                  BaseReferences<_$AppDatabase, $MembershipsTable, Membership>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembershipsTable,
      Membership,
      $$MembershipsTableFilterComposer,
      $$MembershipsTableOrderingComposer,
      $$MembershipsTableAnnotationComposer,
      $$MembershipsTableCreateCompanionBuilder,
      $$MembershipsTableUpdateCompanionBuilder,
      (
        Membership,
        BaseReferences<_$AppDatabase, $MembershipsTable, Membership>,
      ),
      Membership,
      PrefetchHooks Function()
    >;
typedef $$GuardianshipsTableCreateCompanionBuilder =
    GuardianshipsCompanion Function({
      required String guardianId,
      required String wardId,
      Value<int> rowid,
    });
typedef $$GuardianshipsTableUpdateCompanionBuilder =
    GuardianshipsCompanion Function({
      Value<String> guardianId,
      Value<String> wardId,
      Value<int> rowid,
    });

class $$GuardianshipsTableFilterComposer
    extends Composer<_$AppDatabase, $GuardianshipsTable> {
  $$GuardianshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get guardianId => $composableBuilder(
    column: $table.guardianId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wardId => $composableBuilder(
    column: $table.wardId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuardianshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $GuardianshipsTable> {
  $$GuardianshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get guardianId => $composableBuilder(
    column: $table.guardianId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wardId => $composableBuilder(
    column: $table.wardId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuardianshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuardianshipsTable> {
  $$GuardianshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get guardianId => $composableBuilder(
    column: $table.guardianId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wardId =>
      $composableBuilder(column: $table.wardId, builder: (column) => column);
}

class $$GuardianshipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuardianshipsTable,
          Guardianship,
          $$GuardianshipsTableFilterComposer,
          $$GuardianshipsTableOrderingComposer,
          $$GuardianshipsTableAnnotationComposer,
          $$GuardianshipsTableCreateCompanionBuilder,
          $$GuardianshipsTableUpdateCompanionBuilder,
          (
            Guardianship,
            BaseReferences<_$AppDatabase, $GuardianshipsTable, Guardianship>,
          ),
          Guardianship,
          PrefetchHooks Function()
        > {
  $$GuardianshipsTableTableManager(_$AppDatabase db, $GuardianshipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuardianshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuardianshipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuardianshipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> guardianId = const Value.absent(),
                Value<String> wardId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuardianshipsCompanion(
                guardianId: guardianId,
                wardId: wardId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String guardianId,
                required String wardId,
                Value<int> rowid = const Value.absent(),
              }) => GuardianshipsCompanion.insert(
                guardianId: guardianId,
                wardId: wardId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuardianshipsTable, Guardianship>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GuardianshipsTable,
                    Guardianship
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuardianshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuardianshipsTable,
      Guardianship,
      $$GuardianshipsTableFilterComposer,
      $$GuardianshipsTableOrderingComposer,
      $$GuardianshipsTableAnnotationComposer,
      $$GuardianshipsTableCreateCompanionBuilder,
      $$GuardianshipsTableUpdateCompanionBuilder,
      (
        Guardianship,
        BaseReferences<_$AppDatabase, $GuardianshipsTable, Guardianship>,
      ),
      Guardianship,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  required String id,
  required String name,
  Value<bool> isThisDevice,
  Value<DateTime?> lastSyncAt,
  Value<int> rowid,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<bool> isThisDevice,
  Value<DateTime?> lastSyncAt,
  Value<int> rowid,
});

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isThisDevice => $composableBuilder(
    column: $table.isThisDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isThisDevice => $composableBuilder(
    column: $table.isThisDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isThisDevice => $composableBuilder(
    column: $table.isThisDevice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, BaseReferences<_$AppDatabase, $DevicesTable, Device>),
          Device,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isThisDevice = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                name: name,
                isThisDevice: isThisDevice,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isThisDevice = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                name: name,
                isThisDevice: isThisDevice,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevicesTable, Device>(table),
                  BaseReferences<_$AppDatabase, $DevicesTable, Device>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, BaseReferences<_$AppDatabase, $DevicesTable, Device>),
      Device,
      PrefetchHooks Function()
    >;
typedef $$PostsTableCreateCompanionBuilder = PostsCompanion Function({
  required String id,
  required String familyId,
  required String authorMembershipId,
  Value<String> body,
  required DateTime memoryDate,
  required DateTime publishedAt,
  Value<DateTime?> editedAt,
  Value<DateTime?> deletedAt,
  Value<String?> datePrecision,
  Value<int> rowid,
});
typedef $$PostsTableUpdateCompanionBuilder = PostsCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> authorMembershipId,
  Value<String> body,
  Value<DateTime> memoryDate,
  Value<DateTime> publishedAt,
  Value<DateTime?> editedAt,
  Value<DateTime?> deletedAt,
  Value<String?> datePrecision,
  Value<int> rowid,
});

class $$PostsTableFilterComposer extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PostsTableOrderingComposer
    extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostsTable> {
  $$PostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => column,
  );
}

class $$PostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PostsTable,
          Post,
          $$PostsTableFilterComposer,
          $$PostsTableOrderingComposer,
          $$PostsTableAnnotationComposer,
          $$PostsTableCreateCompanionBuilder,
          $$PostsTableUpdateCompanionBuilder,
          (Post, BaseReferences<_$AppDatabase, $PostsTable, Post>),
          Post,
          PrefetchHooks Function()
        > {
  $$PostsTableTableManager(_$AppDatabase db, $PostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> memoryDate = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<DateTime?> editedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostsCompanion(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                body: body,
                memoryDate: memoryDate,
                publishedAt: publishedAt,
                editedAt: editedAt,
                deletedAt: deletedAt,
                datePrecision: datePrecision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String authorMembershipId,
                Value<String> body = const Value.absent(),
                required DateTime memoryDate,
                required DateTime publishedAt,
                Value<DateTime?> editedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostsCompanion.insert(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                body: body,
                memoryDate: memoryDate,
                publishedAt: publishedAt,
                editedAt: editedAt,
                deletedAt: deletedAt,
                datePrecision: datePrecision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PostsTable, Post>(table),
                  BaseReferences<_$AppDatabase, $PostsTable, Post>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PostsTable,
      Post,
      $$PostsTableFilterComposer,
      $$PostsTableOrderingComposer,
      $$PostsTableAnnotationComposer,
      $$PostsTableCreateCompanionBuilder,
      $$PostsTableUpdateCompanionBuilder,
      (Post, BaseReferences<_$AppDatabase, $PostsTable, Post>),
      Post,
      PrefetchHooks Function()
    >;
typedef $$MediaFilesTableCreateCompanionBuilder = MediaFilesCompanion Function({
  required String id,
  required String familyId,
  required String authorMembershipId,
  required String sha256,
  required String mimeType,
  required int sizeBytes,
  Value<DateTime?> capturedAt,
  required DateTime memoryDate,
  required DateTime createdAt,
  required String originalPath,
  required String thumbPath,
  Value<DateTime?> deletedAt,
  Value<String?> datePrecision,
  Value<int> rowid,
});
typedef $$MediaFilesTableUpdateCompanionBuilder = MediaFilesCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> authorMembershipId,
  Value<String> sha256,
  Value<String> mimeType,
  Value<int> sizeBytes,
  Value<DateTime?> capturedAt,
  Value<DateTime> memoryDate,
  Value<DateTime> createdAt,
  Value<String> originalPath,
  Value<String> thumbPath,
  Value<DateTime?> deletedAt,
  Value<String?> datePrecision,
  Value<int> rowid,
});

class $$MediaFilesTableFilterComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediaFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get memoryDate => $composableBuilder(
    column: $table.memoryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get originalPath => $composableBuilder(
    column: $table.originalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => column,
  );
}

class $$MediaFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaFilesTable,
          MediaFile,
          $$MediaFilesTableFilterComposer,
          $$MediaFilesTableOrderingComposer,
          $$MediaFilesTableAnnotationComposer,
          $$MediaFilesTableCreateCompanionBuilder,
          $$MediaFilesTableUpdateCompanionBuilder,
          (
            MediaFile,
            BaseReferences<_$AppDatabase, $MediaFilesTable, MediaFile>,
          ),
          MediaFile,
          PrefetchHooks Function()
        > {
  $$MediaFilesTableTableManager(_$AppDatabase db, $MediaFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime?> capturedAt = const Value.absent(),
                Value<DateTime> memoryDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> originalPath = const Value.absent(),
                Value<String> thumbPath = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaFilesCompanion(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                sha256: sha256,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                capturedAt: capturedAt,
                memoryDate: memoryDate,
                createdAt: createdAt,
                originalPath: originalPath,
                thumbPath: thumbPath,
                deletedAt: deletedAt,
                datePrecision: datePrecision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String authorMembershipId,
                required String sha256,
                required String mimeType,
                required int sizeBytes,
                Value<DateTime?> capturedAt = const Value.absent(),
                required DateTime memoryDate,
                required DateTime createdAt,
                required String originalPath,
                required String thumbPath,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> datePrecision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaFilesCompanion.insert(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                sha256: sha256,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                capturedAt: capturedAt,
                memoryDate: memoryDate,
                createdAt: createdAt,
                originalPath: originalPath,
                thumbPath: thumbPath,
                deletedAt: deletedAt,
                datePrecision: datePrecision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaFilesTable, MediaFile>(table),
                  BaseReferences<_$AppDatabase, $MediaFilesTable, MediaFile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediaFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaFilesTable,
      MediaFile,
      $$MediaFilesTableFilterComposer,
      $$MediaFilesTableOrderingComposer,
      $$MediaFilesTableAnnotationComposer,
      $$MediaFilesTableCreateCompanionBuilder,
      $$MediaFilesTableUpdateCompanionBuilder,
      (MediaFile, BaseReferences<_$AppDatabase, $MediaFilesTable, MediaFile>),
      MediaFile,
      PrefetchHooks Function()
    >;
typedef $$PostMediaTableCreateCompanionBuilder = PostMediaCompanion Function({
  required String postId,
  required String mediaId,
  required int position,
  Value<int> rowid,
});
typedef $$PostMediaTableUpdateCompanionBuilder = PostMediaCompanion Function({
  Value<String> postId,
  Value<String> mediaId,
  Value<int> position,
  Value<int> rowid,
});

class $$PostMediaTableFilterComposer
    extends Composer<_$AppDatabase, $PostMediaTable> {
  $$PostMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PostMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $PostMediaTable> {
  $$PostMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PostMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostMediaTable> {
  $$PostMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$PostMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PostMediaTable,
          PostMediaLink,
          $$PostMediaTableFilterComposer,
          $$PostMediaTableOrderingComposer,
          $$PostMediaTableAnnotationComposer,
          $$PostMediaTableCreateCompanionBuilder,
          $$PostMediaTableUpdateCompanionBuilder,
          (
            PostMediaLink,
            BaseReferences<_$AppDatabase, $PostMediaTable, PostMediaLink>,
          ),
          PostMediaLink,
          PrefetchHooks Function()
        > {
  $$PostMediaTableTableManager(_$AppDatabase db, $PostMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostMediaCompanion(
                postId: postId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required String mediaId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => PostMediaCompanion.insert(
                postId: postId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PostMediaTable, PostMediaLink>(table),
                  BaseReferences<_$AppDatabase, $PostMediaTable, PostMediaLink>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PostMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PostMediaTable,
      PostMediaLink,
      $$PostMediaTableFilterComposer,
      $$PostMediaTableOrderingComposer,
      $$PostMediaTableAnnotationComposer,
      $$PostMediaTableCreateCompanionBuilder,
      $$PostMediaTableUpdateCompanionBuilder,
      (
        PostMediaLink,
        BaseReferences<_$AppDatabase, $PostMediaTable, PostMediaLink>,
      ),
      PostMediaLink,
      PrefetchHooks Function()
    >;
typedef $$FileLocationsTableCreateCompanionBuilder =
    FileLocationsCompanion Function({
      required String mediaId,
      required String deviceId,
      required DateTime verifiedAt,
      Value<int> rowid,
    });
typedef $$FileLocationsTableUpdateCompanionBuilder =
    FileLocationsCompanion Function({
      Value<String> mediaId,
      Value<String> deviceId,
      Value<DateTime> verifiedAt,
      Value<int> rowid,
    });

class $$FileLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $FileLocationsTable> {
  $$FileLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FileLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $FileLocationsTable> {
  $$FileLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FileLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileLocationsTable> {
  $$FileLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );
}

class $$FileLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileLocationsTable,
          FileLocation,
          $$FileLocationsTableFilterComposer,
          $$FileLocationsTableOrderingComposer,
          $$FileLocationsTableAnnotationComposer,
          $$FileLocationsTableCreateCompanionBuilder,
          $$FileLocationsTableUpdateCompanionBuilder,
          (
            FileLocation,
            BaseReferences<_$AppDatabase, $FileLocationsTable, FileLocation>,
          ),
          FileLocation,
          PrefetchHooks Function()
        > {
  $$FileLocationsTableTableManager(_$AppDatabase db, $FileLocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime> verifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileLocationsCompanion(
                mediaId: mediaId,
                deviceId: deviceId,
                verifiedAt: verifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required String deviceId,
                required DateTime verifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => FileLocationsCompanion.insert(
                mediaId: mediaId,
                deviceId: deviceId,
                verifiedAt: verifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FileLocationsTable, FileLocation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FileLocationsTable,
                    FileLocation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FileLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileLocationsTable,
      FileLocation,
      $$FileLocationsTableFilterComposer,
      $$FileLocationsTableOrderingComposer,
      $$FileLocationsTableAnnotationComposer,
      $$FileLocationsTableCreateCompanionBuilder,
      $$FileLocationsTableUpdateCompanionBuilder,
      (
        FileLocation,
        BaseReferences<_$AppDatabase, $FileLocationsTable, FileLocation>,
      ),
      FileLocation,
      PrefetchHooks Function()
    >;
typedef $$AlbumsTableCreateCompanionBuilder = AlbumsCompanion Function({
  required String id,
  required String familyId,
  required String authorMembershipId,
  required String title,
  Value<bool> collaborative,
  Value<String> sortMode,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$AlbumsTableUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> authorMembershipId,
  Value<String> title,
  Value<bool> collaborative,
  Value<String> sortMode,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$AlbumsTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get collaborative => $composableBuilder(
    column: $table.collaborative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortMode => $composableBuilder(
    column: $table.sortMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlbumsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get collaborative => $composableBuilder(
    column: $table.collaborative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortMode => $composableBuilder(
    column: $table.sortMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlbumsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get collaborative => $composableBuilder(
    column: $table.collaborative,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sortMode =>
      $composableBuilder(column: $table.sortMode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AlbumsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumsTable,
          Album,
          $$AlbumsTableFilterComposer,
          $$AlbumsTableOrderingComposer,
          $$AlbumsTableAnnotationComposer,
          $$AlbumsTableCreateCompanionBuilder,
          $$AlbumsTableUpdateCompanionBuilder,
          (Album, BaseReferences<_$AppDatabase, $AlbumsTable, Album>),
          Album,
          PrefetchHooks Function()
        > {
  $$AlbumsTableTableManager(_$AppDatabase db, $AlbumsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> collaborative = const Value.absent(),
                Value<String> sortMode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                collaborative: collaborative,
                sortMode: sortMode,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String authorMembershipId,
                required String title,
                Value<bool> collaborative = const Value.absent(),
                Value<String> sortMode = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                collaborative: collaborative,
                sortMode: sortMode,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumsTable, Album>(table),
                  BaseReferences<_$AppDatabase, $AlbumsTable, Album>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlbumsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumsTable,
      Album,
      $$AlbumsTableFilterComposer,
      $$AlbumsTableOrderingComposer,
      $$AlbumsTableAnnotationComposer,
      $$AlbumsTableCreateCompanionBuilder,
      $$AlbumsTableUpdateCompanionBuilder,
      (Album, BaseReferences<_$AppDatabase, $AlbumsTable, Album>),
      Album,
      PrefetchHooks Function()
    >;
typedef $$AlbumMediaTableCreateCompanionBuilder = AlbumMediaCompanion Function({
  required String albumId,
  required String mediaId,
  required int position,
  required String addedByMembershipId,
  Value<int> rowid,
});
typedef $$AlbumMediaTableUpdateCompanionBuilder = AlbumMediaCompanion Function({
  Value<String> albumId,
  Value<String> mediaId,
  Value<int> position,
  Value<String> addedByMembershipId,
  Value<int> rowid,
});

class $$AlbumMediaTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumMediaTable> {
  $$AlbumMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedByMembershipId => $composableBuilder(
    column: $table.addedByMembershipId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlbumMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumMediaTable> {
  $$AlbumMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedByMembershipId => $composableBuilder(
    column: $table.addedByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlbumMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumMediaTable> {
  $$AlbumMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get addedByMembershipId => $composableBuilder(
    column: $table.addedByMembershipId,
    builder: (column) => column,
  );
}

class $$AlbumMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumMediaTable,
          AlbumMediaLink,
          $$AlbumMediaTableFilterComposer,
          $$AlbumMediaTableOrderingComposer,
          $$AlbumMediaTableAnnotationComposer,
          $$AlbumMediaTableCreateCompanionBuilder,
          $$AlbumMediaTableUpdateCompanionBuilder,
          (
            AlbumMediaLink,
            BaseReferences<_$AppDatabase, $AlbumMediaTable, AlbumMediaLink>,
          ),
          AlbumMediaLink,
          PrefetchHooks Function()
        > {
  $$AlbumMediaTableTableManager(_$AppDatabase db, $AlbumMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> addedByMembershipId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumMediaCompanion(
                albumId: albumId,
                mediaId: mediaId,
                position: position,
                addedByMembershipId: addedByMembershipId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String mediaId,
                required int position,
                required String addedByMembershipId,
                Value<int> rowid = const Value.absent(),
              }) => AlbumMediaCompanion.insert(
                albumId: albumId,
                mediaId: mediaId,
                position: position,
                addedByMembershipId: addedByMembershipId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumMediaTable, AlbumMediaLink>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AlbumMediaTable,
                    AlbumMediaLink
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlbumMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumMediaTable,
      AlbumMediaLink,
      $$AlbumMediaTableFilterComposer,
      $$AlbumMediaTableOrderingComposer,
      $$AlbumMediaTableAnnotationComposer,
      $$AlbumMediaTableCreateCompanionBuilder,
      $$AlbumMediaTableUpdateCompanionBuilder,
      (
        AlbumMediaLink,
        BaseReferences<_$AppDatabase, $AlbumMediaTable, AlbumMediaLink>,
      ),
      AlbumMediaLink,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  required String personId,
  Value<String?> postId,
  Value<String?> mediaId,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String> personId,
  Value<String?> postId,
  Value<String?> mediaId,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String?> postId = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                personId: personId,
                postId: postId,
                mediaId: mediaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personId,
                Value<String?> postId = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                personId: personId,
                postId: postId,
                mediaId: mediaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  BaseReferences<_$AppDatabase, $TagsTable, Tag>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$CommentsTableCreateCompanionBuilder = CommentsCompanion Function({
  required String id,
  required String postId,
  required String authorMembershipId,
  required String body,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<String?> audioPath,
  Value<int?> audioSeconds,
  Value<int> rowid,
});
typedef $$CommentsTableUpdateCompanionBuilder = CommentsCompanion Function({
  Value<String> id,
  Value<String> postId,
  Value<String> authorMembershipId,
  Value<String> body,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<String?> audioPath,
  Value<int?> audioSeconds,
  Value<int> rowid,
});

class $$CommentsTableFilterComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => column,
  );
}

class $$CommentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommentsTable,
          Comment,
          $$CommentsTableFilterComposer,
          $$CommentsTableOrderingComposer,
          $$CommentsTableAnnotationComposer,
          $$CommentsTableCreateCompanionBuilder,
          $$CommentsTableUpdateCompanionBuilder,
          (Comment, BaseReferences<_$AppDatabase, $CommentsTable, Comment>),
          Comment,
          PrefetchHooks Function()
        > {
  $$CommentsTableTableManager(_$AppDatabase db, $CommentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> postId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<int?> audioSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommentsCompanion(
                id: id,
                postId: postId,
                authorMembershipId: authorMembershipId,
                body: body,
                createdAt: createdAt,
                deletedAt: deletedAt,
                audioPath: audioPath,
                audioSeconds: audioSeconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String postId,
                required String authorMembershipId,
                required String body,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<int?> audioSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommentsCompanion.insert(
                id: id,
                postId: postId,
                authorMembershipId: authorMembershipId,
                body: body,
                createdAt: createdAt,
                deletedAt: deletedAt,
                audioPath: audioPath,
                audioSeconds: audioSeconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommentsTable, Comment>(table),
                  BaseReferences<_$AppDatabase, $CommentsTable, Comment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommentsTable,
      Comment,
      $$CommentsTableFilterComposer,
      $$CommentsTableOrderingComposer,
      $$CommentsTableAnnotationComposer,
      $$CommentsTableCreateCompanionBuilder,
      $$CommentsTableUpdateCompanionBuilder,
      (Comment, BaseReferences<_$AppDatabase, $CommentsTable, Comment>),
      Comment,
      PrefetchHooks Function()
    >;
typedef $$ReactionsTableCreateCompanionBuilder = ReactionsCompanion Function({
  required String postId,
  required String membershipId,
  Value<String> kind,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ReactionsTableUpdateCompanionBuilder = ReactionsCompanion Function({
  Value<String> postId,
  Value<String> membershipId,
  Value<String> kind,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$ReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get postId => $composableBuilder(
    column: $table.postId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get postId =>
      $composableBuilder(column: $table.postId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReactionsTable,
          Reaction,
          $$ReactionsTableFilterComposer,
          $$ReactionsTableOrderingComposer,
          $$ReactionsTableAnnotationComposer,
          $$ReactionsTableCreateCompanionBuilder,
          $$ReactionsTableUpdateCompanionBuilder,
          (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
          Reaction,
          PrefetchHooks Function()
        > {
  $$ReactionsTableTableManager(_$AppDatabase db, $ReactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> postId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion(
                postId: postId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String postId,
                required String membershipId,
                Value<String> kind = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion.insert(
                postId: postId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReactionsTable, Reaction>(table),
                  BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReactionsTable,
      Reaction,
      $$ReactionsTableFilterComposer,
      $$ReactionsTableOrderingComposer,
      $$ReactionsTableAnnotationComposer,
      $$ReactionsTableCreateCompanionBuilder,
      $$ReactionsTableUpdateCompanionBuilder,
      (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
      Reaction,
      PrefetchHooks Function()
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String familyId,
  required String title,
  Value<String?> location,
  required DateTime startsAt,
  Value<bool> allDay,
  required String createdByMembershipId,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<String?> notes,
  Value<DateTime?> updatedAt,
  Value<String?> updatedByMembershipId,
  Value<String?> invitees,
  Value<DateTime?> cancelledAt,
  Value<DateTime?> previousStartsAt,
  Value<String?> previousLocation,
  Value<String?> cancelNote,
  Value<bool> dateOpen,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> title,
  Value<String?> location,
  Value<DateTime> startsAt,
  Value<bool> allDay,
  Value<String> createdByMembershipId,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<String?> notes,
  Value<DateTime?> updatedAt,
  Value<String?> updatedByMembershipId,
  Value<String?> invitees,
  Value<DateTime?> cancelledAt,
  Value<DateTime?> previousStartsAt,
  Value<String?> previousLocation,
  Value<String?> cancelNote,
  Value<bool> dateOpen,
  Value<int> rowid,
});

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedByMembershipId => $composableBuilder(
    column: $table.updatedByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitees => $composableBuilder(
    column: $table.invitees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previousStartsAt => $composableBuilder(
    column: $table.previousStartsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousLocation => $composableBuilder(
    column: $table.previousLocation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancelNote => $composableBuilder(
    column: $table.cancelNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dateOpen => $composableBuilder(
    column: $table.dateOpen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedByMembershipId => $composableBuilder(
    column: $table.updatedByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitees => $composableBuilder(
    column: $table.invitees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previousStartsAt => $composableBuilder(
    column: $table.previousStartsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousLocation => $composableBuilder(
    column: $table.previousLocation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancelNote => $composableBuilder(
    column: $table.cancelNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dateOpen => $composableBuilder(
    column: $table.dateOpen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedByMembershipId => $composableBuilder(
    column: $table.updatedByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invitees =>
      $composableBuilder(column: $table.invitees, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
    column: $table.cancelledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previousStartsAt => $composableBuilder(
    column: $table.previousStartsAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousLocation => $composableBuilder(
    column: $table.previousLocation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancelNote => $composableBuilder(
    column: $table.cancelNote,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dateOpen =>
      $composableBuilder(column: $table.dateOpen, builder: (column) => column);
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          FamilyEvent,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (
            FamilyEvent,
            BaseReferences<_$AppDatabase, $EventsTable, FamilyEvent>,
          ),
          FamilyEvent,
          PrefetchHooks Function()
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<DateTime> startsAt = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<String> createdByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> updatedByMembershipId = const Value.absent(),
                Value<String?> invitees = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<DateTime?> previousStartsAt = const Value.absent(),
                Value<String?> previousLocation = const Value.absent(),
                Value<String?> cancelNote = const Value.absent(),
                Value<bool> dateOpen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                familyId: familyId,
                title: title,
                location: location,
                startsAt: startsAt,
                allDay: allDay,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                notes: notes,
                updatedAt: updatedAt,
                updatedByMembershipId: updatedByMembershipId,
                invitees: invitees,
                cancelledAt: cancelledAt,
                previousStartsAt: previousStartsAt,
                previousLocation: previousLocation,
                cancelNote: cancelNote,
                dateOpen: dateOpen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String title,
                Value<String?> location = const Value.absent(),
                required DateTime startsAt,
                Value<bool> allDay = const Value.absent(),
                required String createdByMembershipId,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> updatedByMembershipId = const Value.absent(),
                Value<String?> invitees = const Value.absent(),
                Value<DateTime?> cancelledAt = const Value.absent(),
                Value<DateTime?> previousStartsAt = const Value.absent(),
                Value<String?> previousLocation = const Value.absent(),
                Value<String?> cancelNote = const Value.absent(),
                Value<bool> dateOpen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                familyId: familyId,
                title: title,
                location: location,
                startsAt: startsAt,
                allDay: allDay,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                notes: notes,
                updatedAt: updatedAt,
                updatedByMembershipId: updatedByMembershipId,
                invitees: invitees,
                cancelledAt: cancelledAt,
                previousStartsAt: previousStartsAt,
                previousLocation: previousLocation,
                cancelNote: cancelNote,
                dateOpen: dateOpen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, FamilyEvent>(table),
                  BaseReferences<_$AppDatabase, $EventsTable, FamilyEvent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      FamilyEvent,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (FamilyEvent, BaseReferences<_$AppDatabase, $EventsTable, FamilyEvent>),
      FamilyEvent,
      PrefetchHooks Function()
    >;
typedef $$AttendancesTableCreateCompanionBuilder =
    AttendancesCompanion Function({
      required String eventId,
      required String personId,
      required String response,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AttendancesTableUpdateCompanionBuilder =
    AttendancesCompanion Function({
      Value<String> eventId,
      Value<String> personId,
      Value<String> response,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AttendancesTableFilterComposer
    extends Composer<_$AppDatabase, $AttendancesTable> {
  $$AttendancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendancesTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendancesTable> {
  $$AttendancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendancesTable> {
  $$AttendancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get response =>
      $composableBuilder(column: $table.response, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AttendancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendancesTable,
          Attendance,
          $$AttendancesTableFilterComposer,
          $$AttendancesTableOrderingComposer,
          $$AttendancesTableAnnotationComposer,
          $$AttendancesTableCreateCompanionBuilder,
          $$AttendancesTableUpdateCompanionBuilder,
          (
            Attendance,
            BaseReferences<_$AppDatabase, $AttendancesTable, Attendance>,
          ),
          Attendance,
          PrefetchHooks Function()
        > {
  $$AttendancesTableTableManager(_$AppDatabase db, $AttendancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> response = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendancesCompanion(
                eventId: eventId,
                personId: personId,
                response: response,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String personId,
                required String response,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendancesCompanion.insert(
                eventId: eventId,
                personId: personId,
                response: response,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendancesTable, Attendance>(table),
                  BaseReferences<_$AppDatabase, $AttendancesTable, Attendance>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttendancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendancesTable,
      Attendance,
      $$AttendancesTableFilterComposer,
      $$AttendancesTableOrderingComposer,
      $$AttendancesTableAnnotationComposer,
      $$AttendancesTableCreateCompanionBuilder,
      $$AttendancesTableUpdateCompanionBuilder,
      (
        Attendance,
        BaseReferences<_$AppDatabase, $AttendancesTable, Attendance>,
      ),
      Attendance,
      PrefetchHooks Function()
    >;
typedef $$AuditEntriesTableCreateCompanionBuilder =
    AuditEntriesCompanion Function({
      required String id,
      required String membershipId,
      required String action,
      Value<String?> targetId,
      required DateTime at,
      Value<int> rowid,
    });
typedef $$AuditEntriesTableUpdateCompanionBuilder =
    AuditEntriesCompanion Function({
      Value<String> id,
      Value<String> membershipId,
      Value<String> action,
      Value<String?> targetId,
      Value<DateTime> at,
      Value<int> rowid,
    });

class $$AuditEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$AuditEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditEntriesTable,
          AuditEntry,
          $$AuditEntriesTableFilterComposer,
          $$AuditEntriesTableOrderingComposer,
          $$AuditEntriesTableAnnotationComposer,
          $$AuditEntriesTableCreateCompanionBuilder,
          $$AuditEntriesTableUpdateCompanionBuilder,
          (
            AuditEntry,
            BaseReferences<_$AppDatabase, $AuditEntriesTable, AuditEntry>,
          ),
          AuditEntry,
          PrefetchHooks Function()
        > {
  $$AuditEntriesTableTableManager(_$AppDatabase db, $AuditEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion(
                id: id,
                membershipId: membershipId,
                action: action,
                targetId: targetId,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String membershipId,
                required String action,
                Value<String?> targetId = const Value.absent(),
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion.insert(
                id: id,
                membershipId: membershipId,
                action: action,
                targetId: targetId,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditEntriesTable, AuditEntry>(table),
                  BaseReferences<_$AppDatabase, $AuditEntriesTable, AuditEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditEntriesTable,
      AuditEntry,
      $$AuditEntriesTableFilterComposer,
      $$AuditEntriesTableOrderingComposer,
      $$AuditEntriesTableAnnotationComposer,
      $$AuditEntriesTableCreateCompanionBuilder,
      $$AuditEntriesTableUpdateCompanionBuilder,
      (
        AuditEntry,
        BaseReferences<_$AppDatabase, $AuditEntriesTable, AuditEntry>,
      ),
      AuditEntry,
      PrefetchHooks Function()
    >;
typedef $$NodesTableCreateCompanionBuilder = NodesCompanion Function({
  required String id,
  required String name,
  required String urls,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$NodesTableUpdateCompanionBuilder = NodesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> urls,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$NodesTableFilterComposer extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urls => $composableBuilder(
    column: $table.urls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NodesTableOrderingComposer
    extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urls => $composableBuilder(
    column: $table.urls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get urls =>
      $composableBuilder(column: $table.urls, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NodesTable,
          FamilyNode,
          $$NodesTableFilterComposer,
          $$NodesTableOrderingComposer,
          $$NodesTableAnnotationComposer,
          $$NodesTableCreateCompanionBuilder,
          $$NodesTableUpdateCompanionBuilder,
          (FamilyNode, BaseReferences<_$AppDatabase, $NodesTable, FamilyNode>),
          FamilyNode,
          PrefetchHooks Function()
        > {
  $$NodesTableTableManager(_$AppDatabase db, $NodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> urls = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion(
                id: id,
                name: name,
                urls: urls,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String urls,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion.insert(
                id: id,
                name: name,
                urls: urls,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NodesTable, FamilyNode>(table),
                  BaseReferences<_$AppDatabase, $NodesTable, FamilyNode>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NodesTable,
      FamilyNode,
      $$NodesTableFilterComposer,
      $$NodesTableOrderingComposer,
      $$NodesTableAnnotationComposer,
      $$NodesTableCreateCompanionBuilder,
      $$NodesTableUpdateCompanionBuilder,
      (FamilyNode, BaseReferences<_$AppDatabase, $NodesTable, FamilyNode>),
      FamilyNode,
      PrefetchHooks Function()
    >;
typedef $$FamilyListsTableCreateCompanionBuilder =
    FamilyListsCompanion Function({
      required String id,
      required String familyId,
      required String authorMembershipId,
      required String title,
      Value<String> kind,
      Value<String?> ownerPersonId,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<String?> eventId,
      Value<int> rowid,
    });
typedef $$FamilyListsTableUpdateCompanionBuilder =
    FamilyListsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> authorMembershipId,
      Value<String> title,
      Value<String> kind,
      Value<String?> ownerPersonId,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<String?> eventId,
      Value<int> rowid,
    });

class $$FamilyListsTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyListsTable> {
  $$FamilyListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerPersonId => $composableBuilder(
    column: $table.ownerPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamilyListsTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyListsTable> {
  $$FamilyListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerPersonId => $composableBuilder(
    column: $table.ownerPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamilyListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyListsTable> {
  $$FamilyListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ownerPersonId => $composableBuilder(
    column: $table.ownerPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);
}

class $$FamilyListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyListsTable,
          FamilyList,
          $$FamilyListsTableFilterComposer,
          $$FamilyListsTableOrderingComposer,
          $$FamilyListsTableAnnotationComposer,
          $$FamilyListsTableCreateCompanionBuilder,
          $$FamilyListsTableUpdateCompanionBuilder,
          (
            FamilyList,
            BaseReferences<_$AppDatabase, $FamilyListsTable, FamilyList>,
          ),
          FamilyList,
          PrefetchHooks Function()
        > {
  $$FamilyListsTableTableManager(_$AppDatabase db, $FamilyListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> ownerPersonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyListsCompanion(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                kind: kind,
                ownerPersonId: ownerPersonId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                eventId: eventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String authorMembershipId,
                required String title,
                Value<String> kind = const Value.absent(),
                Value<String?> ownerPersonId = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyListsCompanion.insert(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                kind: kind,
                ownerPersonId: ownerPersonId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                eventId: eventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyListsTable, FamilyList>(table),
                  BaseReferences<_$AppDatabase, $FamilyListsTable, FamilyList>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamilyListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyListsTable,
      FamilyList,
      $$FamilyListsTableFilterComposer,
      $$FamilyListsTableOrderingComposer,
      $$FamilyListsTableAnnotationComposer,
      $$FamilyListsTableCreateCompanionBuilder,
      $$FamilyListsTableUpdateCompanionBuilder,
      (
        FamilyList,
        BaseReferences<_$AppDatabase, $FamilyListsTable, FamilyList>,
      ),
      FamilyList,
      PrefetchHooks Function()
    >;
typedef $$ListItemsTableCreateCompanionBuilder = ListItemsCompanion Function({
  required String id,
  required String listId,
  required String body,
  Value<String?> note,
  Value<bool> done,
  Value<String?> assigneePersonId,
  Value<String?> reservedByPersonId,
  required int position,
  required String createdByMembershipId,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ListItemsTableUpdateCompanionBuilder = ListItemsCompanion Function({
  Value<String> id,
  Value<String> listId,
  Value<String> body,
  Value<String?> note,
  Value<bool> done,
  Value<String?> assigneePersonId,
  Value<String?> reservedByPersonId,
  Value<int> position,
  Value<String> createdByMembershipId,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneePersonId => $composableBuilder(
    column: $table.assigneePersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reservedByPersonId => $composableBuilder(
    column: $table.reservedByPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneePersonId => $composableBuilder(
    column: $table.assigneePersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reservedByPersonId => $composableBuilder(
    column: $table.reservedByPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get listId =>
      $composableBuilder(column: $table.listId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<String> get assigneePersonId => $composableBuilder(
    column: $table.assigneePersonId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reservedByPersonId => $composableBuilder(
    column: $table.reservedByPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListItemsTable,
          ListItem,
          $$ListItemsTableFilterComposer,
          $$ListItemsTableOrderingComposer,
          $$ListItemsTableAnnotationComposer,
          $$ListItemsTableCreateCompanionBuilder,
          $$ListItemsTableUpdateCompanionBuilder,
          (ListItem, BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>),
          ListItem,
          PrefetchHooks Function()
        > {
  $$ListItemsTableTableManager(_$AppDatabase db, $ListItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<String?> assigneePersonId = const Value.absent(),
                Value<String?> reservedByPersonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> createdByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion(
                id: id,
                listId: listId,
                body: body,
                note: note,
                done: done,
                assigneePersonId: assigneePersonId,
                reservedByPersonId: reservedByPersonId,
                position: position,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String listId,
                required String body,
                Value<String?> note = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<String?> assigneePersonId = const Value.absent(),
                Value<String?> reservedByPersonId = const Value.absent(),
                required int position,
                required String createdByMembershipId,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion.insert(
                id: id,
                listId: listId,
                body: body,
                note: note,
                done: done,
                assigneePersonId: assigneePersonId,
                reservedByPersonId: reservedByPersonId,
                position: position,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTable, ListItem>(table),
                  BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListItemsTable,
      ListItem,
      $$ListItemsTableFilterComposer,
      $$ListItemsTableOrderingComposer,
      $$ListItemsTableAnnotationComposer,
      $$ListItemsTableCreateCompanionBuilder,
      $$ListItemsTableUpdateCompanionBuilder,
      (ListItem, BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>),
      ListItem,
      PrefetchHooks Function()
    >;
typedef $$CapsulesTableCreateCompanionBuilder = CapsulesCompanion Function({
  required String id,
  required String familyId,
  required String authorMembershipId,
  required String title,
  Value<String> message,
  required DateTime opensAt,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$CapsulesTableUpdateCompanionBuilder = CapsulesCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> authorMembershipId,
  Value<String> title,
  Value<String> message,
  Value<DateTime> opensAt,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$CapsulesTableFilterComposer
    extends Composer<_$AppDatabase, $CapsulesTable> {
  $$CapsulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get opensAt => $composableBuilder(
    column: $table.opensAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CapsulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CapsulesTable> {
  $$CapsulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get opensAt => $composableBuilder(
    column: $table.opensAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CapsulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CapsulesTable> {
  $$CapsulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get opensAt =>
      $composableBuilder(column: $table.opensAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CapsulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CapsulesTable,
          Capsule,
          $$CapsulesTableFilterComposer,
          $$CapsulesTableOrderingComposer,
          $$CapsulesTableAnnotationComposer,
          $$CapsulesTableCreateCompanionBuilder,
          $$CapsulesTableUpdateCompanionBuilder,
          (Capsule, BaseReferences<_$AppDatabase, $CapsulesTable, Capsule>),
          Capsule,
          PrefetchHooks Function()
        > {
  $$CapsulesTableTableManager(_$AppDatabase db, $CapsulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CapsulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CapsulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CapsulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime> opensAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapsulesCompanion(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                message: message,
                opensAt: opensAt,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String authorMembershipId,
                required String title,
                Value<String> message = const Value.absent(),
                required DateTime opensAt,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapsulesCompanion.insert(
                id: id,
                familyId: familyId,
                authorMembershipId: authorMembershipId,
                title: title,
                message: message,
                opensAt: opensAt,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CapsulesTable, Capsule>(table),
                  BaseReferences<_$AppDatabase, $CapsulesTable, Capsule>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CapsulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CapsulesTable,
      Capsule,
      $$CapsulesTableFilterComposer,
      $$CapsulesTableOrderingComposer,
      $$CapsulesTableAnnotationComposer,
      $$CapsulesTableCreateCompanionBuilder,
      $$CapsulesTableUpdateCompanionBuilder,
      (Capsule, BaseReferences<_$AppDatabase, $CapsulesTable, Capsule>),
      Capsule,
      PrefetchHooks Function()
    >;
typedef $$CapsuleRecipientsTableCreateCompanionBuilder =
    CapsuleRecipientsCompanion Function({
      required String capsuleId,
      required String personId,
      Value<int> rowid,
    });
typedef $$CapsuleRecipientsTableUpdateCompanionBuilder =
    CapsuleRecipientsCompanion Function({
      Value<String> capsuleId,
      Value<String> personId,
      Value<int> rowid,
    });

class $$CapsuleRecipientsTableFilterComposer
    extends Composer<_$AppDatabase, $CapsuleRecipientsTable> {
  $$CapsuleRecipientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get capsuleId => $composableBuilder(
    column: $table.capsuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CapsuleRecipientsTableOrderingComposer
    extends Composer<_$AppDatabase, $CapsuleRecipientsTable> {
  $$CapsuleRecipientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get capsuleId => $composableBuilder(
    column: $table.capsuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CapsuleRecipientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CapsuleRecipientsTable> {
  $$CapsuleRecipientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get capsuleId =>
      $composableBuilder(column: $table.capsuleId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);
}

class $$CapsuleRecipientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CapsuleRecipientsTable,
          CapsuleRecipient,
          $$CapsuleRecipientsTableFilterComposer,
          $$CapsuleRecipientsTableOrderingComposer,
          $$CapsuleRecipientsTableAnnotationComposer,
          $$CapsuleRecipientsTableCreateCompanionBuilder,
          $$CapsuleRecipientsTableUpdateCompanionBuilder,
          (
            CapsuleRecipient,
            BaseReferences<
              _$AppDatabase,
              $CapsuleRecipientsTable,
              CapsuleRecipient
            >,
          ),
          CapsuleRecipient,
          PrefetchHooks Function()
        > {
  $$CapsuleRecipientsTableTableManager(
    _$AppDatabase db,
    $CapsuleRecipientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CapsuleRecipientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CapsuleRecipientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CapsuleRecipientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> capsuleId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapsuleRecipientsCompanion(
                capsuleId: capsuleId,
                personId: personId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String capsuleId,
                required String personId,
                Value<int> rowid = const Value.absent(),
              }) => CapsuleRecipientsCompanion.insert(
                capsuleId: capsuleId,
                personId: personId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CapsuleRecipientsTable, CapsuleRecipient>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CapsuleRecipientsTable,
                    CapsuleRecipient
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CapsuleRecipientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CapsuleRecipientsTable,
      CapsuleRecipient,
      $$CapsuleRecipientsTableFilterComposer,
      $$CapsuleRecipientsTableOrderingComposer,
      $$CapsuleRecipientsTableAnnotationComposer,
      $$CapsuleRecipientsTableCreateCompanionBuilder,
      $$CapsuleRecipientsTableUpdateCompanionBuilder,
      (
        CapsuleRecipient,
        BaseReferences<
          _$AppDatabase,
          $CapsuleRecipientsTable,
          CapsuleRecipient
        >,
      ),
      CapsuleRecipient,
      PrefetchHooks Function()
    >;
typedef $$CapsuleMediaTableCreateCompanionBuilder =
    CapsuleMediaCompanion Function({
      required String capsuleId,
      required String mediaId,
      required int position,
      Value<int> rowid,
    });
typedef $$CapsuleMediaTableUpdateCompanionBuilder =
    CapsuleMediaCompanion Function({
      Value<String> capsuleId,
      Value<String> mediaId,
      Value<int> position,
      Value<int> rowid,
    });

class $$CapsuleMediaTableFilterComposer
    extends Composer<_$AppDatabase, $CapsuleMediaTable> {
  $$CapsuleMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get capsuleId => $composableBuilder(
    column: $table.capsuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CapsuleMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $CapsuleMediaTable> {
  $$CapsuleMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get capsuleId => $composableBuilder(
    column: $table.capsuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CapsuleMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $CapsuleMediaTable> {
  $$CapsuleMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get capsuleId =>
      $composableBuilder(column: $table.capsuleId, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$CapsuleMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CapsuleMediaTable,
          CapsuleMediaLink,
          $$CapsuleMediaTableFilterComposer,
          $$CapsuleMediaTableOrderingComposer,
          $$CapsuleMediaTableAnnotationComposer,
          $$CapsuleMediaTableCreateCompanionBuilder,
          $$CapsuleMediaTableUpdateCompanionBuilder,
          (
            CapsuleMediaLink,
            BaseReferences<_$AppDatabase, $CapsuleMediaTable, CapsuleMediaLink>,
          ),
          CapsuleMediaLink,
          PrefetchHooks Function()
        > {
  $$CapsuleMediaTableTableManager(_$AppDatabase db, $CapsuleMediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CapsuleMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CapsuleMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CapsuleMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> capsuleId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapsuleMediaCompanion(
                capsuleId: capsuleId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String capsuleId,
                required String mediaId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => CapsuleMediaCompanion.insert(
                capsuleId: capsuleId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CapsuleMediaTable, CapsuleMediaLink>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CapsuleMediaTable,
                    CapsuleMediaLink
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CapsuleMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CapsuleMediaTable,
      CapsuleMediaLink,
      $$CapsuleMediaTableFilterComposer,
      $$CapsuleMediaTableOrderingComposer,
      $$CapsuleMediaTableAnnotationComposer,
      $$CapsuleMediaTableCreateCompanionBuilder,
      $$CapsuleMediaTableUpdateCompanionBuilder,
      (
        CapsuleMediaLink,
        BaseReferences<_$AppDatabase, $CapsuleMediaTable, CapsuleMediaLink>,
      ),
      CapsuleMediaLink,
      PrefetchHooks Function()
    >;
typedef $$ReactionKindsTableCreateCompanionBuilder =
    ReactionKindsCompanion Function({
      required String id,
      required String familyId,
      required String emoji,
      required String label,
      required int position,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ReactionKindsTableUpdateCompanionBuilder =
    ReactionKindsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> emoji,
      Value<String> label,
      Value<int> position,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ReactionKindsTableFilterComposer
    extends Composer<_$AppDatabase, $ReactionKindsTable> {
  $$ReactionKindsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReactionKindsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReactionKindsTable> {
  $$ReactionKindsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReactionKindsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReactionKindsTable> {
  $$ReactionKindsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ReactionKindsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReactionKindsTable,
          ReactionKind,
          $$ReactionKindsTableFilterComposer,
          $$ReactionKindsTableOrderingComposer,
          $$ReactionKindsTableAnnotationComposer,
          $$ReactionKindsTableCreateCompanionBuilder,
          $$ReactionKindsTableUpdateCompanionBuilder,
          (
            ReactionKind,
            BaseReferences<_$AppDatabase, $ReactionKindsTable, ReactionKind>,
          ),
          ReactionKind,
          PrefetchHooks Function()
        > {
  $$ReactionKindsTableTableManager(_$AppDatabase db, $ReactionKindsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReactionKindsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReactionKindsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReactionKindsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionKindsCompanion(
                id: id,
                familyId: familyId,
                emoji: emoji,
                label: label,
                position: position,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String emoji,
                required String label,
                required int position,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionKindsCompanion.insert(
                id: id,
                familyId: familyId,
                emoji: emoji,
                label: label,
                position: position,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReactionKindsTable, ReactionKind>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReactionKindsTable,
                    ReactionKind
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReactionKindsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReactionKindsTable,
      ReactionKind,
      $$ReactionKindsTableFilterComposer,
      $$ReactionKindsTableOrderingComposer,
      $$ReactionKindsTableAnnotationComposer,
      $$ReactionKindsTableCreateCompanionBuilder,
      $$ReactionKindsTableUpdateCompanionBuilder,
      (
        ReactionKind,
        BaseReferences<_$AppDatabase, $ReactionKindsTable, ReactionKind>,
      ),
      ReactionKind,
      PrefetchHooks Function()
    >;
typedef $$WeeklyQuestionsTableCreateCompanionBuilder =
    WeeklyQuestionsCompanion Function({
      required String id,
      required String familyId,
      required String body,
      Value<DateTime?> weekStart,
      Value<String?> proposedByMembershipId,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$WeeklyQuestionsTableUpdateCompanionBuilder =
    WeeklyQuestionsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> body,
      Value<DateTime?> weekStart,
      Value<String?> proposedByMembershipId,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$WeeklyQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklyQuestionsTable> {
  $$WeeklyQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proposedByMembershipId => $composableBuilder(
    column: $table.proposedByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklyQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklyQuestionsTable> {
  $$WeeklyQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proposedByMembershipId => $composableBuilder(
    column: $table.proposedByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklyQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklyQuestionsTable> {
  $$WeeklyQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get proposedByMembershipId => $composableBuilder(
    column: $table.proposedByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$WeeklyQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklyQuestionsTable,
          WeeklyQuestion,
          $$WeeklyQuestionsTableFilterComposer,
          $$WeeklyQuestionsTableOrderingComposer,
          $$WeeklyQuestionsTableAnnotationComposer,
          $$WeeklyQuestionsTableCreateCompanionBuilder,
          $$WeeklyQuestionsTableUpdateCompanionBuilder,
          (
            WeeklyQuestion,
            BaseReferences<
              _$AppDatabase,
              $WeeklyQuestionsTable,
              WeeklyQuestion
            >,
          ),
          WeeklyQuestion,
          PrefetchHooks Function()
        > {
  $$WeeklyQuestionsTableTableManager(
    _$AppDatabase db,
    $WeeklyQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklyQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklyQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklyQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime?> weekStart = const Value.absent(),
                Value<String?> proposedByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyQuestionsCompanion(
                id: id,
                familyId: familyId,
                body: body,
                weekStart: weekStart,
                proposedByMembershipId: proposedByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String body,
                Value<DateTime?> weekStart = const Value.absent(),
                Value<String?> proposedByMembershipId = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyQuestionsCompanion.insert(
                id: id,
                familyId: familyId,
                body: body,
                weekStart: weekStart,
                proposedByMembershipId: proposedByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeklyQuestionsTable, WeeklyQuestion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeeklyQuestionsTable,
                    WeeklyQuestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklyQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklyQuestionsTable,
      WeeklyQuestion,
      $$WeeklyQuestionsTableFilterComposer,
      $$WeeklyQuestionsTableOrderingComposer,
      $$WeeklyQuestionsTableAnnotationComposer,
      $$WeeklyQuestionsTableCreateCompanionBuilder,
      $$WeeklyQuestionsTableUpdateCompanionBuilder,
      (
        WeeklyQuestion,
        BaseReferences<_$AppDatabase, $WeeklyQuestionsTable, WeeklyQuestion>,
      ),
      WeeklyQuestion,
      PrefetchHooks Function()
    >;
typedef $$QuestionAnswersTableCreateCompanionBuilder =
    QuestionAnswersCompanion Function({
      required String id,
      required String questionId,
      required String authorMembershipId,
      required String body,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$QuestionAnswersTableUpdateCompanionBuilder =
    QuestionAnswersCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<String> authorMembershipId,
      Value<String> body,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$QuestionAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionAnswersTable> {
  $$QuestionAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionAnswersTable> {
  $$QuestionAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionAnswersTable> {
  $$QuestionAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$QuestionAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionAnswersTable,
          QuestionAnswer,
          $$QuestionAnswersTableFilterComposer,
          $$QuestionAnswersTableOrderingComposer,
          $$QuestionAnswersTableAnnotationComposer,
          $$QuestionAnswersTableCreateCompanionBuilder,
          $$QuestionAnswersTableUpdateCompanionBuilder,
          (
            QuestionAnswer,
            BaseReferences<
              _$AppDatabase,
              $QuestionAnswersTable,
              QuestionAnswer
            >,
          ),
          QuestionAnswer,
          PrefetchHooks Function()
        > {
  $$QuestionAnswersTableTableManager(
    _$AppDatabase db,
    $QuestionAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionAnswersCompanion(
                id: id,
                questionId: questionId,
                authorMembershipId: authorMembershipId,
                body: body,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String questionId,
                required String authorMembershipId,
                required String body,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionAnswersCompanion.insert(
                id: id,
                questionId: questionId,
                authorMembershipId: authorMembershipId,
                body: body,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionAnswersTable, QuestionAnswer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QuestionAnswersTable,
                    QuestionAnswer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionAnswersTable,
      QuestionAnswer,
      $$QuestionAnswersTableFilterComposer,
      $$QuestionAnswersTableOrderingComposer,
      $$QuestionAnswersTableAnnotationComposer,
      $$QuestionAnswersTableCreateCompanionBuilder,
      $$QuestionAnswersTableUpdateCompanionBuilder,
      (
        QuestionAnswer,
        BaseReferences<_$AppDatabase, $QuestionAnswersTable, QuestionAnswer>,
      ),
      QuestionAnswer,
      PrefetchHooks Function()
    >;
typedef $$SecretSantasTableCreateCompanionBuilder =
    SecretSantasCompanion Function({
      required String id,
      required String familyId,
      required String title,
      Value<String?> budget,
      Value<DateTime?> exchangeDate,
      required String createdByMembershipId,
      required DateTime createdAt,
      Value<DateTime?> drawnAt,
      Value<DateTime?> deletedAt,
      Value<String?> eventId,
      Value<int> rowid,
    });
typedef $$SecretSantasTableUpdateCompanionBuilder =
    SecretSantasCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> title,
      Value<String?> budget,
      Value<DateTime?> exchangeDate,
      Value<String> createdByMembershipId,
      Value<DateTime> createdAt,
      Value<DateTime?> drawnAt,
      Value<DateTime?> deletedAt,
      Value<String?> eventId,
      Value<int> rowid,
    });

class $$SecretSantasTableFilterComposer
    extends Composer<_$AppDatabase, $SecretSantasTable> {
  $$SecretSantasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get budget => $composableBuilder(
    column: $table.budget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get exchangeDate => $composableBuilder(
    column: $table.exchangeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get drawnAt => $composableBuilder(
    column: $table.drawnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SecretSantasTableOrderingComposer
    extends Composer<_$AppDatabase, $SecretSantasTable> {
  $$SecretSantasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get budget => $composableBuilder(
    column: $table.budget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get exchangeDate => $composableBuilder(
    column: $table.exchangeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get drawnAt => $composableBuilder(
    column: $table.drawnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SecretSantasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SecretSantasTable> {
  $$SecretSantasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get budget =>
      $composableBuilder(column: $table.budget, builder: (column) => column);

  GeneratedColumn<DateTime> get exchangeDate => $composableBuilder(
    column: $table.exchangeDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get drawnAt =>
      $composableBuilder(column: $table.drawnAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);
}

class $$SecretSantasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SecretSantasTable,
          SecretSanta,
          $$SecretSantasTableFilterComposer,
          $$SecretSantasTableOrderingComposer,
          $$SecretSantasTableAnnotationComposer,
          $$SecretSantasTableCreateCompanionBuilder,
          $$SecretSantasTableUpdateCompanionBuilder,
          (
            SecretSanta,
            BaseReferences<_$AppDatabase, $SecretSantasTable, SecretSanta>,
          ),
          SecretSanta,
          PrefetchHooks Function()
        > {
  $$SecretSantasTableTableManager(_$AppDatabase db, $SecretSantasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SecretSantasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SecretSantasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SecretSantasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> budget = const Value.absent(),
                Value<DateTime?> exchangeDate = const Value.absent(),
                Value<String> createdByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> drawnAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SecretSantasCompanion(
                id: id,
                familyId: familyId,
                title: title,
                budget: budget,
                exchangeDate: exchangeDate,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                drawnAt: drawnAt,
                deletedAt: deletedAt,
                eventId: eventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String title,
                Value<String?> budget = const Value.absent(),
                Value<DateTime?> exchangeDate = const Value.absent(),
                required String createdByMembershipId,
                required DateTime createdAt,
                Value<DateTime?> drawnAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SecretSantasCompanion.insert(
                id: id,
                familyId: familyId,
                title: title,
                budget: budget,
                exchangeDate: exchangeDate,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                drawnAt: drawnAt,
                deletedAt: deletedAt,
                eventId: eventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SecretSantasTable, SecretSanta>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SecretSantasTable,
                    SecretSanta
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SecretSantasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SecretSantasTable,
      SecretSanta,
      $$SecretSantasTableFilterComposer,
      $$SecretSantasTableOrderingComposer,
      $$SecretSantasTableAnnotationComposer,
      $$SecretSantasTableCreateCompanionBuilder,
      $$SecretSantasTableUpdateCompanionBuilder,
      (
        SecretSanta,
        BaseReferences<_$AppDatabase, $SecretSantasTable, SecretSanta>,
      ),
      SecretSanta,
      PrefetchHooks Function()
    >;
typedef $$SantaParticipantsTableCreateCompanionBuilder =
    SantaParticipantsCompanion Function({
      required String drawId,
      required String personId,
      Value<int> rowid,
    });
typedef $$SantaParticipantsTableUpdateCompanionBuilder =
    SantaParticipantsCompanion Function({
      Value<String> drawId,
      Value<String> personId,
      Value<int> rowid,
    });

class $$SantaParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $SantaParticipantsTable> {
  $$SantaParticipantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SantaParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $SantaParticipantsTable> {
  $$SantaParticipantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SantaParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SantaParticipantsTable> {
  $$SantaParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drawId =>
      $composableBuilder(column: $table.drawId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);
}

class $$SantaParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SantaParticipantsTable,
          SantaParticipant,
          $$SantaParticipantsTableFilterComposer,
          $$SantaParticipantsTableOrderingComposer,
          $$SantaParticipantsTableAnnotationComposer,
          $$SantaParticipantsTableCreateCompanionBuilder,
          $$SantaParticipantsTableUpdateCompanionBuilder,
          (
            SantaParticipant,
            BaseReferences<
              _$AppDatabase,
              $SantaParticipantsTable,
              SantaParticipant
            >,
          ),
          SantaParticipant,
          PrefetchHooks Function()
        > {
  $$SantaParticipantsTableTableManager(
    _$AppDatabase db,
    $SantaParticipantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SantaParticipantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SantaParticipantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SantaParticipantsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> drawId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SantaParticipantsCompanion(
                drawId: drawId,
                personId: personId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drawId,
                required String personId,
                Value<int> rowid = const Value.absent(),
              }) => SantaParticipantsCompanion.insert(
                drawId: drawId,
                personId: personId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SantaParticipantsTable, SantaParticipant>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SantaParticipantsTable,
                    SantaParticipant
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SantaParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SantaParticipantsTable,
      SantaParticipant,
      $$SantaParticipantsTableFilterComposer,
      $$SantaParticipantsTableOrderingComposer,
      $$SantaParticipantsTableAnnotationComposer,
      $$SantaParticipantsTableCreateCompanionBuilder,
      $$SantaParticipantsTableUpdateCompanionBuilder,
      (
        SantaParticipant,
        BaseReferences<
          _$AppDatabase,
          $SantaParticipantsTable,
          SantaParticipant
        >,
      ),
      SantaParticipant,
      PrefetchHooks Function()
    >;
typedef $$SantaExclusionsTableCreateCompanionBuilder =
    SantaExclusionsCompanion Function({
      required String drawId,
      required String personA,
      required String personB,
      Value<int> rowid,
    });
typedef $$SantaExclusionsTableUpdateCompanionBuilder =
    SantaExclusionsCompanion Function({
      Value<String> drawId,
      Value<String> personA,
      Value<String> personB,
      Value<int> rowid,
    });

class $$SantaExclusionsTableFilterComposer
    extends Composer<_$AppDatabase, $SantaExclusionsTable> {
  $$SantaExclusionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personA => $composableBuilder(
    column: $table.personA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personB => $composableBuilder(
    column: $table.personB,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SantaExclusionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SantaExclusionsTable> {
  $$SantaExclusionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personA => $composableBuilder(
    column: $table.personA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personB => $composableBuilder(
    column: $table.personB,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SantaExclusionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SantaExclusionsTable> {
  $$SantaExclusionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drawId =>
      $composableBuilder(column: $table.drawId, builder: (column) => column);

  GeneratedColumn<String> get personA =>
      $composableBuilder(column: $table.personA, builder: (column) => column);

  GeneratedColumn<String> get personB =>
      $composableBuilder(column: $table.personB, builder: (column) => column);
}

class $$SantaExclusionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SantaExclusionsTable,
          SantaExclusion,
          $$SantaExclusionsTableFilterComposer,
          $$SantaExclusionsTableOrderingComposer,
          $$SantaExclusionsTableAnnotationComposer,
          $$SantaExclusionsTableCreateCompanionBuilder,
          $$SantaExclusionsTableUpdateCompanionBuilder,
          (
            SantaExclusion,
            BaseReferences<
              _$AppDatabase,
              $SantaExclusionsTable,
              SantaExclusion
            >,
          ),
          SantaExclusion,
          PrefetchHooks Function()
        > {
  $$SantaExclusionsTableTableManager(
    _$AppDatabase db,
    $SantaExclusionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SantaExclusionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SantaExclusionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SantaExclusionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drawId = const Value.absent(),
                Value<String> personA = const Value.absent(),
                Value<String> personB = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SantaExclusionsCompanion(
                drawId: drawId,
                personA: personA,
                personB: personB,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drawId,
                required String personA,
                required String personB,
                Value<int> rowid = const Value.absent(),
              }) => SantaExclusionsCompanion.insert(
                drawId: drawId,
                personA: personA,
                personB: personB,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SantaExclusionsTable, SantaExclusion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SantaExclusionsTable,
                    SantaExclusion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SantaExclusionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SantaExclusionsTable,
      SantaExclusion,
      $$SantaExclusionsTableFilterComposer,
      $$SantaExclusionsTableOrderingComposer,
      $$SantaExclusionsTableAnnotationComposer,
      $$SantaExclusionsTableCreateCompanionBuilder,
      $$SantaExclusionsTableUpdateCompanionBuilder,
      (
        SantaExclusion,
        BaseReferences<_$AppDatabase, $SantaExclusionsTable, SantaExclusion>,
      ),
      SantaExclusion,
      PrefetchHooks Function()
    >;
typedef $$SantaAssignmentsTableCreateCompanionBuilder =
    SantaAssignmentsCompanion Function({
      required String drawId,
      required String giverPersonId,
      required String receiverPersonId,
      Value<int> rowid,
    });
typedef $$SantaAssignmentsTableUpdateCompanionBuilder =
    SantaAssignmentsCompanion Function({
      Value<String> drawId,
      Value<String> giverPersonId,
      Value<String> receiverPersonId,
      Value<int> rowid,
    });

class $$SantaAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $SantaAssignmentsTable> {
  $$SantaAssignmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get giverPersonId => $composableBuilder(
    column: $table.giverPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiverPersonId => $composableBuilder(
    column: $table.receiverPersonId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SantaAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $SantaAssignmentsTable> {
  $$SantaAssignmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drawId => $composableBuilder(
    column: $table.drawId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get giverPersonId => $composableBuilder(
    column: $table.giverPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiverPersonId => $composableBuilder(
    column: $table.receiverPersonId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SantaAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SantaAssignmentsTable> {
  $$SantaAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drawId =>
      $composableBuilder(column: $table.drawId, builder: (column) => column);

  GeneratedColumn<String> get giverPersonId => $composableBuilder(
    column: $table.giverPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiverPersonId => $composableBuilder(
    column: $table.receiverPersonId,
    builder: (column) => column,
  );
}

class $$SantaAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SantaAssignmentsTable,
          SantaAssignment,
          $$SantaAssignmentsTableFilterComposer,
          $$SantaAssignmentsTableOrderingComposer,
          $$SantaAssignmentsTableAnnotationComposer,
          $$SantaAssignmentsTableCreateCompanionBuilder,
          $$SantaAssignmentsTableUpdateCompanionBuilder,
          (
            SantaAssignment,
            BaseReferences<
              _$AppDatabase,
              $SantaAssignmentsTable,
              SantaAssignment
            >,
          ),
          SantaAssignment,
          PrefetchHooks Function()
        > {
  $$SantaAssignmentsTableTableManager(
    _$AppDatabase db,
    $SantaAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SantaAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SantaAssignmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SantaAssignmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drawId = const Value.absent(),
                Value<String> giverPersonId = const Value.absent(),
                Value<String> receiverPersonId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SantaAssignmentsCompanion(
                drawId: drawId,
                giverPersonId: giverPersonId,
                receiverPersonId: receiverPersonId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drawId,
                required String giverPersonId,
                required String receiverPersonId,
                Value<int> rowid = const Value.absent(),
              }) => SantaAssignmentsCompanion.insert(
                drawId: drawId,
                giverPersonId: giverPersonId,
                receiverPersonId: receiverPersonId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SantaAssignmentsTable, SantaAssignment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SantaAssignmentsTable,
                    SantaAssignment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SantaAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SantaAssignmentsTable,
      SantaAssignment,
      $$SantaAssignmentsTableFilterComposer,
      $$SantaAssignmentsTableOrderingComposer,
      $$SantaAssignmentsTableAnnotationComposer,
      $$SantaAssignmentsTableCreateCompanionBuilder,
      $$SantaAssignmentsTableUpdateCompanionBuilder,
      (
        SantaAssignment,
        BaseReferences<_$AppDatabase, $SantaAssignmentsTable, SantaAssignment>,
      ),
      SantaAssignment,
      PrefetchHooks Function()
    >;
typedef $$VoiceStoriesTableCreateCompanionBuilder =
    VoiceStoriesCompanion Function({
      required String id,
      required String familyId,
      required String narratorPersonId,
      required String recordedByMembershipId,
      required String prompt,
      required String sha256,
      required String audioPath,
      required int durationSeconds,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$VoiceStoriesTableUpdateCompanionBuilder =
    VoiceStoriesCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> narratorPersonId,
      Value<String> recordedByMembershipId,
      Value<String> prompt,
      Value<String> sha256,
      Value<String> audioPath,
      Value<int> durationSeconds,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$VoiceStoriesTableFilterComposer
    extends Composer<_$AppDatabase, $VoiceStoriesTable> {
  $$VoiceStoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get narratorPersonId => $composableBuilder(
    column: $table.narratorPersonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedByMembershipId => $composableBuilder(
    column: $table.recordedByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoiceStoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $VoiceStoriesTable> {
  $$VoiceStoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get narratorPersonId => $composableBuilder(
    column: $table.narratorPersonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedByMembershipId => $composableBuilder(
    column: $table.recordedByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoiceStoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoiceStoriesTable> {
  $$VoiceStoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get narratorPersonId => $composableBuilder(
    column: $table.narratorPersonId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedByMembershipId => $composableBuilder(
    column: $table.recordedByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$VoiceStoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoiceStoriesTable,
          VoiceStory,
          $$VoiceStoriesTableFilterComposer,
          $$VoiceStoriesTableOrderingComposer,
          $$VoiceStoriesTableAnnotationComposer,
          $$VoiceStoriesTableCreateCompanionBuilder,
          $$VoiceStoriesTableUpdateCompanionBuilder,
          (
            VoiceStory,
            BaseReferences<_$AppDatabase, $VoiceStoriesTable, VoiceStory>,
          ),
          VoiceStory,
          PrefetchHooks Function()
        > {
  $$VoiceStoriesTableTableManager(_$AppDatabase db, $VoiceStoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceStoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceStoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceStoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> narratorPersonId = const Value.absent(),
                Value<String> recordedByMembershipId = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> audioPath = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceStoriesCompanion(
                id: id,
                familyId: familyId,
                narratorPersonId: narratorPersonId,
                recordedByMembershipId: recordedByMembershipId,
                prompt: prompt,
                sha256: sha256,
                audioPath: audioPath,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String narratorPersonId,
                required String recordedByMembershipId,
                required String prompt,
                required String sha256,
                required String audioPath,
                required int durationSeconds,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceStoriesCompanion.insert(
                id: id,
                familyId: familyId,
                narratorPersonId: narratorPersonId,
                recordedByMembershipId: recordedByMembershipId,
                prompt: prompt,
                sha256: sha256,
                audioPath: audioPath,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoiceStoriesTable, VoiceStory>(table),
                  BaseReferences<_$AppDatabase, $VoiceStoriesTable, VoiceStory>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoiceStoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoiceStoriesTable,
      VoiceStory,
      $$VoiceStoriesTableFilterComposer,
      $$VoiceStoriesTableOrderingComposer,
      $$VoiceStoriesTableAnnotationComposer,
      $$VoiceStoriesTableCreateCompanionBuilder,
      $$VoiceStoriesTableUpdateCompanionBuilder,
      (
        VoiceStory,
        BaseReferences<_$AppDatabase, $VoiceStoriesTable, VoiceStory>,
      ),
      VoiceStory,
      PrefetchHooks Function()
    >;
typedef $$RelationshipsTableCreateCompanionBuilder =
    RelationshipsCompanion Function({
      required String id,
      required String familyId,
      required String personA,
      required String personB,
      required String kind,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$RelationshipsTableUpdateCompanionBuilder =
    RelationshipsCompanion Function({
      Value<String> id,
      Value<String> familyId,
      Value<String> personA,
      Value<String> personB,
      Value<String> kind,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$RelationshipsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationshipsTable> {
  $$RelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personA => $composableBuilder(
    column: $table.personA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personB => $composableBuilder(
    column: $table.personB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RelationshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationshipsTable> {
  $$RelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personA => $composableBuilder(
    column: $table.personA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personB => $composableBuilder(
    column: $table.personB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RelationshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationshipsTable> {
  $$RelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get personA =>
      $composableBuilder(column: $table.personA, builder: (column) => column);

  GeneratedColumn<String> get personB =>
      $composableBuilder(column: $table.personB, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$RelationshipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationshipsTable,
          Relationship,
          $$RelationshipsTableFilterComposer,
          $$RelationshipsTableOrderingComposer,
          $$RelationshipsTableAnnotationComposer,
          $$RelationshipsTableCreateCompanionBuilder,
          $$RelationshipsTableUpdateCompanionBuilder,
          (
            Relationship,
            BaseReferences<_$AppDatabase, $RelationshipsTable, Relationship>,
          ),
          Relationship,
          PrefetchHooks Function()
        > {
  $$RelationshipsTableTableManager(_$AppDatabase db, $RelationshipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationshipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationshipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> personA = const Value.absent(),
                Value<String> personB = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RelationshipsCompanion(
                id: id,
                familyId: familyId,
                personA: personA,
                personB: personB,
                kind: kind,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String personA,
                required String personB,
                required String kind,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RelationshipsCompanion.insert(
                id: id,
                familyId: familyId,
                personA: personA,
                personB: personB,
                kind: kind,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RelationshipsTable, Relationship>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RelationshipsTable,
                    Relationship
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RelationshipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationshipsTable,
      Relationship,
      $$RelationshipsTableFilterComposer,
      $$RelationshipsTableOrderingComposer,
      $$RelationshipsTableAnnotationComposer,
      $$RelationshipsTableCreateCompanionBuilder,
      $$RelationshipsTableUpdateCompanionBuilder,
      (
        Relationship,
        BaseReferences<_$AppDatabase, $RelationshipsTable, Relationship>,
      ),
      Relationship,
      PrefetchHooks Function()
    >;
typedef $$ChatsTableCreateCompanionBuilder = ChatsCompanion Function({
  required String id,
  required String familyId,
  required String title,
  Value<String> emoji,
  Value<String?> photoPath,
  required String kind,
  required String createdByMembershipId,
  required DateTime createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ChatsTableUpdateCompanionBuilder = ChatsCompanion Function({
  Value<String> id,
  Value<String> familyId,
  Value<String> title,
  Value<String> emoji,
  Value<String?> photoPath,
  Value<String> kind,
  Value<String> createdByMembershipId,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ChatsTableFilterComposer extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get familyId => $composableBuilder(
    column: $table.familyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get familyId =>
      $composableBuilder(column: $table.familyId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get createdByMembershipId => $composableBuilder(
    column: $table.createdByMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ChatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatsTable,
          Chat,
          $$ChatsTableFilterComposer,
          $$ChatsTableOrderingComposer,
          $$ChatsTableAnnotationComposer,
          $$ChatsTableCreateCompanionBuilder,
          $$ChatsTableUpdateCompanionBuilder,
          (Chat, BaseReferences<_$AppDatabase, $ChatsTable, Chat>),
          Chat,
          PrefetchHooks Function()
        > {
  $$ChatsTableTableManager(_$AppDatabase db, $ChatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> familyId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> createdByMembershipId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatsCompanion(
                id: id,
                familyId: familyId,
                title: title,
                emoji: emoji,
                photoPath: photoPath,
                kind: kind,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String familyId,
                required String title,
                Value<String> emoji = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required String kind,
                required String createdByMembershipId,
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatsCompanion.insert(
                id: id,
                familyId: familyId,
                title: title,
                emoji: emoji,
                photoPath: photoPath,
                kind: kind,
                createdByMembershipId: createdByMembershipId,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatsTable, Chat>(table),
                  BaseReferences<_$AppDatabase, $ChatsTable, Chat>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatsTable,
      Chat,
      $$ChatsTableFilterComposer,
      $$ChatsTableOrderingComposer,
      $$ChatsTableAnnotationComposer,
      $$ChatsTableCreateCompanionBuilder,
      $$ChatsTableUpdateCompanionBuilder,
      (Chat, BaseReferences<_$AppDatabase, $ChatsTable, Chat>),
      Chat,
      PrefetchHooks Function()
    >;
typedef $$ChatMembersTableCreateCompanionBuilder =
    ChatMembersCompanion Function({
      required String chatId,
      required String personId,
      required DateTime joinedAt,
      Value<DateTime?> leftAt,
      Value<int> rowid,
    });
typedef $$ChatMembersTableUpdateCompanionBuilder =
    ChatMembersCompanion Function({
      Value<String> chatId,
      Value<String> personId,
      Value<DateTime> joinedAt,
      Value<DateTime?> leftAt,
      Value<int> rowid,
    });

class $$ChatMembersTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMembersTable> {
  $$ChatMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMembersTable> {
  $$ChatMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMembersTable> {
  $$ChatMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get leftAt =>
      $composableBuilder(column: $table.leftAt, builder: (column) => column);
}

class $$ChatMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMembersTable,
          ChatMember,
          $$ChatMembersTableFilterComposer,
          $$ChatMembersTableOrderingComposer,
          $$ChatMembersTableAnnotationComposer,
          $$ChatMembersTableCreateCompanionBuilder,
          $$ChatMembersTableUpdateCompanionBuilder,
          (
            ChatMember,
            BaseReferences<_$AppDatabase, $ChatMembersTable, ChatMember>,
          ),
          ChatMember,
          PrefetchHooks Function()
        > {
  $$ChatMembersTableTableManager(_$AppDatabase db, $ChatMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chatId = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<DateTime> joinedAt = const Value.absent(),
                Value<DateTime?> leftAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMembersCompanion(
                chatId: chatId,
                personId: personId,
                joinedAt: joinedAt,
                leftAt: leftAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chatId,
                required String personId,
                required DateTime joinedAt,
                Value<DateTime?> leftAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMembersCompanion.insert(
                chatId: chatId,
                personId: personId,
                joinedAt: joinedAt,
                leftAt: leftAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatMembersTable, ChatMember>(table),
                  BaseReferences<_$AppDatabase, $ChatMembersTable, ChatMember>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMembersTable,
      ChatMember,
      $$ChatMembersTableFilterComposer,
      $$ChatMembersTableOrderingComposer,
      $$ChatMembersTableAnnotationComposer,
      $$ChatMembersTableCreateCompanionBuilder,
      $$ChatMembersTableUpdateCompanionBuilder,
      (
        ChatMember,
        BaseReferences<_$AppDatabase, $ChatMembersTable, ChatMember>,
      ),
      ChatMember,
      PrefetchHooks Function()
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      required String id,
      required String chatId,
      required String authorMembershipId,
      required String body,
      Value<String?> mediaId,
      Value<String?> replyToId,
      Value<String?> audioPath,
      Value<int?> audioSeconds,
      Value<String?> filePath,
      Value<String?> fileName,
      required DateTime createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> authorMembershipId,
      Value<String> body,
      Value<String?> mediaId,
      Value<String?> replyToId,
      Value<String?> audioPath,
      Value<int?> audioSeconds,
      Value<String?> filePath,
      Value<String?> fileName,
      Value<DateTime> createdAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyToId => $composableBuilder(
    column: $table.replyToId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyToId => $composableBuilder(
    column: $table.replyToId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<String> get authorMembershipId => $composableBuilder(
    column: $table.authorMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get replyToId =>
      $composableBuilder(column: $table.replyToId, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<int> get audioSeconds => $composableBuilder(
    column: $table.audioSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          ChatMessage,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (
            ChatMessage,
            BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
          ),
          ChatMessage,
          PrefetchHooks Function()
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> authorMembershipId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<String?> replyToId = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<int?> audioSeconds = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion(
                id: id,
                chatId: chatId,
                authorMembershipId: authorMembershipId,
                body: body,
                mediaId: mediaId,
                replyToId: replyToId,
                audioPath: audioPath,
                audioSeconds: audioSeconds,
                filePath: filePath,
                fileName: fileName,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String authorMembershipId,
                required String body,
                Value<String?> mediaId = const Value.absent(),
                Value<String?> replyToId = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<int?> audioSeconds = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> fileName = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion.insert(
                id: id,
                chatId: chatId,
                authorMembershipId: authorMembershipId,
                body: body,
                mediaId: mediaId,
                replyToId: replyToId,
                audioPath: audioPath,
                audioSeconds: audioSeconds,
                filePath: filePath,
                fileName: fileName,
                createdAt: createdAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatMessagesTable, ChatMessage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChatMessagesTable,
                    ChatMessage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      ChatMessage,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (
        ChatMessage,
        BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
      ),
      ChatMessage,
      PrefetchHooks Function()
    >;
typedef $$ChatReactionsTableCreateCompanionBuilder =
    ChatReactionsCompanion Function({
      required String messageId,
      required String membershipId,
      required String kind,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ChatReactionsTableUpdateCompanionBuilder =
    ChatReactionsCompanion Function({
      Value<String> messageId,
      Value<String> membershipId,
      Value<String> kind,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ChatReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatReactionsTable> {
  $$ChatReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatReactionsTable> {
  $$ChatReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatReactionsTable> {
  $$ChatReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChatReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatReactionsTable,
          ChatReaction,
          $$ChatReactionsTableFilterComposer,
          $$ChatReactionsTableOrderingComposer,
          $$ChatReactionsTableAnnotationComposer,
          $$ChatReactionsTableCreateCompanionBuilder,
          $$ChatReactionsTableUpdateCompanionBuilder,
          (
            ChatReaction,
            BaseReferences<_$AppDatabase, $ChatReactionsTable, ChatReaction>,
          ),
          ChatReaction,
          PrefetchHooks Function()
        > {
  $$ChatReactionsTableTableManager(_$AppDatabase db, $ChatReactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatReactionsCompanion(
                messageId: messageId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String membershipId,
                required String kind,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ChatReactionsCompanion.insert(
                messageId: messageId,
                membershipId: membershipId,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatReactionsTable, ChatReaction>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChatReactionsTable,
                    ChatReaction
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatReactionsTable,
      ChatReaction,
      $$ChatReactionsTableFilterComposer,
      $$ChatReactionsTableOrderingComposer,
      $$ChatReactionsTableAnnotationComposer,
      $$ChatReactionsTableCreateCompanionBuilder,
      $$ChatReactionsTableUpdateCompanionBuilder,
      (
        ChatReaction,
        BaseReferences<_$AppDatabase, $ChatReactionsTable, ChatReaction>,
      ),
      ChatReaction,
      PrefetchHooks Function()
    >;
typedef $$PersonSettingsTableCreateCompanionBuilder =
    PersonSettingsCompanion Function({
      required String personId,
      required String name,
      required String content,
      Value<int> rowid,
    });
typedef $$PersonSettingsTableUpdateCompanionBuilder =
    PersonSettingsCompanion Function({
      Value<String> personId,
      Value<String> name,
      Value<String> content,
      Value<int> rowid,
    });

class $$PersonSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonSettingsTable> {
  $$PersonSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonSettingsTable> {
  $$PersonSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get personId => $composableBuilder(
    column: $table.personId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonSettingsTable> {
  $$PersonSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$PersonSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonSettingsTable,
          PersonSetting,
          $$PersonSettingsTableFilterComposer,
          $$PersonSettingsTableOrderingComposer,
          $$PersonSettingsTableAnnotationComposer,
          $$PersonSettingsTableCreateCompanionBuilder,
          $$PersonSettingsTableUpdateCompanionBuilder,
          (
            PersonSetting,
            BaseReferences<_$AppDatabase, $PersonSettingsTable, PersonSetting>,
          ),
          PersonSetting,
          PrefetchHooks Function()
        > {
  $$PersonSettingsTableTableManager(
    _$AppDatabase db,
    $PersonSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> personId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonSettingsCompanion(
                personId: personId,
                name: name,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personId,
                required String name,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => PersonSettingsCompanion.insert(
                personId: personId,
                name: name,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonSettingsTable, PersonSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonSettingsTable,
                    PersonSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonSettingsTable,
      PersonSetting,
      $$PersonSettingsTableFilterComposer,
      $$PersonSettingsTableOrderingComposer,
      $$PersonSettingsTableAnnotationComposer,
      $$PersonSettingsTableCreateCompanionBuilder,
      $$PersonSettingsTableUpdateCompanionBuilder,
      (
        PersonSetting,
        BaseReferences<_$AppDatabase, $PersonSettingsTable, PersonSetting>,
      ),
      PersonSetting,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String content,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> content,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, content: content, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PersonFactsTableTableManager get personFacts =>
      $$PersonFactsTableTableManager(_db, _db.personFacts);
  $$PersonLocationsTableTableManager get personLocations =>
      $$PersonLocationsTableTableManager(_db, _db.personLocations);
  $$CommentReactionsTableTableManager get commentReactions =>
      $$CommentReactionsTableTableManager(_db, _db.commentReactions);
  $$StickersTableTableManager get stickers =>
      $$StickersTableTableManager(_db, _db.stickers);
  $$WallSharesTableTableManager get wallShares =>
      $$WallSharesTableTableManager(_db, _db.wallShares);
  $$EventDateOptionsTableTableManager get eventDateOptions =>
      $$EventDateOptionsTableTableManager(_db, _db.eventDateOptions);
  $$EventDateVotesTableTableManager get eventDateVotes =>
      $$EventDateVotesTableTableManager(_db, _db.eventDateVotes);
  $$FamiliesTableTableManager get families =>
      $$FamiliesTableTableManager(_db, _db.families);
  $$PersonsTableTableManager get persons =>
      $$PersonsTableTableManager(_db, _db.persons);
  $$PrivateDetailsTableTableManager get privateDetails =>
      $$PrivateDetailsTableTableManager(_db, _db.privateDetails);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$MembershipsTableTableManager get memberships =>
      $$MembershipsTableTableManager(_db, _db.memberships);
  $$GuardianshipsTableTableManager get guardianships =>
      $$GuardianshipsTableTableManager(_db, _db.guardianships);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$PostsTableTableManager get posts =>
      $$PostsTableTableManager(_db, _db.posts);
  $$MediaFilesTableTableManager get mediaFiles =>
      $$MediaFilesTableTableManager(_db, _db.mediaFiles);
  $$PostMediaTableTableManager get postMedia =>
      $$PostMediaTableTableManager(_db, _db.postMedia);
  $$FileLocationsTableTableManager get fileLocations =>
      $$FileLocationsTableTableManager(_db, _db.fileLocations);
  $$AlbumsTableTableManager get albums =>
      $$AlbumsTableTableManager(_db, _db.albums);
  $$AlbumMediaTableTableManager get albumMedia =>
      $$AlbumMediaTableTableManager(_db, _db.albumMedia);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$CommentsTableTableManager get comments =>
      $$CommentsTableTableManager(_db, _db.comments);
  $$ReactionsTableTableManager get reactions =>
      $$ReactionsTableTableManager(_db, _db.reactions);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$AttendancesTableTableManager get attendances =>
      $$AttendancesTableTableManager(_db, _db.attendances);
  $$AuditEntriesTableTableManager get auditEntries =>
      $$AuditEntriesTableTableManager(_db, _db.auditEntries);
  $$NodesTableTableManager get nodes =>
      $$NodesTableTableManager(_db, _db.nodes);
  $$FamilyListsTableTableManager get familyLists =>
      $$FamilyListsTableTableManager(_db, _db.familyLists);
  $$ListItemsTableTableManager get listItems =>
      $$ListItemsTableTableManager(_db, _db.listItems);
  $$CapsulesTableTableManager get capsules =>
      $$CapsulesTableTableManager(_db, _db.capsules);
  $$CapsuleRecipientsTableTableManager get capsuleRecipients =>
      $$CapsuleRecipientsTableTableManager(_db, _db.capsuleRecipients);
  $$CapsuleMediaTableTableManager get capsuleMedia =>
      $$CapsuleMediaTableTableManager(_db, _db.capsuleMedia);
  $$ReactionKindsTableTableManager get reactionKinds =>
      $$ReactionKindsTableTableManager(_db, _db.reactionKinds);
  $$WeeklyQuestionsTableTableManager get weeklyQuestions =>
      $$WeeklyQuestionsTableTableManager(_db, _db.weeklyQuestions);
  $$QuestionAnswersTableTableManager get questionAnswers =>
      $$QuestionAnswersTableTableManager(_db, _db.questionAnswers);
  $$SecretSantasTableTableManager get secretSantas =>
      $$SecretSantasTableTableManager(_db, _db.secretSantas);
  $$SantaParticipantsTableTableManager get santaParticipants =>
      $$SantaParticipantsTableTableManager(_db, _db.santaParticipants);
  $$SantaExclusionsTableTableManager get santaExclusions =>
      $$SantaExclusionsTableTableManager(_db, _db.santaExclusions);
  $$SantaAssignmentsTableTableManager get santaAssignments =>
      $$SantaAssignmentsTableTableManager(_db, _db.santaAssignments);
  $$VoiceStoriesTableTableManager get voiceStories =>
      $$VoiceStoriesTableTableManager(_db, _db.voiceStories);
  $$RelationshipsTableTableManager get relationships =>
      $$RelationshipsTableTableManager(_db, _db.relationships);
  $$ChatsTableTableManager get chats =>
      $$ChatsTableTableManager(_db, _db.chats);
  $$ChatMembersTableTableManager get chatMembers =>
      $$ChatMembersTableTableManager(_db, _db.chatMembers);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$ChatReactionsTableTableManager get chatReactions =>
      $$ChatReactionsTableTableManager(_db, _db.chatReactions);
  $$PersonSettingsTableTableManager get personSettings =>
      $$PersonSettingsTableTableManager(_db, _db.personSettings);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
