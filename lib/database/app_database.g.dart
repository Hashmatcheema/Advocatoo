// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CourtsTable extends Courts with TableInfo<$CourtsTable, Court> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _hierarchyMeta = const VerificationMeta(
    'hierarchy',
  );
  @override
  late final GeneratedColumn<String> hierarchy = GeneratedColumn<String>(
    'hierarchy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, hierarchy, city];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Court> instance, {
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
    if (data.containsKey('hierarchy')) {
      context.handle(
        _hierarchyMeta,
        hierarchy.isAcceptableOrUnknown(data['hierarchy']!, _hierarchyMeta),
      );
    } else if (isInserting) {
      context.missing(_hierarchyMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Court map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Court(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      hierarchy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hierarchy'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
    );
  }

  @override
  $CourtsTable createAlias(String alias) {
    return $CourtsTable(attachedDatabase, alias);
  }
}

class Court extends DataClass implements Insertable<Court> {
  final int id;
  final String name;
  final String hierarchy;
  final String? city;
  const Court({
    required this.id,
    required this.name,
    required this.hierarchy,
    this.city,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['hierarchy'] = Variable<String>(hierarchy);
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    return map;
  }

  CourtsCompanion toCompanion(bool nullToAbsent) {
    return CourtsCompanion(
      id: Value(id),
      name: Value(name),
      hierarchy: Value(hierarchy),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
    );
  }

  factory Court.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Court(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      hierarchy: serializer.fromJson<String>(json['hierarchy']),
      city: serializer.fromJson<String?>(json['city']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'hierarchy': serializer.toJson<String>(hierarchy),
      'city': serializer.toJson<String?>(city),
    };
  }

  Court copyWith({
    int? id,
    String? name,
    String? hierarchy,
    Value<String?> city = const Value.absent(),
  }) => Court(
    id: id ?? this.id,
    name: name ?? this.name,
    hierarchy: hierarchy ?? this.hierarchy,
    city: city.present ? city.value : this.city,
  );
  Court copyWithCompanion(CourtsCompanion data) {
    return Court(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      hierarchy: data.hierarchy.present ? data.hierarchy.value : this.hierarchy,
      city: data.city.present ? data.city.value : this.city,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Court(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('hierarchy: $hierarchy, ')
          ..write('city: $city')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, hierarchy, city);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Court &&
          other.id == this.id &&
          other.name == this.name &&
          other.hierarchy == this.hierarchy &&
          other.city == this.city);
}

class CourtsCompanion extends UpdateCompanion<Court> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> hierarchy;
  final Value<String?> city;
  const CourtsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.hierarchy = const Value.absent(),
    this.city = const Value.absent(),
  });
  CourtsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String hierarchy,
    this.city = const Value.absent(),
  }) : name = Value(name),
       hierarchy = Value(hierarchy);
  static Insertable<Court> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? hierarchy,
    Expression<String>? city,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (hierarchy != null) 'hierarchy': hierarchy,
      if (city != null) 'city': city,
    });
  }

  CourtsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? hierarchy,
    Value<String?>? city,
  }) {
    return CourtsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      hierarchy: hierarchy ?? this.hierarchy,
      city: city ?? this.city,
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
    if (hierarchy.present) {
      map['hierarchy'] = Variable<String>(hierarchy.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourtsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('hierarchy: $hierarchy, ')
          ..write('city: $city')
          ..write(')'))
        .toString();
  }
}

class $CasesTable extends Cases with TableInfo<$CasesTable, Case> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _caseTypeMeta = const VerificationMeta(
    'caseType',
  );
  @override
  late final GeneratedColumn<String> caseType = GeneratedColumn<String>(
    'case_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Active'),
  );
  static const VerificationMeta _registrationNumberMeta =
      const VerificationMeta('registrationNumber');
  @override
  late final GeneratedColumn<String> registrationNumber =
      GeneratedColumn<String>(
        'registration_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dateFiledMeta = const VerificationMeta(
    'dateFiled',
  );
  @override
  late final GeneratedColumn<String> dateFiled = GeneratedColumn<String>(
    'date_filed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtIdMeta = const VerificationMeta(
    'courtId',
  );
  @override
  late final GeneratedColumn<int> courtId = GeneratedColumn<int>(
    'court_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES courts (id)',
    ),
  );
  static const VerificationMeta _benchMeta = const VerificationMeta('bench');
  @override
  late final GeneratedColumn<String> bench = GeneratedColumn<String>(
    'bench',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtroomNumberMeta = const VerificationMeta(
    'courtroomNumber',
  );
  @override
  late final GeneratedColumn<String> courtroomNumber = GeneratedColumn<String>(
    'courtroom_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientNameMeta = const VerificationMeta(
    'clientName',
  );
  @override
  late final GeneratedColumn<String> clientName = GeneratedColumn<String>(
    'client_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientPhoneMeta = const VerificationMeta(
    'clientPhone',
  );
  @override
  late final GeneratedColumn<String> clientPhone = GeneratedColumn<String>(
    'client_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientCnicMeta = const VerificationMeta(
    'clientCnic',
  );
  @override
  late final GeneratedColumn<String> clientCnic = GeneratedColumn<String>(
    'client_cnic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientAddressMeta = const VerificationMeta(
    'clientAddress',
  );
  @override
  late final GeneratedColumn<String> clientAddress = GeneratedColumn<String>(
    'client_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oppositePartyMeta = const VerificationMeta(
    'oppositeParty',
  );
  @override
  late final GeneratedColumn<String> oppositeParty = GeneratedColumn<String>(
    'opposite_party',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oppositeCounselMeta = const VerificationMeta(
    'oppositeCounsel',
  );
  @override
  late final GeneratedColumn<String> oppositeCounsel = GeneratedColumn<String>(
    'opposite_counsel',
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
  static const VerificationMeta _feeAgreedMeta = const VerificationMeta(
    'feeAgreed',
  );
  @override
  late final GeneratedColumn<double> feeAgreed = GeneratedColumn<double>(
    'fee_agreed',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    caseType,
    status,
    registrationNumber,
    dateFiled,
    courtId,
    bench,
    courtroomNumber,
    clientName,
    clientPhone,
    clientCnic,
    clientAddress,
    oppositeParty,
    oppositeCounsel,
    notes,
    feeAgreed,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Case> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('case_type')) {
      context.handle(
        _caseTypeMeta,
        caseType.isAcceptableOrUnknown(data['case_type']!, _caseTypeMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('registration_number')) {
      context.handle(
        _registrationNumberMeta,
        registrationNumber.isAcceptableOrUnknown(
          data['registration_number']!,
          _registrationNumberMeta,
        ),
      );
    }
    if (data.containsKey('date_filed')) {
      context.handle(
        _dateFiledMeta,
        dateFiled.isAcceptableOrUnknown(data['date_filed']!, _dateFiledMeta),
      );
    }
    if (data.containsKey('court_id')) {
      context.handle(
        _courtIdMeta,
        courtId.isAcceptableOrUnknown(data['court_id']!, _courtIdMeta),
      );
    }
    if (data.containsKey('bench')) {
      context.handle(
        _benchMeta,
        bench.isAcceptableOrUnknown(data['bench']!, _benchMeta),
      );
    }
    if (data.containsKey('courtroom_number')) {
      context.handle(
        _courtroomNumberMeta,
        courtroomNumber.isAcceptableOrUnknown(
          data['courtroom_number']!,
          _courtroomNumberMeta,
        ),
      );
    }
    if (data.containsKey('client_name')) {
      context.handle(
        _clientNameMeta,
        clientName.isAcceptableOrUnknown(data['client_name']!, _clientNameMeta),
      );
    }
    if (data.containsKey('client_phone')) {
      context.handle(
        _clientPhoneMeta,
        clientPhone.isAcceptableOrUnknown(
          data['client_phone']!,
          _clientPhoneMeta,
        ),
      );
    }
    if (data.containsKey('client_cnic')) {
      context.handle(
        _clientCnicMeta,
        clientCnic.isAcceptableOrUnknown(data['client_cnic']!, _clientCnicMeta),
      );
    }
    if (data.containsKey('client_address')) {
      context.handle(
        _clientAddressMeta,
        clientAddress.isAcceptableOrUnknown(
          data['client_address']!,
          _clientAddressMeta,
        ),
      );
    }
    if (data.containsKey('opposite_party')) {
      context.handle(
        _oppositePartyMeta,
        oppositeParty.isAcceptableOrUnknown(
          data['opposite_party']!,
          _oppositePartyMeta,
        ),
      );
    }
    if (data.containsKey('opposite_counsel')) {
      context.handle(
        _oppositeCounselMeta,
        oppositeCounsel.isAcceptableOrUnknown(
          data['opposite_counsel']!,
          _oppositeCounselMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('fee_agreed')) {
      context.handle(
        _feeAgreedMeta,
        feeAgreed.isAcceptableOrUnknown(data['fee_agreed']!, _feeAgreedMeta),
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
  Case map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Case(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      caseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_type'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      registrationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registration_number'],
      ),
      dateFiled: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_filed'],
      ),
      courtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}court_id'],
      ),
      bench: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bench'],
      ),
      courtroomNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}courtroom_number'],
      ),
      clientName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_name'],
      ),
      clientPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_phone'],
      ),
      clientCnic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_cnic'],
      ),
      clientAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_address'],
      ),
      oppositeParty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opposite_party'],
      ),
      oppositeCounsel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opposite_counsel'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      feeAgreed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee_agreed'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CasesTable createAlias(String alias) {
    return $CasesTable(attachedDatabase, alias);
  }
}

class Case extends DataClass implements Insertable<Case> {
  final int id;
  final String title;
  final String? caseType;
  final String status;
  final String? registrationNumber;
  final String? dateFiled;
  final int? courtId;
  final String? bench;
  final String? courtroomNumber;
  final String? clientName;
  final String? clientPhone;
  final String? clientCnic;
  final String? clientAddress;
  final String? oppositeParty;
  final String? oppositeCounsel;
  final String? notes;
  final double? feeAgreed;
  final String createdAt;
  final String updatedAt;
  const Case({
    required this.id,
    required this.title,
    this.caseType,
    required this.status,
    this.registrationNumber,
    this.dateFiled,
    this.courtId,
    this.bench,
    this.courtroomNumber,
    this.clientName,
    this.clientPhone,
    this.clientCnic,
    this.clientAddress,
    this.oppositeParty,
    this.oppositeCounsel,
    this.notes,
    this.feeAgreed,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || caseType != null) {
      map['case_type'] = Variable<String>(caseType);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || registrationNumber != null) {
      map['registration_number'] = Variable<String>(registrationNumber);
    }
    if (!nullToAbsent || dateFiled != null) {
      map['date_filed'] = Variable<String>(dateFiled);
    }
    if (!nullToAbsent || courtId != null) {
      map['court_id'] = Variable<int>(courtId);
    }
    if (!nullToAbsent || bench != null) {
      map['bench'] = Variable<String>(bench);
    }
    if (!nullToAbsent || courtroomNumber != null) {
      map['courtroom_number'] = Variable<String>(courtroomNumber);
    }
    if (!nullToAbsent || clientName != null) {
      map['client_name'] = Variable<String>(clientName);
    }
    if (!nullToAbsent || clientPhone != null) {
      map['client_phone'] = Variable<String>(clientPhone);
    }
    if (!nullToAbsent || clientCnic != null) {
      map['client_cnic'] = Variable<String>(clientCnic);
    }
    if (!nullToAbsent || clientAddress != null) {
      map['client_address'] = Variable<String>(clientAddress);
    }
    if (!nullToAbsent || oppositeParty != null) {
      map['opposite_party'] = Variable<String>(oppositeParty);
    }
    if (!nullToAbsent || oppositeCounsel != null) {
      map['opposite_counsel'] = Variable<String>(oppositeCounsel);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || feeAgreed != null) {
      map['fee_agreed'] = Variable<double>(feeAgreed);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CasesCompanion toCompanion(bool nullToAbsent) {
    return CasesCompanion(
      id: Value(id),
      title: Value(title),
      caseType: caseType == null && nullToAbsent
          ? const Value.absent()
          : Value(caseType),
      status: Value(status),
      registrationNumber: registrationNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(registrationNumber),
      dateFiled: dateFiled == null && nullToAbsent
          ? const Value.absent()
          : Value(dateFiled),
      courtId: courtId == null && nullToAbsent
          ? const Value.absent()
          : Value(courtId),
      bench: bench == null && nullToAbsent
          ? const Value.absent()
          : Value(bench),
      courtroomNumber: courtroomNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(courtroomNumber),
      clientName: clientName == null && nullToAbsent
          ? const Value.absent()
          : Value(clientName),
      clientPhone: clientPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(clientPhone),
      clientCnic: clientCnic == null && nullToAbsent
          ? const Value.absent()
          : Value(clientCnic),
      clientAddress: clientAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(clientAddress),
      oppositeParty: oppositeParty == null && nullToAbsent
          ? const Value.absent()
          : Value(oppositeParty),
      oppositeCounsel: oppositeCounsel == null && nullToAbsent
          ? const Value.absent()
          : Value(oppositeCounsel),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      feeAgreed: feeAgreed == null && nullToAbsent
          ? const Value.absent()
          : Value(feeAgreed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Case.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Case(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      caseType: serializer.fromJson<String?>(json['caseType']),
      status: serializer.fromJson<String>(json['status']),
      registrationNumber: serializer.fromJson<String?>(
        json['registrationNumber'],
      ),
      dateFiled: serializer.fromJson<String?>(json['dateFiled']),
      courtId: serializer.fromJson<int?>(json['courtId']),
      bench: serializer.fromJson<String?>(json['bench']),
      courtroomNumber: serializer.fromJson<String?>(json['courtroomNumber']),
      clientName: serializer.fromJson<String?>(json['clientName']),
      clientPhone: serializer.fromJson<String?>(json['clientPhone']),
      clientCnic: serializer.fromJson<String?>(json['clientCnic']),
      clientAddress: serializer.fromJson<String?>(json['clientAddress']),
      oppositeParty: serializer.fromJson<String?>(json['oppositeParty']),
      oppositeCounsel: serializer.fromJson<String?>(json['oppositeCounsel']),
      notes: serializer.fromJson<String?>(json['notes']),
      feeAgreed: serializer.fromJson<double?>(json['feeAgreed']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'caseType': serializer.toJson<String?>(caseType),
      'status': serializer.toJson<String>(status),
      'registrationNumber': serializer.toJson<String?>(registrationNumber),
      'dateFiled': serializer.toJson<String?>(dateFiled),
      'courtId': serializer.toJson<int?>(courtId),
      'bench': serializer.toJson<String?>(bench),
      'courtroomNumber': serializer.toJson<String?>(courtroomNumber),
      'clientName': serializer.toJson<String?>(clientName),
      'clientPhone': serializer.toJson<String?>(clientPhone),
      'clientCnic': serializer.toJson<String?>(clientCnic),
      'clientAddress': serializer.toJson<String?>(clientAddress),
      'oppositeParty': serializer.toJson<String?>(oppositeParty),
      'oppositeCounsel': serializer.toJson<String?>(oppositeCounsel),
      'notes': serializer.toJson<String?>(notes),
      'feeAgreed': serializer.toJson<double?>(feeAgreed),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Case copyWith({
    int? id,
    String? title,
    Value<String?> caseType = const Value.absent(),
    String? status,
    Value<String?> registrationNumber = const Value.absent(),
    Value<String?> dateFiled = const Value.absent(),
    Value<int?> courtId = const Value.absent(),
    Value<String?> bench = const Value.absent(),
    Value<String?> courtroomNumber = const Value.absent(),
    Value<String?> clientName = const Value.absent(),
    Value<String?> clientPhone = const Value.absent(),
    Value<String?> clientCnic = const Value.absent(),
    Value<String?> clientAddress = const Value.absent(),
    Value<String?> oppositeParty = const Value.absent(),
    Value<String?> oppositeCounsel = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<double?> feeAgreed = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => Case(
    id: id ?? this.id,
    title: title ?? this.title,
    caseType: caseType.present ? caseType.value : this.caseType,
    status: status ?? this.status,
    registrationNumber: registrationNumber.present
        ? registrationNumber.value
        : this.registrationNumber,
    dateFiled: dateFiled.present ? dateFiled.value : this.dateFiled,
    courtId: courtId.present ? courtId.value : this.courtId,
    bench: bench.present ? bench.value : this.bench,
    courtroomNumber: courtroomNumber.present
        ? courtroomNumber.value
        : this.courtroomNumber,
    clientName: clientName.present ? clientName.value : this.clientName,
    clientPhone: clientPhone.present ? clientPhone.value : this.clientPhone,
    clientCnic: clientCnic.present ? clientCnic.value : this.clientCnic,
    clientAddress: clientAddress.present
        ? clientAddress.value
        : this.clientAddress,
    oppositeParty: oppositeParty.present
        ? oppositeParty.value
        : this.oppositeParty,
    oppositeCounsel: oppositeCounsel.present
        ? oppositeCounsel.value
        : this.oppositeCounsel,
    notes: notes.present ? notes.value : this.notes,
    feeAgreed: feeAgreed.present ? feeAgreed.value : this.feeAgreed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Case copyWithCompanion(CasesCompanion data) {
    return Case(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      caseType: data.caseType.present ? data.caseType.value : this.caseType,
      status: data.status.present ? data.status.value : this.status,
      registrationNumber: data.registrationNumber.present
          ? data.registrationNumber.value
          : this.registrationNumber,
      dateFiled: data.dateFiled.present ? data.dateFiled.value : this.dateFiled,
      courtId: data.courtId.present ? data.courtId.value : this.courtId,
      bench: data.bench.present ? data.bench.value : this.bench,
      courtroomNumber: data.courtroomNumber.present
          ? data.courtroomNumber.value
          : this.courtroomNumber,
      clientName: data.clientName.present
          ? data.clientName.value
          : this.clientName,
      clientPhone: data.clientPhone.present
          ? data.clientPhone.value
          : this.clientPhone,
      clientCnic: data.clientCnic.present
          ? data.clientCnic.value
          : this.clientCnic,
      clientAddress: data.clientAddress.present
          ? data.clientAddress.value
          : this.clientAddress,
      oppositeParty: data.oppositeParty.present
          ? data.oppositeParty.value
          : this.oppositeParty,
      oppositeCounsel: data.oppositeCounsel.present
          ? data.oppositeCounsel.value
          : this.oppositeCounsel,
      notes: data.notes.present ? data.notes.value : this.notes,
      feeAgreed: data.feeAgreed.present ? data.feeAgreed.value : this.feeAgreed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Case(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('caseType: $caseType, ')
          ..write('status: $status, ')
          ..write('registrationNumber: $registrationNumber, ')
          ..write('dateFiled: $dateFiled, ')
          ..write('courtId: $courtId, ')
          ..write('bench: $bench, ')
          ..write('courtroomNumber: $courtroomNumber, ')
          ..write('clientName: $clientName, ')
          ..write('clientPhone: $clientPhone, ')
          ..write('clientCnic: $clientCnic, ')
          ..write('clientAddress: $clientAddress, ')
          ..write('oppositeParty: $oppositeParty, ')
          ..write('oppositeCounsel: $oppositeCounsel, ')
          ..write('notes: $notes, ')
          ..write('feeAgreed: $feeAgreed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    caseType,
    status,
    registrationNumber,
    dateFiled,
    courtId,
    bench,
    courtroomNumber,
    clientName,
    clientPhone,
    clientCnic,
    clientAddress,
    oppositeParty,
    oppositeCounsel,
    notes,
    feeAgreed,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Case &&
          other.id == this.id &&
          other.title == this.title &&
          other.caseType == this.caseType &&
          other.status == this.status &&
          other.registrationNumber == this.registrationNumber &&
          other.dateFiled == this.dateFiled &&
          other.courtId == this.courtId &&
          other.bench == this.bench &&
          other.courtroomNumber == this.courtroomNumber &&
          other.clientName == this.clientName &&
          other.clientPhone == this.clientPhone &&
          other.clientCnic == this.clientCnic &&
          other.clientAddress == this.clientAddress &&
          other.oppositeParty == this.oppositeParty &&
          other.oppositeCounsel == this.oppositeCounsel &&
          other.notes == this.notes &&
          other.feeAgreed == this.feeAgreed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CasesCompanion extends UpdateCompanion<Case> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> caseType;
  final Value<String> status;
  final Value<String?> registrationNumber;
  final Value<String?> dateFiled;
  final Value<int?> courtId;
  final Value<String?> bench;
  final Value<String?> courtroomNumber;
  final Value<String?> clientName;
  final Value<String?> clientPhone;
  final Value<String?> clientCnic;
  final Value<String?> clientAddress;
  final Value<String?> oppositeParty;
  final Value<String?> oppositeCounsel;
  final Value<String?> notes;
  final Value<double?> feeAgreed;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const CasesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.caseType = const Value.absent(),
    this.status = const Value.absent(),
    this.registrationNumber = const Value.absent(),
    this.dateFiled = const Value.absent(),
    this.courtId = const Value.absent(),
    this.bench = const Value.absent(),
    this.courtroomNumber = const Value.absent(),
    this.clientName = const Value.absent(),
    this.clientPhone = const Value.absent(),
    this.clientCnic = const Value.absent(),
    this.clientAddress = const Value.absent(),
    this.oppositeParty = const Value.absent(),
    this.oppositeCounsel = const Value.absent(),
    this.notes = const Value.absent(),
    this.feeAgreed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CasesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.caseType = const Value.absent(),
    this.status = const Value.absent(),
    this.registrationNumber = const Value.absent(),
    this.dateFiled = const Value.absent(),
    this.courtId = const Value.absent(),
    this.bench = const Value.absent(),
    this.courtroomNumber = const Value.absent(),
    this.clientName = const Value.absent(),
    this.clientPhone = const Value.absent(),
    this.clientCnic = const Value.absent(),
    this.clientAddress = const Value.absent(),
    this.oppositeParty = const Value.absent(),
    this.oppositeCounsel = const Value.absent(),
    this.notes = const Value.absent(),
    this.feeAgreed = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Case> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? caseType,
    Expression<String>? status,
    Expression<String>? registrationNumber,
    Expression<String>? dateFiled,
    Expression<int>? courtId,
    Expression<String>? bench,
    Expression<String>? courtroomNumber,
    Expression<String>? clientName,
    Expression<String>? clientPhone,
    Expression<String>? clientCnic,
    Expression<String>? clientAddress,
    Expression<String>? oppositeParty,
    Expression<String>? oppositeCounsel,
    Expression<String>? notes,
    Expression<double>? feeAgreed,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (caseType != null) 'case_type': caseType,
      if (status != null) 'status': status,
      if (registrationNumber != null) 'registration_number': registrationNumber,
      if (dateFiled != null) 'date_filed': dateFiled,
      if (courtId != null) 'court_id': courtId,
      if (bench != null) 'bench': bench,
      if (courtroomNumber != null) 'courtroom_number': courtroomNumber,
      if (clientName != null) 'client_name': clientName,
      if (clientPhone != null) 'client_phone': clientPhone,
      if (clientCnic != null) 'client_cnic': clientCnic,
      if (clientAddress != null) 'client_address': clientAddress,
      if (oppositeParty != null) 'opposite_party': oppositeParty,
      if (oppositeCounsel != null) 'opposite_counsel': oppositeCounsel,
      if (notes != null) 'notes': notes,
      if (feeAgreed != null) 'fee_agreed': feeAgreed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CasesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? caseType,
    Value<String>? status,
    Value<String?>? registrationNumber,
    Value<String?>? dateFiled,
    Value<int?>? courtId,
    Value<String?>? bench,
    Value<String?>? courtroomNumber,
    Value<String?>? clientName,
    Value<String?>? clientPhone,
    Value<String?>? clientCnic,
    Value<String?>? clientAddress,
    Value<String?>? oppositeParty,
    Value<String?>? oppositeCounsel,
    Value<String?>? notes,
    Value<double?>? feeAgreed,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return CasesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      caseType: caseType ?? this.caseType,
      status: status ?? this.status,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      dateFiled: dateFiled ?? this.dateFiled,
      courtId: courtId ?? this.courtId,
      bench: bench ?? this.bench,
      courtroomNumber: courtroomNumber ?? this.courtroomNumber,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientCnic: clientCnic ?? this.clientCnic,
      clientAddress: clientAddress ?? this.clientAddress,
      oppositeParty: oppositeParty ?? this.oppositeParty,
      oppositeCounsel: oppositeCounsel ?? this.oppositeCounsel,
      notes: notes ?? this.notes,
      feeAgreed: feeAgreed ?? this.feeAgreed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (caseType.present) {
      map['case_type'] = Variable<String>(caseType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (registrationNumber.present) {
      map['registration_number'] = Variable<String>(registrationNumber.value);
    }
    if (dateFiled.present) {
      map['date_filed'] = Variable<String>(dateFiled.value);
    }
    if (courtId.present) {
      map['court_id'] = Variable<int>(courtId.value);
    }
    if (bench.present) {
      map['bench'] = Variable<String>(bench.value);
    }
    if (courtroomNumber.present) {
      map['courtroom_number'] = Variable<String>(courtroomNumber.value);
    }
    if (clientName.present) {
      map['client_name'] = Variable<String>(clientName.value);
    }
    if (clientPhone.present) {
      map['client_phone'] = Variable<String>(clientPhone.value);
    }
    if (clientCnic.present) {
      map['client_cnic'] = Variable<String>(clientCnic.value);
    }
    if (clientAddress.present) {
      map['client_address'] = Variable<String>(clientAddress.value);
    }
    if (oppositeParty.present) {
      map['opposite_party'] = Variable<String>(oppositeParty.value);
    }
    if (oppositeCounsel.present) {
      map['opposite_counsel'] = Variable<String>(oppositeCounsel.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (feeAgreed.present) {
      map['fee_agreed'] = Variable<double>(feeAgreed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CasesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('caseType: $caseType, ')
          ..write('status: $status, ')
          ..write('registrationNumber: $registrationNumber, ')
          ..write('dateFiled: $dateFiled, ')
          ..write('courtId: $courtId, ')
          ..write('bench: $bench, ')
          ..write('courtroomNumber: $courtroomNumber, ')
          ..write('clientName: $clientName, ')
          ..write('clientPhone: $clientPhone, ')
          ..write('clientCnic: $clientCnic, ')
          ..write('clientAddress: $clientAddress, ')
          ..write('oppositeParty: $oppositeParty, ')
          ..write('oppositeCounsel: $oppositeCounsel, ')
          ..write('notes: $notes, ')
          ..write('feeAgreed: $feeAgreed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HearingsTable extends Hearings with TableInfo<$HearingsTable, Hearing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HearingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _hearingDateMeta = const VerificationMeta(
    'hearingDate',
  );
  @override
  late final GeneratedColumn<String> hearingDate = GeneratedColumn<String>(
    'hearing_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hearingTimeMeta = const VerificationMeta(
    'hearingTime',
  );
  @override
  late final GeneratedColumn<String> hearingTime = GeneratedColumn<String>(
    'hearing_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caseId,
    hearingDate,
    hearingTime,
    purpose,
    outcome,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hearings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Hearing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('hearing_date')) {
      context.handle(
        _hearingDateMeta,
        hearingDate.isAcceptableOrUnknown(
          data['hearing_date']!,
          _hearingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hearingDateMeta);
    }
    if (data.containsKey('hearing_time')) {
      context.handle(
        _hearingTimeMeta,
        hearingTime.isAcceptableOrUnknown(
          data['hearing_time']!,
          _hearingTimeMeta,
        ),
      );
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Hearing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Hearing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      )!,
      hearingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hearing_date'],
      )!,
      hearingTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hearing_time'],
      ),
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $HearingsTable createAlias(String alias) {
    return $HearingsTable(attachedDatabase, alias);
  }
}

class Hearing extends DataClass implements Insertable<Hearing> {
  final int id;
  final int caseId;
  final String hearingDate;
  final String? hearingTime;
  final String? purpose;
  final String? outcome;
  final String? notes;
  const Hearing({
    required this.id,
    required this.caseId,
    required this.hearingDate,
    this.hearingTime,
    this.purpose,
    this.outcome,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['case_id'] = Variable<int>(caseId);
    map['hearing_date'] = Variable<String>(hearingDate);
    if (!nullToAbsent || hearingTime != null) {
      map['hearing_time'] = Variable<String>(hearingTime);
    }
    if (!nullToAbsent || purpose != null) {
      map['purpose'] = Variable<String>(purpose);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  HearingsCompanion toCompanion(bool nullToAbsent) {
    return HearingsCompanion(
      id: Value(id),
      caseId: Value(caseId),
      hearingDate: Value(hearingDate),
      hearingTime: hearingTime == null && nullToAbsent
          ? const Value.absent()
          : Value(hearingTime),
      purpose: purpose == null && nullToAbsent
          ? const Value.absent()
          : Value(purpose),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory Hearing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Hearing(
      id: serializer.fromJson<int>(json['id']),
      caseId: serializer.fromJson<int>(json['caseId']),
      hearingDate: serializer.fromJson<String>(json['hearingDate']),
      hearingTime: serializer.fromJson<String?>(json['hearingTime']),
      purpose: serializer.fromJson<String?>(json['purpose']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caseId': serializer.toJson<int>(caseId),
      'hearingDate': serializer.toJson<String>(hearingDate),
      'hearingTime': serializer.toJson<String?>(hearingTime),
      'purpose': serializer.toJson<String?>(purpose),
      'outcome': serializer.toJson<String?>(outcome),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Hearing copyWith({
    int? id,
    int? caseId,
    String? hearingDate,
    Value<String?> hearingTime = const Value.absent(),
    Value<String?> purpose = const Value.absent(),
    Value<String?> outcome = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => Hearing(
    id: id ?? this.id,
    caseId: caseId ?? this.caseId,
    hearingDate: hearingDate ?? this.hearingDate,
    hearingTime: hearingTime.present ? hearingTime.value : this.hearingTime,
    purpose: purpose.present ? purpose.value : this.purpose,
    outcome: outcome.present ? outcome.value : this.outcome,
    notes: notes.present ? notes.value : this.notes,
  );
  Hearing copyWithCompanion(HearingsCompanion data) {
    return Hearing(
      id: data.id.present ? data.id.value : this.id,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      hearingDate: data.hearingDate.present
          ? data.hearingDate.value
          : this.hearingDate,
      hearingTime: data.hearingTime.present
          ? data.hearingTime.value
          : this.hearingTime,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Hearing(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('hearingDate: $hearingDate, ')
          ..write('hearingTime: $hearingTime, ')
          ..write('purpose: $purpose, ')
          ..write('outcome: $outcome, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    caseId,
    hearingDate,
    hearingTime,
    purpose,
    outcome,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Hearing &&
          other.id == this.id &&
          other.caseId == this.caseId &&
          other.hearingDate == this.hearingDate &&
          other.hearingTime == this.hearingTime &&
          other.purpose == this.purpose &&
          other.outcome == this.outcome &&
          other.notes == this.notes);
}

class HearingsCompanion extends UpdateCompanion<Hearing> {
  final Value<int> id;
  final Value<int> caseId;
  final Value<String> hearingDate;
  final Value<String?> hearingTime;
  final Value<String?> purpose;
  final Value<String?> outcome;
  final Value<String?> notes;
  const HearingsCompanion({
    this.id = const Value.absent(),
    this.caseId = const Value.absent(),
    this.hearingDate = const Value.absent(),
    this.hearingTime = const Value.absent(),
    this.purpose = const Value.absent(),
    this.outcome = const Value.absent(),
    this.notes = const Value.absent(),
  });
  HearingsCompanion.insert({
    this.id = const Value.absent(),
    required int caseId,
    required String hearingDate,
    this.hearingTime = const Value.absent(),
    this.purpose = const Value.absent(),
    this.outcome = const Value.absent(),
    this.notes = const Value.absent(),
  }) : caseId = Value(caseId),
       hearingDate = Value(hearingDate);
  static Insertable<Hearing> custom({
    Expression<int>? id,
    Expression<int>? caseId,
    Expression<String>? hearingDate,
    Expression<String>? hearingTime,
    Expression<String>? purpose,
    Expression<String>? outcome,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caseId != null) 'case_id': caseId,
      if (hearingDate != null) 'hearing_date': hearingDate,
      if (hearingTime != null) 'hearing_time': hearingTime,
      if (purpose != null) 'purpose': purpose,
      if (outcome != null) 'outcome': outcome,
      if (notes != null) 'notes': notes,
    });
  }

  HearingsCompanion copyWith({
    Value<int>? id,
    Value<int>? caseId,
    Value<String>? hearingDate,
    Value<String?>? hearingTime,
    Value<String?>? purpose,
    Value<String?>? outcome,
    Value<String?>? notes,
  }) {
    return HearingsCompanion(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      hearingDate: hearingDate ?? this.hearingDate,
      hearingTime: hearingTime ?? this.hearingTime,
      purpose: purpose ?? this.purpose,
      outcome: outcome ?? this.outcome,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (hearingDate.present) {
      map['hearing_date'] = Variable<String>(hearingDate.value);
    }
    if (hearingTime.present) {
      map['hearing_time'] = Variable<String>(hearingTime.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HearingsCompanion(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('hearingDate: $hearingDate, ')
          ..write('hearingTime: $hearingTime, ')
          ..write('purpose: $purpose, ')
          ..write('outcome: $outcome, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $DocumentFoldersTable extends DocumentFolders
    with TableInfo<$DocumentFoldersTable, DocumentFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE CASCADE',
    ),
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
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, caseId, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DocumentFoldersTable createAlias(String alias) {
    return $DocumentFoldersTable(attachedDatabase, alias);
  }
}

class DocumentFolder extends DataClass implements Insertable<DocumentFolder> {
  final int id;
  final int caseId;
  final String name;
  final String createdAt;
  const DocumentFolder({
    required this.id,
    required this.caseId,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['case_id'] = Variable<int>(caseId);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  DocumentFoldersCompanion toCompanion(bool nullToAbsent) {
    return DocumentFoldersCompanion(
      id: Value(id),
      caseId: Value(caseId),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory DocumentFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentFolder(
      id: serializer.fromJson<int>(json['id']),
      caseId: serializer.fromJson<int>(json['caseId']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caseId': serializer.toJson<int>(caseId),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  DocumentFolder copyWith({
    int? id,
    int? caseId,
    String? name,
    String? createdAt,
  }) => DocumentFolder(
    id: id ?? this.id,
    caseId: caseId ?? this.caseId,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  DocumentFolder copyWithCompanion(DocumentFoldersCompanion data) {
    return DocumentFolder(
      id: data.id.present ? data.id.value : this.id,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentFolder(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, caseId, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentFolder &&
          other.id == this.id &&
          other.caseId == this.caseId &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class DocumentFoldersCompanion extends UpdateCompanion<DocumentFolder> {
  final Value<int> id;
  final Value<int> caseId;
  final Value<String> name;
  final Value<String> createdAt;
  const DocumentFoldersCompanion({
    this.id = const Value.absent(),
    this.caseId = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DocumentFoldersCompanion.insert({
    this.id = const Value.absent(),
    required int caseId,
    required String name,
    required String createdAt,
  }) : caseId = Value(caseId),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<DocumentFolder> custom({
    Expression<int>? id,
    Expression<int>? caseId,
    Expression<String>? name,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caseId != null) 'case_id': caseId,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DocumentFoldersCompanion copyWith({
    Value<int>? id,
    Value<int>? caseId,
    Value<String>? name,
    Value<String>? createdAt,
  }) {
    return DocumentFoldersCompanion(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentFoldersCompanion(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DocumentImagesTable extends DocumentImages
    with TableInfo<$DocumentImagesTable, DocumentImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES document_folders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<String> addedAt = GeneratedColumn<String>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folderId,
    filePath,
    sortOrder,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_folderIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $DocumentImagesTable createAlias(String alias) {
    return $DocumentImagesTable(attachedDatabase, alias);
  }
}

class DocumentImage extends DataClass implements Insertable<DocumentImage> {
  final int id;
  final int folderId;
  final String filePath;
  final int sortOrder;
  final String addedAt;
  const DocumentImage({
    required this.id,
    required this.folderId,
    required this.filePath,
    required this.sortOrder,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['folder_id'] = Variable<int>(folderId);
    map['file_path'] = Variable<String>(filePath);
    map['sort_order'] = Variable<int>(sortOrder);
    map['added_at'] = Variable<String>(addedAt);
    return map;
  }

  DocumentImagesCompanion toCompanion(bool nullToAbsent) {
    return DocumentImagesCompanion(
      id: Value(id),
      folderId: Value(folderId),
      filePath: Value(filePath),
      sortOrder: Value(sortOrder),
      addedAt: Value(addedAt),
    );
  }

  factory DocumentImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentImage(
      id: serializer.fromJson<int>(json['id']),
      folderId: serializer.fromJson<int>(json['folderId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      addedAt: serializer.fromJson<String>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'folderId': serializer.toJson<int>(folderId),
      'filePath': serializer.toJson<String>(filePath),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'addedAt': serializer.toJson<String>(addedAt),
    };
  }

  DocumentImage copyWith({
    int? id,
    int? folderId,
    String? filePath,
    int? sortOrder,
    String? addedAt,
  }) => DocumentImage(
    id: id ?? this.id,
    folderId: folderId ?? this.folderId,
    filePath: filePath ?? this.filePath,
    sortOrder: sortOrder ?? this.sortOrder,
    addedAt: addedAt ?? this.addedAt,
  );
  DocumentImage copyWithCompanion(DocumentImagesCompanion data) {
    return DocumentImage(
      id: data.id.present ? data.id.value : this.id,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentImage(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('filePath: $filePath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, folderId, filePath, sortOrder, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentImage &&
          other.id == this.id &&
          other.folderId == this.folderId &&
          other.filePath == this.filePath &&
          other.sortOrder == this.sortOrder &&
          other.addedAt == this.addedAt);
}

class DocumentImagesCompanion extends UpdateCompanion<DocumentImage> {
  final Value<int> id;
  final Value<int> folderId;
  final Value<String> filePath;
  final Value<int> sortOrder;
  final Value<String> addedAt;
  const DocumentImagesCompanion({
    this.id = const Value.absent(),
    this.folderId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  DocumentImagesCompanion.insert({
    this.id = const Value.absent(),
    required int folderId,
    required String filePath,
    this.sortOrder = const Value.absent(),
    required String addedAt,
  }) : folderId = Value(folderId),
       filePath = Value(filePath),
       addedAt = Value(addedAt);
  static Insertable<DocumentImage> custom({
    Expression<int>? id,
    Expression<int>? folderId,
    Expression<String>? filePath,
    Expression<int>? sortOrder,
    Expression<String>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folderId != null) 'folder_id': folderId,
      if (filePath != null) 'file_path': filePath,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  DocumentImagesCompanion copyWith({
    Value<int>? id,
    Value<int>? folderId,
    Value<String>? filePath,
    Value<int>? sortOrder,
    Value<String>? addedAt,
  }) {
    return DocumentImagesCompanion(
      id: id ?? this.id,
      folderId: folderId ?? this.folderId,
      filePath: filePath ?? this.filePath,
      sortOrder: sortOrder ?? this.sortOrder,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<String>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentImagesCompanion(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('filePath: $filePath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogTable extends ActivityLog
    with TableInfo<$ActivityLogTable, ActivityLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  static const VerificationMeta _hearingIdMeta = const VerificationMeta(
    'hearingId',
  );
  @override
  late final GeneratedColumn<int> hearingId = GeneratedColumn<int>(
    'hearing_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    caseId,
    hearingId,
    title,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    }
    if (data.containsKey('hearing_id')) {
      context.handle(
        _hearingIdMeta,
        hearingId.isAcceptableOrUnknown(data['hearing_id']!, _hearingIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
  ActivityLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      ),
      hearingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hearing_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivityLogTable createAlias(String alias) {
    return $ActivityLogTable(attachedDatabase, alias);
  }
}

class ActivityLogData extends DataClass implements Insertable<ActivityLogData> {
  final int id;
  final String type;
  final int? caseId;
  final int? hearingId;
  final String title;
  final String createdAt;
  const ActivityLogData({
    required this.id,
    required this.type,
    this.caseId,
    this.hearingId,
    required this.title,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || caseId != null) {
      map['case_id'] = Variable<int>(caseId);
    }
    if (!nullToAbsent || hearingId != null) {
      map['hearing_id'] = Variable<int>(hearingId);
    }
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  ActivityLogCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogCompanion(
      id: Value(id),
      type: Value(type),
      caseId: caseId == null && nullToAbsent
          ? const Value.absent()
          : Value(caseId),
      hearingId: hearingId == null && nullToAbsent
          ? const Value.absent()
          : Value(hearingId),
      title: Value(title),
      createdAt: Value(createdAt),
    );
  }

  factory ActivityLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLogData(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      caseId: serializer.fromJson<int?>(json['caseId']),
      hearingId: serializer.fromJson<int?>(json['hearingId']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'caseId': serializer.toJson<int?>(caseId),
      'hearingId': serializer.toJson<int?>(hearingId),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  ActivityLogData copyWith({
    int? id,
    String? type,
    Value<int?> caseId = const Value.absent(),
    Value<int?> hearingId = const Value.absent(),
    String? title,
    String? createdAt,
  }) => ActivityLogData(
    id: id ?? this.id,
    type: type ?? this.type,
    caseId: caseId.present ? caseId.value : this.caseId,
    hearingId: hearingId.present ? hearingId.value : this.hearingId,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
  );
  ActivityLogData copyWithCompanion(ActivityLogCompanion data) {
    return ActivityLogData(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      hearingId: data.hearingId.present ? data.hearingId.value : this.hearingId,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogData(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('caseId: $caseId, ')
          ..write('hearingId: $hearingId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, caseId, hearingId, title, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLogData &&
          other.id == this.id &&
          other.type == this.type &&
          other.caseId == this.caseId &&
          other.hearingId == this.hearingId &&
          other.title == this.title &&
          other.createdAt == this.createdAt);
}

class ActivityLogCompanion extends UpdateCompanion<ActivityLogData> {
  final Value<int> id;
  final Value<String> type;
  final Value<int?> caseId;
  final Value<int?> hearingId;
  final Value<String> title;
  final Value<String> createdAt;
  const ActivityLogCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.caseId = const Value.absent(),
    this.hearingId = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ActivityLogCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    this.caseId = const Value.absent(),
    this.hearingId = const Value.absent(),
    required String title,
    required String createdAt,
  }) : type = Value(type),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<ActivityLogData> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? caseId,
    Expression<int>? hearingId,
    Expression<String>? title,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (caseId != null) 'case_id': caseId,
      if (hearingId != null) 'hearing_id': hearingId,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ActivityLogCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<int?>? caseId,
    Value<int?>? hearingId,
    Value<String>? title,
    Value<String>? createdAt,
  }) {
    return ActivityLogCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      caseId: caseId ?? this.caseId,
      hearingId: hearingId ?? this.hearingId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (hearingId.present) {
      map['hearing_id'] = Variable<int>(hearingId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('caseId: $caseId, ')
          ..write('hearingId: $hearingId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $NotificationHistoryTable extends NotificationHistory
    with TableInfo<$NotificationHistoryTable, NotificationHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _triggeredAtMeta = const VerificationMeta(
    'triggeredAt',
  );
  @override
  late final GeneratedColumn<String> triggeredAt = GeneratedColumn<String>(
    'triggered_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, triggeredAt, summary];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('triggered_at')) {
      context.handle(
        _triggeredAtMeta,
        triggeredAt.isAcceptableOrUnknown(
          data['triggered_at']!,
          _triggeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggeredAtMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationHistoryData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      triggeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triggered_at'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
    );
  }

  @override
  $NotificationHistoryTable createAlias(String alias) {
    return $NotificationHistoryTable(attachedDatabase, alias);
  }
}

class NotificationHistoryData extends DataClass
    implements Insertable<NotificationHistoryData> {
  final int id;
  final String triggeredAt;
  final String summary;
  const NotificationHistoryData({
    required this.id,
    required this.triggeredAt,
    required this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['triggered_at'] = Variable<String>(triggeredAt);
    map['summary'] = Variable<String>(summary);
    return map;
  }

  NotificationHistoryCompanion toCompanion(bool nullToAbsent) {
    return NotificationHistoryCompanion(
      id: Value(id),
      triggeredAt: Value(triggeredAt),
      summary: Value(summary),
    );
  }

  factory NotificationHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationHistoryData(
      id: serializer.fromJson<int>(json['id']),
      triggeredAt: serializer.fromJson<String>(json['triggeredAt']),
      summary: serializer.fromJson<String>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'triggeredAt': serializer.toJson<String>(triggeredAt),
      'summary': serializer.toJson<String>(summary),
    };
  }

  NotificationHistoryData copyWith({
    int? id,
    String? triggeredAt,
    String? summary,
  }) => NotificationHistoryData(
    id: id ?? this.id,
    triggeredAt: triggeredAt ?? this.triggeredAt,
    summary: summary ?? this.summary,
  );
  NotificationHistoryData copyWithCompanion(NotificationHistoryCompanion data) {
    return NotificationHistoryData(
      id: data.id.present ? data.id.value : this.id,
      triggeredAt: data.triggeredAt.present
          ? data.triggeredAt.value
          : this.triggeredAt,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationHistoryData(')
          ..write('id: $id, ')
          ..write('triggeredAt: $triggeredAt, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, triggeredAt, summary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationHistoryData &&
          other.id == this.id &&
          other.triggeredAt == this.triggeredAt &&
          other.summary == this.summary);
}

class NotificationHistoryCompanion
    extends UpdateCompanion<NotificationHistoryData> {
  final Value<int> id;
  final Value<String> triggeredAt;
  final Value<String> summary;
  const NotificationHistoryCompanion({
    this.id = const Value.absent(),
    this.triggeredAt = const Value.absent(),
    this.summary = const Value.absent(),
  });
  NotificationHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String triggeredAt,
    required String summary,
  }) : triggeredAt = Value(triggeredAt),
       summary = Value(summary);
  static Insertable<NotificationHistoryData> custom({
    Expression<int>? id,
    Expression<String>? triggeredAt,
    Expression<String>? summary,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (triggeredAt != null) 'triggered_at': triggeredAt,
      if (summary != null) 'summary': summary,
    });
  }

  NotificationHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? triggeredAt,
    Value<String>? summary,
  }) {
    return NotificationHistoryCompanion(
      id: id ?? this.id,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      summary: summary ?? this.summary,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (triggeredAt.present) {
      map['triggered_at'] = Variable<String>(triggeredAt.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationHistoryCompanion(')
          ..write('id: $id, ')
          ..write('triggeredAt: $triggeredAt, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }
}

class $SyncedHearingsTable extends SyncedHearings
    with TableInfo<$SyncedHearingsTable, SyncedHearing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncedHearingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caseTitleMeta = const VerificationMeta(
    'caseTitle',
  );
  @override
  late final GeneratedColumn<String> caseTitle = GeneratedColumn<String>(
    'case_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caseNumberMeta = const VerificationMeta(
    'caseNumber',
  );
  @override
  late final GeneratedColumn<String> caseNumber = GeneratedColumn<String>(
    'case_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtNameMeta = const VerificationMeta(
    'courtName',
  );
  @override
  late final GeneratedColumn<String> courtName = GeneratedColumn<String>(
    'court_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _judgeNameMeta = const VerificationMeta(
    'judgeName',
  );
  @override
  late final GeneratedColumn<String> judgeName = GeneratedColumn<String>(
    'judge_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextHearingDateMeta = const VerificationMeta(
    'nextHearingDate',
  );
  @override
  late final GeneratedColumn<String> nextHearingDate = GeneratedColumn<String>(
    'next_hearing_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousHearingDateMeta =
      const VerificationMeta('previousHearingDate');
  @override
  late final GeneratedColumn<String> previousHearingDate =
      GeneratedColumn<String>(
        'previous_hearing_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextHearingPurposeMeta =
      const VerificationMeta('nextHearingPurpose');
  @override
  late final GeneratedColumn<String> nextHearingPurpose =
      GeneratedColumn<String>(
        'next_hearing_purpose',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastOutcomeMeta = const VerificationMeta(
    'lastOutcome',
  );
  @override
  late final GeneratedColumn<String> lastOutcome = GeneratedColumn<String>(
    'last_outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firNumberMeta = const VerificationMeta(
    'firNumber',
  );
  @override
  late final GeneratedColumn<String> firNumber = GeneratedColumn<String>(
    'fir_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offenceMeta = const VerificationMeta(
    'offence',
  );
  @override
  late final GeneratedColumn<String> offence = GeneratedColumn<String>(
    'offence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _policeStationMeta = const VerificationMeta(
    'policeStation',
  );
  @override
  late final GeneratedColumn<String> policeStation = GeneratedColumn<String>(
    'police_station',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partyNameMeta = const VerificationMeta(
    'partyName',
  );
  @override
  late final GeneratedColumn<String> partyName = GeneratedColumn<String>(
    'party_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lawyerNameMeta = const VerificationMeta(
    'lawyerName',
  );
  @override
  late final GeneratedColumn<String> lawyerName = GeneratedColumn<String>(
    'lawyer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _judgmentDateMeta = const VerificationMeta(
    'judgmentDate',
  );
  @override
  late final GeneratedColumn<String> judgmentDate = GeneratedColumn<String>(
    'judgment_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _judgmentUrlMeta = const VerificationMeta(
    'judgmentUrl',
  );
  @override
  late final GeneratedColumn<String> judgmentUrl = GeneratedColumn<String>(
    'judgment_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedCaseIdMeta = const VerificationMeta(
    'linkedCaseId',
  );
  @override
  late final GeneratedColumn<int> linkedCaseId = GeneratedColumn<int>(
    'linked_case_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<String> firstSeenAt = GeneratedColumn<String>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<String> lastSeenAt = GeneratedColumn<String>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateChangedMeta = const VerificationMeta(
    'dateChanged',
  );
  @override
  late final GeneratedColumn<bool> dateChanged = GeneratedColumn<bool>(
    'date_changed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("date_changed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    caseTitle,
    caseNumber,
    courtName,
    judgeName,
    nextHearingDate,
    previousHearingDate,
    nextHearingPurpose,
    lastOutcome,
    firNumber,
    offence,
    policeStation,
    partyName,
    lawyerName,
    judgmentDate,
    judgmentUrl,
    linkedCaseId,
    firstSeenAt,
    lastSeenAt,
    dateChanged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'synced_hearings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncedHearing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('case_title')) {
      context.handle(
        _caseTitleMeta,
        caseTitle.isAcceptableOrUnknown(data['case_title']!, _caseTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_caseTitleMeta);
    }
    if (data.containsKey('case_number')) {
      context.handle(
        _caseNumberMeta,
        caseNumber.isAcceptableOrUnknown(data['case_number']!, _caseNumberMeta),
      );
    }
    if (data.containsKey('court_name')) {
      context.handle(
        _courtNameMeta,
        courtName.isAcceptableOrUnknown(data['court_name']!, _courtNameMeta),
      );
    }
    if (data.containsKey('judge_name')) {
      context.handle(
        _judgeNameMeta,
        judgeName.isAcceptableOrUnknown(data['judge_name']!, _judgeNameMeta),
      );
    }
    if (data.containsKey('next_hearing_date')) {
      context.handle(
        _nextHearingDateMeta,
        nextHearingDate.isAcceptableOrUnknown(
          data['next_hearing_date']!,
          _nextHearingDateMeta,
        ),
      );
    }
    if (data.containsKey('previous_hearing_date')) {
      context.handle(
        _previousHearingDateMeta,
        previousHearingDate.isAcceptableOrUnknown(
          data['previous_hearing_date']!,
          _previousHearingDateMeta,
        ),
      );
    }
    if (data.containsKey('next_hearing_purpose')) {
      context.handle(
        _nextHearingPurposeMeta,
        nextHearingPurpose.isAcceptableOrUnknown(
          data['next_hearing_purpose']!,
          _nextHearingPurposeMeta,
        ),
      );
    }
    if (data.containsKey('last_outcome')) {
      context.handle(
        _lastOutcomeMeta,
        lastOutcome.isAcceptableOrUnknown(
          data['last_outcome']!,
          _lastOutcomeMeta,
        ),
      );
    }
    if (data.containsKey('fir_number')) {
      context.handle(
        _firNumberMeta,
        firNumber.isAcceptableOrUnknown(data['fir_number']!, _firNumberMeta),
      );
    }
    if (data.containsKey('offence')) {
      context.handle(
        _offenceMeta,
        offence.isAcceptableOrUnknown(data['offence']!, _offenceMeta),
      );
    }
    if (data.containsKey('police_station')) {
      context.handle(
        _policeStationMeta,
        policeStation.isAcceptableOrUnknown(
          data['police_station']!,
          _policeStationMeta,
        ),
      );
    }
    if (data.containsKey('party_name')) {
      context.handle(
        _partyNameMeta,
        partyName.isAcceptableOrUnknown(data['party_name']!, _partyNameMeta),
      );
    }
    if (data.containsKey('lawyer_name')) {
      context.handle(
        _lawyerNameMeta,
        lawyerName.isAcceptableOrUnknown(data['lawyer_name']!, _lawyerNameMeta),
      );
    }
    if (data.containsKey('judgment_date')) {
      context.handle(
        _judgmentDateMeta,
        judgmentDate.isAcceptableOrUnknown(
          data['judgment_date']!,
          _judgmentDateMeta,
        ),
      );
    }
    if (data.containsKey('judgment_url')) {
      context.handle(
        _judgmentUrlMeta,
        judgmentUrl.isAcceptableOrUnknown(
          data['judgment_url']!,
          _judgmentUrlMeta,
        ),
      );
    }
    if (data.containsKey('linked_case_id')) {
      context.handle(
        _linkedCaseIdMeta,
        linkedCaseId.isAcceptableOrUnknown(
          data['linked_case_id']!,
          _linkedCaseIdMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('date_changed')) {
      context.handle(
        _dateChangedMeta,
        dateChanged.isAcceptableOrUnknown(
          data['date_changed']!,
          _dateChangedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncedHearing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncedHearing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      caseTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_title'],
      )!,
      caseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_number'],
      ),
      courtName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}court_name'],
      ),
      judgeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}judge_name'],
      ),
      nextHearingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_hearing_date'],
      ),
      previousHearingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_hearing_date'],
      ),
      nextHearingPurpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_hearing_purpose'],
      ),
      lastOutcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_outcome'],
      ),
      firNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fir_number'],
      ),
      offence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}offence'],
      ),
      policeStation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}police_station'],
      ),
      partyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_name'],
      ),
      lawyerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lawyer_name'],
      ),
      judgmentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}judgment_date'],
      ),
      judgmentUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}judgment_url'],
      ),
      linkedCaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_case_id'],
      ),
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_seen_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_seen_at'],
      )!,
      dateChanged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}date_changed'],
      )!,
    );
  }

  @override
  $SyncedHearingsTable createAlias(String alias) {
    return $SyncedHearingsTable(attachedDatabase, alias);
  }
}

class SyncedHearing extends DataClass implements Insertable<SyncedHearing> {
  final int id;
  final String source;
  final String caseTitle;
  final String? caseNumber;
  final String? courtName;
  final String? judgeName;
  final String? nextHearingDate;
  final String? previousHearingDate;
  final String? nextHearingPurpose;
  final String? lastOutcome;
  final String? firNumber;
  final String? offence;
  final String? policeStation;
  final String? partyName;
  final String? lawyerName;
  final String? judgmentDate;
  final String? judgmentUrl;
  final int? linkedCaseId;
  final String firstSeenAt;
  final String lastSeenAt;
  final bool dateChanged;
  const SyncedHearing({
    required this.id,
    required this.source,
    required this.caseTitle,
    this.caseNumber,
    this.courtName,
    this.judgeName,
    this.nextHearingDate,
    this.previousHearingDate,
    this.nextHearingPurpose,
    this.lastOutcome,
    this.firNumber,
    this.offence,
    this.policeStation,
    this.partyName,
    this.lawyerName,
    this.judgmentDate,
    this.judgmentUrl,
    this.linkedCaseId,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.dateChanged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['case_title'] = Variable<String>(caseTitle);
    if (!nullToAbsent || caseNumber != null) {
      map['case_number'] = Variable<String>(caseNumber);
    }
    if (!nullToAbsent || courtName != null) {
      map['court_name'] = Variable<String>(courtName);
    }
    if (!nullToAbsent || judgeName != null) {
      map['judge_name'] = Variable<String>(judgeName);
    }
    if (!nullToAbsent || nextHearingDate != null) {
      map['next_hearing_date'] = Variable<String>(nextHearingDate);
    }
    if (!nullToAbsent || previousHearingDate != null) {
      map['previous_hearing_date'] = Variable<String>(previousHearingDate);
    }
    if (!nullToAbsent || nextHearingPurpose != null) {
      map['next_hearing_purpose'] = Variable<String>(nextHearingPurpose);
    }
    if (!nullToAbsent || lastOutcome != null) {
      map['last_outcome'] = Variable<String>(lastOutcome);
    }
    if (!nullToAbsent || firNumber != null) {
      map['fir_number'] = Variable<String>(firNumber);
    }
    if (!nullToAbsent || offence != null) {
      map['offence'] = Variable<String>(offence);
    }
    if (!nullToAbsent || policeStation != null) {
      map['police_station'] = Variable<String>(policeStation);
    }
    if (!nullToAbsent || partyName != null) {
      map['party_name'] = Variable<String>(partyName);
    }
    if (!nullToAbsent || lawyerName != null) {
      map['lawyer_name'] = Variable<String>(lawyerName);
    }
    if (!nullToAbsent || judgmentDate != null) {
      map['judgment_date'] = Variable<String>(judgmentDate);
    }
    if (!nullToAbsent || judgmentUrl != null) {
      map['judgment_url'] = Variable<String>(judgmentUrl);
    }
    if (!nullToAbsent || linkedCaseId != null) {
      map['linked_case_id'] = Variable<int>(linkedCaseId);
    }
    map['first_seen_at'] = Variable<String>(firstSeenAt);
    map['last_seen_at'] = Variable<String>(lastSeenAt);
    map['date_changed'] = Variable<bool>(dateChanged);
    return map;
  }

  SyncedHearingsCompanion toCompanion(bool nullToAbsent) {
    return SyncedHearingsCompanion(
      id: Value(id),
      source: Value(source),
      caseTitle: Value(caseTitle),
      caseNumber: caseNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(caseNumber),
      courtName: courtName == null && nullToAbsent
          ? const Value.absent()
          : Value(courtName),
      judgeName: judgeName == null && nullToAbsent
          ? const Value.absent()
          : Value(judgeName),
      nextHearingDate: nextHearingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextHearingDate),
      previousHearingDate: previousHearingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(previousHearingDate),
      nextHearingPurpose: nextHearingPurpose == null && nullToAbsent
          ? const Value.absent()
          : Value(nextHearingPurpose),
      lastOutcome: lastOutcome == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOutcome),
      firNumber: firNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(firNumber),
      offence: offence == null && nullToAbsent
          ? const Value.absent()
          : Value(offence),
      policeStation: policeStation == null && nullToAbsent
          ? const Value.absent()
          : Value(policeStation),
      partyName: partyName == null && nullToAbsent
          ? const Value.absent()
          : Value(partyName),
      lawyerName: lawyerName == null && nullToAbsent
          ? const Value.absent()
          : Value(lawyerName),
      judgmentDate: judgmentDate == null && nullToAbsent
          ? const Value.absent()
          : Value(judgmentDate),
      judgmentUrl: judgmentUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(judgmentUrl),
      linkedCaseId: linkedCaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedCaseId),
      firstSeenAt: Value(firstSeenAt),
      lastSeenAt: Value(lastSeenAt),
      dateChanged: Value(dateChanged),
    );
  }

  factory SyncedHearing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncedHearing(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      caseTitle: serializer.fromJson<String>(json['caseTitle']),
      caseNumber: serializer.fromJson<String?>(json['caseNumber']),
      courtName: serializer.fromJson<String?>(json['courtName']),
      judgeName: serializer.fromJson<String?>(json['judgeName']),
      nextHearingDate: serializer.fromJson<String?>(json['nextHearingDate']),
      previousHearingDate: serializer.fromJson<String?>(
        json['previousHearingDate'],
      ),
      nextHearingPurpose: serializer.fromJson<String?>(
        json['nextHearingPurpose'],
      ),
      lastOutcome: serializer.fromJson<String?>(json['lastOutcome']),
      firNumber: serializer.fromJson<String?>(json['firNumber']),
      offence: serializer.fromJson<String?>(json['offence']),
      policeStation: serializer.fromJson<String?>(json['policeStation']),
      partyName: serializer.fromJson<String?>(json['partyName']),
      lawyerName: serializer.fromJson<String?>(json['lawyerName']),
      judgmentDate: serializer.fromJson<String?>(json['judgmentDate']),
      judgmentUrl: serializer.fromJson<String?>(json['judgmentUrl']),
      linkedCaseId: serializer.fromJson<int?>(json['linkedCaseId']),
      firstSeenAt: serializer.fromJson<String>(json['firstSeenAt']),
      lastSeenAt: serializer.fromJson<String>(json['lastSeenAt']),
      dateChanged: serializer.fromJson<bool>(json['dateChanged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'caseTitle': serializer.toJson<String>(caseTitle),
      'caseNumber': serializer.toJson<String?>(caseNumber),
      'courtName': serializer.toJson<String?>(courtName),
      'judgeName': serializer.toJson<String?>(judgeName),
      'nextHearingDate': serializer.toJson<String?>(nextHearingDate),
      'previousHearingDate': serializer.toJson<String?>(previousHearingDate),
      'nextHearingPurpose': serializer.toJson<String?>(nextHearingPurpose),
      'lastOutcome': serializer.toJson<String?>(lastOutcome),
      'firNumber': serializer.toJson<String?>(firNumber),
      'offence': serializer.toJson<String?>(offence),
      'policeStation': serializer.toJson<String?>(policeStation),
      'partyName': serializer.toJson<String?>(partyName),
      'lawyerName': serializer.toJson<String?>(lawyerName),
      'judgmentDate': serializer.toJson<String?>(judgmentDate),
      'judgmentUrl': serializer.toJson<String?>(judgmentUrl),
      'linkedCaseId': serializer.toJson<int?>(linkedCaseId),
      'firstSeenAt': serializer.toJson<String>(firstSeenAt),
      'lastSeenAt': serializer.toJson<String>(lastSeenAt),
      'dateChanged': serializer.toJson<bool>(dateChanged),
    };
  }

  SyncedHearing copyWith({
    int? id,
    String? source,
    String? caseTitle,
    Value<String?> caseNumber = const Value.absent(),
    Value<String?> courtName = const Value.absent(),
    Value<String?> judgeName = const Value.absent(),
    Value<String?> nextHearingDate = const Value.absent(),
    Value<String?> previousHearingDate = const Value.absent(),
    Value<String?> nextHearingPurpose = const Value.absent(),
    Value<String?> lastOutcome = const Value.absent(),
    Value<String?> firNumber = const Value.absent(),
    Value<String?> offence = const Value.absent(),
    Value<String?> policeStation = const Value.absent(),
    Value<String?> partyName = const Value.absent(),
    Value<String?> lawyerName = const Value.absent(),
    Value<String?> judgmentDate = const Value.absent(),
    Value<String?> judgmentUrl = const Value.absent(),
    Value<int?> linkedCaseId = const Value.absent(),
    String? firstSeenAt,
    String? lastSeenAt,
    bool? dateChanged,
  }) => SyncedHearing(
    id: id ?? this.id,
    source: source ?? this.source,
    caseTitle: caseTitle ?? this.caseTitle,
    caseNumber: caseNumber.present ? caseNumber.value : this.caseNumber,
    courtName: courtName.present ? courtName.value : this.courtName,
    judgeName: judgeName.present ? judgeName.value : this.judgeName,
    nextHearingDate: nextHearingDate.present
        ? nextHearingDate.value
        : this.nextHearingDate,
    previousHearingDate: previousHearingDate.present
        ? previousHearingDate.value
        : this.previousHearingDate,
    nextHearingPurpose: nextHearingPurpose.present
        ? nextHearingPurpose.value
        : this.nextHearingPurpose,
    lastOutcome: lastOutcome.present ? lastOutcome.value : this.lastOutcome,
    firNumber: firNumber.present ? firNumber.value : this.firNumber,
    offence: offence.present ? offence.value : this.offence,
    policeStation: policeStation.present
        ? policeStation.value
        : this.policeStation,
    partyName: partyName.present ? partyName.value : this.partyName,
    lawyerName: lawyerName.present ? lawyerName.value : this.lawyerName,
    judgmentDate: judgmentDate.present ? judgmentDate.value : this.judgmentDate,
    judgmentUrl: judgmentUrl.present ? judgmentUrl.value : this.judgmentUrl,
    linkedCaseId: linkedCaseId.present ? linkedCaseId.value : this.linkedCaseId,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    dateChanged: dateChanged ?? this.dateChanged,
  );
  SyncedHearing copyWithCompanion(SyncedHearingsCompanion data) {
    return SyncedHearing(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      caseTitle: data.caseTitle.present ? data.caseTitle.value : this.caseTitle,
      caseNumber: data.caseNumber.present
          ? data.caseNumber.value
          : this.caseNumber,
      courtName: data.courtName.present ? data.courtName.value : this.courtName,
      judgeName: data.judgeName.present ? data.judgeName.value : this.judgeName,
      nextHearingDate: data.nextHearingDate.present
          ? data.nextHearingDate.value
          : this.nextHearingDate,
      previousHearingDate: data.previousHearingDate.present
          ? data.previousHearingDate.value
          : this.previousHearingDate,
      nextHearingPurpose: data.nextHearingPurpose.present
          ? data.nextHearingPurpose.value
          : this.nextHearingPurpose,
      lastOutcome: data.lastOutcome.present
          ? data.lastOutcome.value
          : this.lastOutcome,
      firNumber: data.firNumber.present ? data.firNumber.value : this.firNumber,
      offence: data.offence.present ? data.offence.value : this.offence,
      policeStation: data.policeStation.present
          ? data.policeStation.value
          : this.policeStation,
      partyName: data.partyName.present ? data.partyName.value : this.partyName,
      lawyerName: data.lawyerName.present
          ? data.lawyerName.value
          : this.lawyerName,
      judgmentDate: data.judgmentDate.present
          ? data.judgmentDate.value
          : this.judgmentDate,
      judgmentUrl: data.judgmentUrl.present
          ? data.judgmentUrl.value
          : this.judgmentUrl,
      linkedCaseId: data.linkedCaseId.present
          ? data.linkedCaseId.value
          : this.linkedCaseId,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      dateChanged: data.dateChanged.present
          ? data.dateChanged.value
          : this.dateChanged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncedHearing(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('caseTitle: $caseTitle, ')
          ..write('caseNumber: $caseNumber, ')
          ..write('courtName: $courtName, ')
          ..write('judgeName: $judgeName, ')
          ..write('nextHearingDate: $nextHearingDate, ')
          ..write('previousHearingDate: $previousHearingDate, ')
          ..write('nextHearingPurpose: $nextHearingPurpose, ')
          ..write('lastOutcome: $lastOutcome, ')
          ..write('firNumber: $firNumber, ')
          ..write('offence: $offence, ')
          ..write('policeStation: $policeStation, ')
          ..write('partyName: $partyName, ')
          ..write('lawyerName: $lawyerName, ')
          ..write('judgmentDate: $judgmentDate, ')
          ..write('judgmentUrl: $judgmentUrl, ')
          ..write('linkedCaseId: $linkedCaseId, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('dateChanged: $dateChanged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    source,
    caseTitle,
    caseNumber,
    courtName,
    judgeName,
    nextHearingDate,
    previousHearingDate,
    nextHearingPurpose,
    lastOutcome,
    firNumber,
    offence,
    policeStation,
    partyName,
    lawyerName,
    judgmentDate,
    judgmentUrl,
    linkedCaseId,
    firstSeenAt,
    lastSeenAt,
    dateChanged,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncedHearing &&
          other.id == this.id &&
          other.source == this.source &&
          other.caseTitle == this.caseTitle &&
          other.caseNumber == this.caseNumber &&
          other.courtName == this.courtName &&
          other.judgeName == this.judgeName &&
          other.nextHearingDate == this.nextHearingDate &&
          other.previousHearingDate == this.previousHearingDate &&
          other.nextHearingPurpose == this.nextHearingPurpose &&
          other.lastOutcome == this.lastOutcome &&
          other.firNumber == this.firNumber &&
          other.offence == this.offence &&
          other.policeStation == this.policeStation &&
          other.partyName == this.partyName &&
          other.lawyerName == this.lawyerName &&
          other.judgmentDate == this.judgmentDate &&
          other.judgmentUrl == this.judgmentUrl &&
          other.linkedCaseId == this.linkedCaseId &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.dateChanged == this.dateChanged);
}

class SyncedHearingsCompanion extends UpdateCompanion<SyncedHearing> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> caseTitle;
  final Value<String?> caseNumber;
  final Value<String?> courtName;
  final Value<String?> judgeName;
  final Value<String?> nextHearingDate;
  final Value<String?> previousHearingDate;
  final Value<String?> nextHearingPurpose;
  final Value<String?> lastOutcome;
  final Value<String?> firNumber;
  final Value<String?> offence;
  final Value<String?> policeStation;
  final Value<String?> partyName;
  final Value<String?> lawyerName;
  final Value<String?> judgmentDate;
  final Value<String?> judgmentUrl;
  final Value<int?> linkedCaseId;
  final Value<String> firstSeenAt;
  final Value<String> lastSeenAt;
  final Value<bool> dateChanged;
  const SyncedHearingsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.caseTitle = const Value.absent(),
    this.caseNumber = const Value.absent(),
    this.courtName = const Value.absent(),
    this.judgeName = const Value.absent(),
    this.nextHearingDate = const Value.absent(),
    this.previousHearingDate = const Value.absent(),
    this.nextHearingPurpose = const Value.absent(),
    this.lastOutcome = const Value.absent(),
    this.firNumber = const Value.absent(),
    this.offence = const Value.absent(),
    this.policeStation = const Value.absent(),
    this.partyName = const Value.absent(),
    this.lawyerName = const Value.absent(),
    this.judgmentDate = const Value.absent(),
    this.judgmentUrl = const Value.absent(),
    this.linkedCaseId = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.dateChanged = const Value.absent(),
  });
  SyncedHearingsCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String caseTitle,
    this.caseNumber = const Value.absent(),
    this.courtName = const Value.absent(),
    this.judgeName = const Value.absent(),
    this.nextHearingDate = const Value.absent(),
    this.previousHearingDate = const Value.absent(),
    this.nextHearingPurpose = const Value.absent(),
    this.lastOutcome = const Value.absent(),
    this.firNumber = const Value.absent(),
    this.offence = const Value.absent(),
    this.policeStation = const Value.absent(),
    this.partyName = const Value.absent(),
    this.lawyerName = const Value.absent(),
    this.judgmentDate = const Value.absent(),
    this.judgmentUrl = const Value.absent(),
    this.linkedCaseId = const Value.absent(),
    required String firstSeenAt,
    required String lastSeenAt,
    this.dateChanged = const Value.absent(),
  }) : source = Value(source),
       caseTitle = Value(caseTitle),
       firstSeenAt = Value(firstSeenAt),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<SyncedHearing> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? caseTitle,
    Expression<String>? caseNumber,
    Expression<String>? courtName,
    Expression<String>? judgeName,
    Expression<String>? nextHearingDate,
    Expression<String>? previousHearingDate,
    Expression<String>? nextHearingPurpose,
    Expression<String>? lastOutcome,
    Expression<String>? firNumber,
    Expression<String>? offence,
    Expression<String>? policeStation,
    Expression<String>? partyName,
    Expression<String>? lawyerName,
    Expression<String>? judgmentDate,
    Expression<String>? judgmentUrl,
    Expression<int>? linkedCaseId,
    Expression<String>? firstSeenAt,
    Expression<String>? lastSeenAt,
    Expression<bool>? dateChanged,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (caseTitle != null) 'case_title': caseTitle,
      if (caseNumber != null) 'case_number': caseNumber,
      if (courtName != null) 'court_name': courtName,
      if (judgeName != null) 'judge_name': judgeName,
      if (nextHearingDate != null) 'next_hearing_date': nextHearingDate,
      if (previousHearingDate != null)
        'previous_hearing_date': previousHearingDate,
      if (nextHearingPurpose != null)
        'next_hearing_purpose': nextHearingPurpose,
      if (lastOutcome != null) 'last_outcome': lastOutcome,
      if (firNumber != null) 'fir_number': firNumber,
      if (offence != null) 'offence': offence,
      if (policeStation != null) 'police_station': policeStation,
      if (partyName != null) 'party_name': partyName,
      if (lawyerName != null) 'lawyer_name': lawyerName,
      if (judgmentDate != null) 'judgment_date': judgmentDate,
      if (judgmentUrl != null) 'judgment_url': judgmentUrl,
      if (linkedCaseId != null) 'linked_case_id': linkedCaseId,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (dateChanged != null) 'date_changed': dateChanged,
    });
  }

  SyncedHearingsCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? caseTitle,
    Value<String?>? caseNumber,
    Value<String?>? courtName,
    Value<String?>? judgeName,
    Value<String?>? nextHearingDate,
    Value<String?>? previousHearingDate,
    Value<String?>? nextHearingPurpose,
    Value<String?>? lastOutcome,
    Value<String?>? firNumber,
    Value<String?>? offence,
    Value<String?>? policeStation,
    Value<String?>? partyName,
    Value<String?>? lawyerName,
    Value<String?>? judgmentDate,
    Value<String?>? judgmentUrl,
    Value<int?>? linkedCaseId,
    Value<String>? firstSeenAt,
    Value<String>? lastSeenAt,
    Value<bool>? dateChanged,
  }) {
    return SyncedHearingsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      caseTitle: caseTitle ?? this.caseTitle,
      caseNumber: caseNumber ?? this.caseNumber,
      courtName: courtName ?? this.courtName,
      judgeName: judgeName ?? this.judgeName,
      nextHearingDate: nextHearingDate ?? this.nextHearingDate,
      previousHearingDate: previousHearingDate ?? this.previousHearingDate,
      nextHearingPurpose: nextHearingPurpose ?? this.nextHearingPurpose,
      lastOutcome: lastOutcome ?? this.lastOutcome,
      firNumber: firNumber ?? this.firNumber,
      offence: offence ?? this.offence,
      policeStation: policeStation ?? this.policeStation,
      partyName: partyName ?? this.partyName,
      lawyerName: lawyerName ?? this.lawyerName,
      judgmentDate: judgmentDate ?? this.judgmentDate,
      judgmentUrl: judgmentUrl ?? this.judgmentUrl,
      linkedCaseId: linkedCaseId ?? this.linkedCaseId,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      dateChanged: dateChanged ?? this.dateChanged,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (caseTitle.present) {
      map['case_title'] = Variable<String>(caseTitle.value);
    }
    if (caseNumber.present) {
      map['case_number'] = Variable<String>(caseNumber.value);
    }
    if (courtName.present) {
      map['court_name'] = Variable<String>(courtName.value);
    }
    if (judgeName.present) {
      map['judge_name'] = Variable<String>(judgeName.value);
    }
    if (nextHearingDate.present) {
      map['next_hearing_date'] = Variable<String>(nextHearingDate.value);
    }
    if (previousHearingDate.present) {
      map['previous_hearing_date'] = Variable<String>(
        previousHearingDate.value,
      );
    }
    if (nextHearingPurpose.present) {
      map['next_hearing_purpose'] = Variable<String>(nextHearingPurpose.value);
    }
    if (lastOutcome.present) {
      map['last_outcome'] = Variable<String>(lastOutcome.value);
    }
    if (firNumber.present) {
      map['fir_number'] = Variable<String>(firNumber.value);
    }
    if (offence.present) {
      map['offence'] = Variable<String>(offence.value);
    }
    if (policeStation.present) {
      map['police_station'] = Variable<String>(policeStation.value);
    }
    if (partyName.present) {
      map['party_name'] = Variable<String>(partyName.value);
    }
    if (lawyerName.present) {
      map['lawyer_name'] = Variable<String>(lawyerName.value);
    }
    if (judgmentDate.present) {
      map['judgment_date'] = Variable<String>(judgmentDate.value);
    }
    if (judgmentUrl.present) {
      map['judgment_url'] = Variable<String>(judgmentUrl.value);
    }
    if (linkedCaseId.present) {
      map['linked_case_id'] = Variable<int>(linkedCaseId.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<String>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<String>(lastSeenAt.value);
    }
    if (dateChanged.present) {
      map['date_changed'] = Variable<bool>(dateChanged.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncedHearingsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('caseTitle: $caseTitle, ')
          ..write('caseNumber: $caseNumber, ')
          ..write('courtName: $courtName, ')
          ..write('judgeName: $judgeName, ')
          ..write('nextHearingDate: $nextHearingDate, ')
          ..write('previousHearingDate: $previousHearingDate, ')
          ..write('nextHearingPurpose: $nextHearingPurpose, ')
          ..write('lastOutcome: $lastOutcome, ')
          ..write('firNumber: $firNumber, ')
          ..write('offence: $offence, ')
          ..write('policeStation: $policeStation, ')
          ..write('partyName: $partyName, ')
          ..write('lawyerName: $lawyerName, ')
          ..write('judgmentDate: $judgmentDate, ')
          ..write('judgmentUrl: $judgmentUrl, ')
          ..write('linkedCaseId: $linkedCaseId, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('dateChanged: $dateChanged')
          ..write(')'))
        .toString();
  }
}

class $SyncLogsTable extends SyncLogs with TableInfo<$SyncLogsTable, SyncLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ranAtMeta = const VerificationMeta('ranAt');
  @override
  late final GeneratedColumn<String> ranAt = GeneratedColumn<String>(
    'ran_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _successMeta = const VerificationMeta(
    'success',
  );
  @override
  late final GeneratedColumn<bool> success = GeneratedColumn<bool>(
    'success',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("success" IN (0, 1))',
    ),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foundCountMeta = const VerificationMeta(
    'foundCount',
  );
  @override
  late final GeneratedColumn<int> foundCount = GeneratedColumn<int>(
    'found_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _newCountMeta = const VerificationMeta(
    'newCount',
  );
  @override
  late final GeneratedColumn<int> newCount = GeneratedColumn<int>(
    'new_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _changedCountMeta = const VerificationMeta(
    'changedCount',
  );
  @override
  late final GeneratedColumn<int> changedCount = GeneratedColumn<int>(
    'changed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    ranAt,
    success,
    message,
    foundCount,
    newCount,
    changedCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('ran_at')) {
      context.handle(
        _ranAtMeta,
        ranAt.isAcceptableOrUnknown(data['ran_at']!, _ranAtMeta),
      );
    } else if (isInserting) {
      context.missing(_ranAtMeta);
    }
    if (data.containsKey('success')) {
      context.handle(
        _successMeta,
        success.isAcceptableOrUnknown(data['success']!, _successMeta),
      );
    } else if (isInserting) {
      context.missing(_successMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('found_count')) {
      context.handle(
        _foundCountMeta,
        foundCount.isAcceptableOrUnknown(data['found_count']!, _foundCountMeta),
      );
    }
    if (data.containsKey('new_count')) {
      context.handle(
        _newCountMeta,
        newCount.isAcceptableOrUnknown(data['new_count']!, _newCountMeta),
      );
    }
    if (data.containsKey('changed_count')) {
      context.handle(
        _changedCountMeta,
        changedCount.isAcceptableOrUnknown(
          data['changed_count']!,
          _changedCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      ranAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ran_at'],
      )!,
      success: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}success'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      foundCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}found_count'],
      )!,
      newCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_count'],
      )!,
      changedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_count'],
      )!,
    );
  }

  @override
  $SyncLogsTable createAlias(String alias) {
    return $SyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLog extends DataClass implements Insertable<SyncLog> {
  final int id;
  final String source;
  final String ranAt;
  final bool success;
  final String? message;
  final int foundCount;
  final int newCount;
  final int changedCount;
  const SyncLog({
    required this.id,
    required this.source,
    required this.ranAt,
    required this.success,
    this.message,
    required this.foundCount,
    required this.newCount,
    required this.changedCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['ran_at'] = Variable<String>(ranAt);
    map['success'] = Variable<bool>(success);
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    map['found_count'] = Variable<int>(foundCount);
    map['new_count'] = Variable<int>(newCount);
    map['changed_count'] = Variable<int>(changedCount);
    return map;
  }

  SyncLogsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogsCompanion(
      id: Value(id),
      source: Value(source),
      ranAt: Value(ranAt),
      success: Value(success),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      foundCount: Value(foundCount),
      newCount: Value(newCount),
      changedCount: Value(changedCount),
    );
  }

  factory SyncLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLog(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      ranAt: serializer.fromJson<String>(json['ranAt']),
      success: serializer.fromJson<bool>(json['success']),
      message: serializer.fromJson<String?>(json['message']),
      foundCount: serializer.fromJson<int>(json['foundCount']),
      newCount: serializer.fromJson<int>(json['newCount']),
      changedCount: serializer.fromJson<int>(json['changedCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'ranAt': serializer.toJson<String>(ranAt),
      'success': serializer.toJson<bool>(success),
      'message': serializer.toJson<String?>(message),
      'foundCount': serializer.toJson<int>(foundCount),
      'newCount': serializer.toJson<int>(newCount),
      'changedCount': serializer.toJson<int>(changedCount),
    };
  }

  SyncLog copyWith({
    int? id,
    String? source,
    String? ranAt,
    bool? success,
    Value<String?> message = const Value.absent(),
    int? foundCount,
    int? newCount,
    int? changedCount,
  }) => SyncLog(
    id: id ?? this.id,
    source: source ?? this.source,
    ranAt: ranAt ?? this.ranAt,
    success: success ?? this.success,
    message: message.present ? message.value : this.message,
    foundCount: foundCount ?? this.foundCount,
    newCount: newCount ?? this.newCount,
    changedCount: changedCount ?? this.changedCount,
  );
  SyncLog copyWithCompanion(SyncLogsCompanion data) {
    return SyncLog(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      ranAt: data.ranAt.present ? data.ranAt.value : this.ranAt,
      success: data.success.present ? data.success.value : this.success,
      message: data.message.present ? data.message.value : this.message,
      foundCount: data.foundCount.present
          ? data.foundCount.value
          : this.foundCount,
      newCount: data.newCount.present ? data.newCount.value : this.newCount,
      changedCount: data.changedCount.present
          ? data.changedCount.value
          : this.changedCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLog(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('ranAt: $ranAt, ')
          ..write('success: $success, ')
          ..write('message: $message, ')
          ..write('foundCount: $foundCount, ')
          ..write('newCount: $newCount, ')
          ..write('changedCount: $changedCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    ranAt,
    success,
    message,
    foundCount,
    newCount,
    changedCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLog &&
          other.id == this.id &&
          other.source == this.source &&
          other.ranAt == this.ranAt &&
          other.success == this.success &&
          other.message == this.message &&
          other.foundCount == this.foundCount &&
          other.newCount == this.newCount &&
          other.changedCount == this.changedCount);
}

class SyncLogsCompanion extends UpdateCompanion<SyncLog> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> ranAt;
  final Value<bool> success;
  final Value<String?> message;
  final Value<int> foundCount;
  final Value<int> newCount;
  final Value<int> changedCount;
  const SyncLogsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.ranAt = const Value.absent(),
    this.success = const Value.absent(),
    this.message = const Value.absent(),
    this.foundCount = const Value.absent(),
    this.newCount = const Value.absent(),
    this.changedCount = const Value.absent(),
  });
  SyncLogsCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String ranAt,
    required bool success,
    this.message = const Value.absent(),
    this.foundCount = const Value.absent(),
    this.newCount = const Value.absent(),
    this.changedCount = const Value.absent(),
  }) : source = Value(source),
       ranAt = Value(ranAt),
       success = Value(success);
  static Insertable<SyncLog> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? ranAt,
    Expression<bool>? success,
    Expression<String>? message,
    Expression<int>? foundCount,
    Expression<int>? newCount,
    Expression<int>? changedCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (ranAt != null) 'ran_at': ranAt,
      if (success != null) 'success': success,
      if (message != null) 'message': message,
      if (foundCount != null) 'found_count': foundCount,
      if (newCount != null) 'new_count': newCount,
      if (changedCount != null) 'changed_count': changedCount,
    });
  }

  SyncLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? ranAt,
    Value<bool>? success,
    Value<String?>? message,
    Value<int>? foundCount,
    Value<int>? newCount,
    Value<int>? changedCount,
  }) {
    return SyncLogsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      ranAt: ranAt ?? this.ranAt,
      success: success ?? this.success,
      message: message ?? this.message,
      foundCount: foundCount ?? this.foundCount,
      newCount: newCount ?? this.newCount,
      changedCount: changedCount ?? this.changedCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (ranAt.present) {
      map['ran_at'] = Variable<String>(ranAt.value);
    }
    if (success.present) {
      map['success'] = Variable<bool>(success.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (foundCount.present) {
      map['found_count'] = Variable<int>(foundCount.value);
    }
    if (newCount.present) {
      map['new_count'] = Variable<int>(newCount.value);
    }
    if (changedCount.present) {
      map['changed_count'] = Variable<int>(changedCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('ranAt: $ranAt, ')
          ..write('success: $success, ')
          ..write('message: $message, ')
          ..write('foundCount: $foundCount, ')
          ..write('newCount: $newCount, ')
          ..write('changedCount: $changedCount')
          ..write(')'))
        .toString();
  }
}

class $CaseContactsTable extends CaseContacts
    with TableInfo<$CaseContactsTable, CaseContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaseContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('Client'),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caseId,
    name,
    phone,
    role,
    isPrimary,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'case_contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaseContact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaseContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaseContact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CaseContactsTable createAlias(String alias) {
    return $CaseContactsTable(attachedDatabase, alias);
  }
}

class CaseContact extends DataClass implements Insertable<CaseContact> {
  final int id;
  final int caseId;
  final String name;
  final String phone;
  final String role;
  final bool isPrimary;
  final String createdAt;
  const CaseContact({
    required this.id,
    required this.caseId,
    required this.name,
    required this.phone,
    required this.role,
    required this.isPrimary,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['case_id'] = Variable<int>(caseId);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['role'] = Variable<String>(role);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CaseContactsCompanion toCompanion(bool nullToAbsent) {
    return CaseContactsCompanion(
      id: Value(id),
      caseId: Value(caseId),
      name: Value(name),
      phone: Value(phone),
      role: Value(role),
      isPrimary: Value(isPrimary),
      createdAt: Value(createdAt),
    );
  }

  factory CaseContact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaseContact(
      id: serializer.fromJson<int>(json['id']),
      caseId: serializer.fromJson<int>(json['caseId']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      role: serializer.fromJson<String>(json['role']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caseId': serializer.toJson<int>(caseId),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'role': serializer.toJson<String>(role),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CaseContact copyWith({
    int? id,
    int? caseId,
    String? name,
    String? phone,
    String? role,
    bool? isPrimary,
    String? createdAt,
  }) => CaseContact(
    id: id ?? this.id,
    caseId: caseId ?? this.caseId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    isPrimary: isPrimary ?? this.isPrimary,
    createdAt: createdAt ?? this.createdAt,
  );
  CaseContact copyWithCompanion(CaseContactsCompanion data) {
    return CaseContact(
      id: data.id.present ? data.id.value : this.id,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      role: data.role.present ? data.role.value : this.role,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaseContact(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('role: $role, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, caseId, name, phone, role, isPrimary, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaseContact &&
          other.id == this.id &&
          other.caseId == this.caseId &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.role == this.role &&
          other.isPrimary == this.isPrimary &&
          other.createdAt == this.createdAt);
}

class CaseContactsCompanion extends UpdateCompanion<CaseContact> {
  final Value<int> id;
  final Value<int> caseId;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> role;
  final Value<bool> isPrimary;
  final Value<String> createdAt;
  const CaseContactsCompanion({
    this.id = const Value.absent(),
    this.caseId = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.role = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CaseContactsCompanion.insert({
    this.id = const Value.absent(),
    required int caseId,
    required String name,
    required String phone,
    this.role = const Value.absent(),
    this.isPrimary = const Value.absent(),
    required String createdAt,
  }) : caseId = Value(caseId),
       name = Value(name),
       phone = Value(phone),
       createdAt = Value(createdAt);
  static Insertable<CaseContact> custom({
    Expression<int>? id,
    Expression<int>? caseId,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? role,
    Expression<bool>? isPrimary,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caseId != null) 'case_id': caseId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (role != null) 'role': role,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CaseContactsCompanion copyWith({
    Value<int>? id,
    Value<int>? caseId,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? role,
    Value<bool>? isPrimary,
    Value<String>? createdAt,
  }) {
    return CaseContactsCompanion(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaseContactsCompanion(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('role: $role, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments with TableInfo<$PaymentsTable, Payment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fee_received'),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caseId,
    kind,
    amount,
    date,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Payment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Payment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Payment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class Payment extends DataClass implements Insertable<Payment> {
  final int id;
  final int caseId;
  final String kind;
  final double amount;
  final String date;
  final String? note;
  final String createdAt;
  const Payment({
    required this.id,
    required this.caseId,
    required this.kind,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['case_id'] = Variable<int>(caseId);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      caseId: Value(caseId),
      kind: Value(kind),
      amount: Value(amount),
      date: Value(date),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory Payment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Payment(
      id: serializer.fromJson<int>(json['id']),
      caseId: serializer.fromJson<int>(json['caseId']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<String>(json['date']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caseId': serializer.toJson<int>(caseId),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<String>(date),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Payment copyWith({
    int? id,
    int? caseId,
    String? kind,
    double? amount,
    String? date,
    Value<String?> note = const Value.absent(),
    String? createdAt,
  }) => Payment(
    id: id ?? this.id,
    caseId: caseId ?? this.caseId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  Payment copyWithCompanion(PaymentsCompanion data) {
    return Payment(
      id: data.id.present ? data.id.value : this.id,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Payment(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, caseId, kind, amount, date, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payment &&
          other.id == this.id &&
          other.caseId == this.caseId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class PaymentsCompanion extends UpdateCompanion<Payment> {
  final Value<int> id;
  final Value<int> caseId;
  final Value<String> kind;
  final Value<double> amount;
  final Value<String> date;
  final Value<String?> note;
  final Value<String> createdAt;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.caseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int caseId,
    this.kind = const Value.absent(),
    required double amount,
    required String date,
    this.note = const Value.absent(),
    required String createdAt,
  }) : caseId = Value(caseId),
       amount = Value(amount),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<Payment> custom({
    Expression<int>? id,
    Expression<int>? caseId,
    Expression<String>? kind,
    Expression<double>? amount,
    Expression<String>? date,
    Expression<String>? note,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caseId != null) 'case_id': caseId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? caseId,
    Value<String>? kind,
    Value<double>? amount,
    Value<String>? date,
    Value<String?>? note,
    Value<String>? createdAt,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CaseDeadlinesTable extends CaseDeadlines
    with TableInfo<$CaseDeadlinesTable, CaseDeadline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaseDeadlinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<int> caseId = GeneratedColumn<int>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id) ON DELETE CASCADE',
    ),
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
    defaultValue: const Constant('appeal'),
  );
  static const VerificationMeta _baseDateMeta = const VerificationMeta(
    'baseDate',
  );
  @override
  late final GeneratedColumn<String> baseDate = GeneratedColumn<String>(
    'base_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodLabelMeta = const VerificationMeta(
    'periodLabel',
  );
  @override
  late final GeneratedColumn<String> periodLabel = GeneratedColumn<String>(
    'period_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    caseId,
    title,
    kind,
    baseDate,
    dueDate,
    periodLabel,
    completed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'case_deadlines';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaseDeadline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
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
    if (data.containsKey('base_date')) {
      context.handle(
        _baseDateMeta,
        baseDate.isAcceptableOrUnknown(data['base_date']!, _baseDateMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('period_label')) {
      context.handle(
        _periodLabelMeta,
        periodLabel.isAcceptableOrUnknown(
          data['period_label']!,
          _periodLabelMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaseDeadline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaseDeadline(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}case_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      baseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_date'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      )!,
      periodLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_label'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CaseDeadlinesTable createAlias(String alias) {
    return $CaseDeadlinesTable(attachedDatabase, alias);
  }
}

class CaseDeadline extends DataClass implements Insertable<CaseDeadline> {
  final int id;
  final int caseId;
  final String title;
  final String kind;
  final String? baseDate;
  final String dueDate;
  final String? periodLabel;
  final bool completed;
  final String createdAt;
  const CaseDeadline({
    required this.id,
    required this.caseId,
    required this.title,
    required this.kind,
    this.baseDate,
    required this.dueDate,
    this.periodLabel,
    required this.completed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['case_id'] = Variable<int>(caseId);
    map['title'] = Variable<String>(title);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || baseDate != null) {
      map['base_date'] = Variable<String>(baseDate);
    }
    map['due_date'] = Variable<String>(dueDate);
    if (!nullToAbsent || periodLabel != null) {
      map['period_label'] = Variable<String>(periodLabel);
    }
    map['completed'] = Variable<bool>(completed);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CaseDeadlinesCompanion toCompanion(bool nullToAbsent) {
    return CaseDeadlinesCompanion(
      id: Value(id),
      caseId: Value(caseId),
      title: Value(title),
      kind: Value(kind),
      baseDate: baseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(baseDate),
      dueDate: Value(dueDate),
      periodLabel: periodLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(periodLabel),
      completed: Value(completed),
      createdAt: Value(createdAt),
    );
  }

  factory CaseDeadline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaseDeadline(
      id: serializer.fromJson<int>(json['id']),
      caseId: serializer.fromJson<int>(json['caseId']),
      title: serializer.fromJson<String>(json['title']),
      kind: serializer.fromJson<String>(json['kind']),
      baseDate: serializer.fromJson<String?>(json['baseDate']),
      dueDate: serializer.fromJson<String>(json['dueDate']),
      periodLabel: serializer.fromJson<String?>(json['periodLabel']),
      completed: serializer.fromJson<bool>(json['completed']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'caseId': serializer.toJson<int>(caseId),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(kind),
      'baseDate': serializer.toJson<String?>(baseDate),
      'dueDate': serializer.toJson<String>(dueDate),
      'periodLabel': serializer.toJson<String?>(periodLabel),
      'completed': serializer.toJson<bool>(completed),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CaseDeadline copyWith({
    int? id,
    int? caseId,
    String? title,
    String? kind,
    Value<String?> baseDate = const Value.absent(),
    String? dueDate,
    Value<String?> periodLabel = const Value.absent(),
    bool? completed,
    String? createdAt,
  }) => CaseDeadline(
    id: id ?? this.id,
    caseId: caseId ?? this.caseId,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    baseDate: baseDate.present ? baseDate.value : this.baseDate,
    dueDate: dueDate ?? this.dueDate,
    periodLabel: periodLabel.present ? periodLabel.value : this.periodLabel,
    completed: completed ?? this.completed,
    createdAt: createdAt ?? this.createdAt,
  );
  CaseDeadline copyWithCompanion(CaseDeadlinesCompanion data) {
    return CaseDeadline(
      id: data.id.present ? data.id.value : this.id,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      baseDate: data.baseDate.present ? data.baseDate.value : this.baseDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      periodLabel: data.periodLabel.present
          ? data.periodLabel.value
          : this.periodLabel,
      completed: data.completed.present ? data.completed.value : this.completed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaseDeadline(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('baseDate: $baseDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('periodLabel: $periodLabel, ')
          ..write('completed: $completed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    caseId,
    title,
    kind,
    baseDate,
    dueDate,
    periodLabel,
    completed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaseDeadline &&
          other.id == this.id &&
          other.caseId == this.caseId &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.baseDate == this.baseDate &&
          other.dueDate == this.dueDate &&
          other.periodLabel == this.periodLabel &&
          other.completed == this.completed &&
          other.createdAt == this.createdAt);
}

class CaseDeadlinesCompanion extends UpdateCompanion<CaseDeadline> {
  final Value<int> id;
  final Value<int> caseId;
  final Value<String> title;
  final Value<String> kind;
  final Value<String?> baseDate;
  final Value<String> dueDate;
  final Value<String?> periodLabel;
  final Value<bool> completed;
  final Value<String> createdAt;
  const CaseDeadlinesCompanion({
    this.id = const Value.absent(),
    this.caseId = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.baseDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.periodLabel = const Value.absent(),
    this.completed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CaseDeadlinesCompanion.insert({
    this.id = const Value.absent(),
    required int caseId,
    required String title,
    this.kind = const Value.absent(),
    this.baseDate = const Value.absent(),
    required String dueDate,
    this.periodLabel = const Value.absent(),
    this.completed = const Value.absent(),
    required String createdAt,
  }) : caseId = Value(caseId),
       title = Value(title),
       dueDate = Value(dueDate),
       createdAt = Value(createdAt);
  static Insertable<CaseDeadline> custom({
    Expression<int>? id,
    Expression<int>? caseId,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? baseDate,
    Expression<String>? dueDate,
    Expression<String>? periodLabel,
    Expression<bool>? completed,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (caseId != null) 'case_id': caseId,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (baseDate != null) 'base_date': baseDate,
      if (dueDate != null) 'due_date': dueDate,
      if (periodLabel != null) 'period_label': periodLabel,
      if (completed != null) 'completed': completed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CaseDeadlinesCompanion copyWith({
    Value<int>? id,
    Value<int>? caseId,
    Value<String>? title,
    Value<String>? kind,
    Value<String?>? baseDate,
    Value<String>? dueDate,
    Value<String?>? periodLabel,
    Value<bool>? completed,
    Value<String>? createdAt,
  }) {
    return CaseDeadlinesCompanion(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      baseDate: baseDate ?? this.baseDate,
      dueDate: dueDate ?? this.dueDate,
      periodLabel: periodLabel ?? this.periodLabel,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<int>(caseId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (baseDate.present) {
      map['base_date'] = Variable<String>(baseDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (periodLabel.present) {
      map['period_label'] = Variable<String>(periodLabel.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaseDeadlinesCompanion(')
          ..write('id: $id, ')
          ..write('caseId: $caseId, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('baseDate: $baseDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('periodLabel: $periodLabel, ')
          ..write('completed: $completed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  _$AppDatabase.connect(DatabaseConnection c) : super.connect(c);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CourtsTable courts = $CourtsTable(this);
  late final $CasesTable cases = $CasesTable(this);
  late final $HearingsTable hearings = $HearingsTable(this);
  late final $DocumentFoldersTable documentFolders = $DocumentFoldersTable(
    this,
  );
  late final $DocumentImagesTable documentImages = $DocumentImagesTable(this);
  late final $ActivityLogTable activityLog = $ActivityLogTable(this);
  late final $NotificationHistoryTable notificationHistory =
      $NotificationHistoryTable(this);
  late final $SyncedHearingsTable syncedHearings = $SyncedHearingsTable(this);
  late final $SyncLogsTable syncLogs = $SyncLogsTable(this);
  late final $CaseContactsTable caseContacts = $CaseContactsTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $CaseDeadlinesTable caseDeadlines = $CaseDeadlinesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    courts,
    cases,
    hearings,
    documentFolders,
    documentImages,
    activityLog,
    notificationHistory,
    syncedHearings,
    syncLogs,
    caseContacts,
    payments,
    caseDeadlines,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('hearings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_folders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('synced_hearings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('case_contacts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('case_deadlines', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CourtsTableCreateCompanionBuilder =
    CourtsCompanion Function({
      Value<int> id,
      required String name,
      required String hierarchy,
      Value<String?> city,
    });
typedef $$CourtsTableUpdateCompanionBuilder =
    CourtsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> hierarchy,
      Value<String?> city,
    });

final class $$CourtsTableReferences
    extends BaseReferences<_$AppDatabase, $CourtsTable, Court> {
  $$CourtsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CasesTable, List<Case>> _casesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cases,
    aliasName: $_aliasNameGenerator(db.courts.id, db.cases.courtId),
  );

  $$CasesTableProcessedTableManager get casesRefs {
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.courtId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_casesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CourtsTableFilterComposer
    extends Composer<_$AppDatabase, $CourtsTable> {
  $$CourtsTableFilterComposer({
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

  ColumnFilters<String> get hierarchy => $composableBuilder(
    column: $table.hierarchy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> casesRefs(
    Expression<bool> Function($$CasesTableFilterComposer f) f,
  ) {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.courtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CourtsTableOrderingComposer
    extends Composer<_$AppDatabase, $CourtsTable> {
  $$CourtsTableOrderingComposer({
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

  ColumnOrderings<String> get hierarchy => $composableBuilder(
    column: $table.hierarchy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CourtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CourtsTable> {
  $$CourtsTableAnnotationComposer({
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

  GeneratedColumn<String> get hierarchy =>
      $composableBuilder(column: $table.hierarchy, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  Expression<T> casesRefs<T extends Object>(
    Expression<T> Function($$CasesTableAnnotationComposer a) f,
  ) {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.courtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CourtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CourtsTable,
          Court,
          $$CourtsTableFilterComposer,
          $$CourtsTableOrderingComposer,
          $$CourtsTableAnnotationComposer,
          $$CourtsTableCreateCompanionBuilder,
          $$CourtsTableUpdateCompanionBuilder,
          (Court, $$CourtsTableReferences),
          Court,
          PrefetchHooks Function({bool casesRefs})
        > {
  $$CourtsTableTableManager(_$AppDatabase db, $CourtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> hierarchy = const Value.absent(),
                Value<String?> city = const Value.absent(),
              }) => CourtsCompanion(
                id: id,
                name: name,
                hierarchy: hierarchy,
                city: city,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String hierarchy,
                Value<String?> city = const Value.absent(),
              }) => CourtsCompanion.insert(
                id: id,
                name: name,
                hierarchy: hierarchy,
                city: city,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CourtsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({casesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (casesRefs) db.cases],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (casesRefs)
                    await $_getPrefetchedData<Court, $CourtsTable, Case>(
                      currentTable: table,
                      referencedTable: $$CourtsTableReferences._casesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CourtsTableReferences(db, table, p0).casesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.courtId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CourtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CourtsTable,
      Court,
      $$CourtsTableFilterComposer,
      $$CourtsTableOrderingComposer,
      $$CourtsTableAnnotationComposer,
      $$CourtsTableCreateCompanionBuilder,
      $$CourtsTableUpdateCompanionBuilder,
      (Court, $$CourtsTableReferences),
      Court,
      PrefetchHooks Function({bool casesRefs})
    >;
typedef $$CasesTableCreateCompanionBuilder =
    CasesCompanion Function({
      Value<int> id,
      required String title,
      Value<String?> caseType,
      Value<String> status,
      Value<String?> registrationNumber,
      Value<String?> dateFiled,
      Value<int?> courtId,
      Value<String?> bench,
      Value<String?> courtroomNumber,
      Value<String?> clientName,
      Value<String?> clientPhone,
      Value<String?> clientCnic,
      Value<String?> clientAddress,
      Value<String?> oppositeParty,
      Value<String?> oppositeCounsel,
      Value<String?> notes,
      Value<double?> feeAgreed,
      required String createdAt,
      required String updatedAt,
    });
typedef $$CasesTableUpdateCompanionBuilder =
    CasesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String?> caseType,
      Value<String> status,
      Value<String?> registrationNumber,
      Value<String?> dateFiled,
      Value<int?> courtId,
      Value<String?> bench,
      Value<String?> courtroomNumber,
      Value<String?> clientName,
      Value<String?> clientPhone,
      Value<String?> clientCnic,
      Value<String?> clientAddress,
      Value<String?> oppositeParty,
      Value<String?> oppositeCounsel,
      Value<String?> notes,
      Value<double?> feeAgreed,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

final class $$CasesTableReferences
    extends BaseReferences<_$AppDatabase, $CasesTable, Case> {
  $$CasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CourtsTable _courtIdTable(_$AppDatabase db) => db.courts.createAlias(
    $_aliasNameGenerator(db.cases.courtId, db.courts.id),
  );

  $$CourtsTableProcessedTableManager? get courtId {
    final $_column = $_itemColumn<int>('court_id');
    if ($_column == null) return null;
    final manager = $$CourtsTableTableManager(
      $_db,
      $_db.courts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_courtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$HearingsTable, List<Hearing>> _hearingsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.hearings,
    aliasName: $_aliasNameGenerator(db.cases.id, db.hearings.caseId),
  );

  $$HearingsTableProcessedTableManager get hearingsRefs {
    final manager = $$HearingsTableTableManager(
      $_db,
      $_db.hearings,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_hearingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentFoldersTable, List<DocumentFolder>>
  _documentFoldersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentFolders,
    aliasName: $_aliasNameGenerator(db.cases.id, db.documentFolders.caseId),
  );

  $$DocumentFoldersTableProcessedTableManager get documentFoldersRefs {
    final manager = $$DocumentFoldersTableTableManager(
      $_db,
      $_db.documentFolders,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentFoldersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivityLogTable, List<ActivityLogData>>
  _activityLogRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activityLog,
    aliasName: $_aliasNameGenerator(db.cases.id, db.activityLog.caseId),
  );

  $$ActivityLogTableProcessedTableManager get activityLogRefs {
    final manager = $$ActivityLogTableTableManager(
      $_db,
      $_db.activityLog,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_activityLogRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyncedHearingsTable, List<SyncedHearing>>
  _syncedHearingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syncedHearings,
    aliasName: $_aliasNameGenerator(
      db.cases.id,
      db.syncedHearings.linkedCaseId,
    ),
  );

  $$SyncedHearingsTableProcessedTableManager get syncedHearingsRefs {
    final manager = $$SyncedHearingsTableTableManager(
      $_db,
      $_db.syncedHearings,
    ).filter((f) => f.linkedCaseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncedHearingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CaseContactsTable, List<CaseContact>>
  _caseContactsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.caseContacts,
    aliasName: $_aliasNameGenerator(db.cases.id, db.caseContacts.caseId),
  );

  $$CaseContactsTableProcessedTableManager get caseContactsRefs {
    final manager = $$CaseContactsTableTableManager(
      $_db,
      $_db.caseContacts,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_caseContactsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: $_aliasNameGenerator(db.cases.id, db.payments.caseId),
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CaseDeadlinesTable, List<CaseDeadline>>
  _caseDeadlinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.caseDeadlines,
    aliasName: $_aliasNameGenerator(db.cases.id, db.caseDeadlines.caseId),
  );

  $$CaseDeadlinesTableProcessedTableManager get caseDeadlinesRefs {
    final manager = $$CaseDeadlinesTableTableManager(
      $_db,
      $_db.caseDeadlines,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_caseDeadlinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CasesTableFilterComposer extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caseType => $composableBuilder(
    column: $table.caseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateFiled => $composableBuilder(
    column: $table.dateFiled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bench => $composableBuilder(
    column: $table.bench,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courtroomNumber => $composableBuilder(
    column: $table.courtroomNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientName => $composableBuilder(
    column: $table.clientName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientPhone => $composableBuilder(
    column: $table.clientPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientCnic => $composableBuilder(
    column: $table.clientCnic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientAddress => $composableBuilder(
    column: $table.clientAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oppositeParty => $composableBuilder(
    column: $table.oppositeParty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oppositeCounsel => $composableBuilder(
    column: $table.oppositeCounsel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get feeAgreed => $composableBuilder(
    column: $table.feeAgreed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CourtsTableFilterComposer get courtId {
    final $$CourtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courtId,
      referencedTable: $db.courts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourtsTableFilterComposer(
            $db: $db,
            $table: $db.courts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> hearingsRefs(
    Expression<bool> Function($$HearingsTableFilterComposer f) f,
  ) {
    final $$HearingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.hearings,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HearingsTableFilterComposer(
            $db: $db,
            $table: $db.hearings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentFoldersRefs(
    Expression<bool> Function($$DocumentFoldersTableFilterComposer f) f,
  ) {
    final $$DocumentFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentFolders,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentFoldersTableFilterComposer(
            $db: $db,
            $table: $db.documentFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activityLogRefs(
    Expression<bool> Function($$ActivityLogTableFilterComposer f) f,
  ) {
    final $$ActivityLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLog,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogTableFilterComposer(
            $db: $db,
            $table: $db.activityLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syncedHearingsRefs(
    Expression<bool> Function($$SyncedHearingsTableFilterComposer f) f,
  ) {
    final $$SyncedHearingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncedHearings,
      getReferencedColumn: (t) => t.linkedCaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncedHearingsTableFilterComposer(
            $db: $db,
            $table: $db.syncedHearings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> caseContactsRefs(
    Expression<bool> Function($$CaseContactsTableFilterComposer f) f,
  ) {
    final $$CaseContactsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseContacts,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseContactsTableFilterComposer(
            $db: $db,
            $table: $db.caseContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> caseDeadlinesRefs(
    Expression<bool> Function($$CaseDeadlinesTableFilterComposer f) f,
  ) {
    final $$CaseDeadlinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseDeadlines,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseDeadlinesTableFilterComposer(
            $db: $db,
            $table: $db.caseDeadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CasesTableOrderingComposer
    extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caseType => $composableBuilder(
    column: $table.caseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateFiled => $composableBuilder(
    column: $table.dateFiled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bench => $composableBuilder(
    column: $table.bench,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courtroomNumber => $composableBuilder(
    column: $table.courtroomNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientName => $composableBuilder(
    column: $table.clientName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientPhone => $composableBuilder(
    column: $table.clientPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientCnic => $composableBuilder(
    column: $table.clientCnic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientAddress => $composableBuilder(
    column: $table.clientAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oppositeParty => $composableBuilder(
    column: $table.oppositeParty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oppositeCounsel => $composableBuilder(
    column: $table.oppositeCounsel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get feeAgreed => $composableBuilder(
    column: $table.feeAgreed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CourtsTableOrderingComposer get courtId {
    final $$CourtsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courtId,
      referencedTable: $db.courts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourtsTableOrderingComposer(
            $db: $db,
            $table: $db.courts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get caseType =>
      $composableBuilder(column: $table.caseType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dateFiled =>
      $composableBuilder(column: $table.dateFiled, builder: (column) => column);

  GeneratedColumn<String> get bench =>
      $composableBuilder(column: $table.bench, builder: (column) => column);

  GeneratedColumn<String> get courtroomNumber => $composableBuilder(
    column: $table.courtroomNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientName => $composableBuilder(
    column: $table.clientName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientPhone => $composableBuilder(
    column: $table.clientPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientCnic => $composableBuilder(
    column: $table.clientCnic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientAddress => $composableBuilder(
    column: $table.clientAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oppositeParty => $composableBuilder(
    column: $table.oppositeParty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oppositeCounsel => $composableBuilder(
    column: $table.oppositeCounsel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get feeAgreed =>
      $composableBuilder(column: $table.feeAgreed, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CourtsTableAnnotationComposer get courtId {
    final $$CourtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courtId,
      referencedTable: $db.courts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourtsTableAnnotationComposer(
            $db: $db,
            $table: $db.courts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> hearingsRefs<T extends Object>(
    Expression<T> Function($$HearingsTableAnnotationComposer a) f,
  ) {
    final $$HearingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.hearings,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HearingsTableAnnotationComposer(
            $db: $db,
            $table: $db.hearings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentFoldersRefs<T extends Object>(
    Expression<T> Function($$DocumentFoldersTableAnnotationComposer a) f,
  ) {
    final $$DocumentFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentFolders,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.documentFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activityLogRefs<T extends Object>(
    Expression<T> Function($$ActivityLogTableAnnotationComposer a) f,
  ) {
    final $$ActivityLogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLog,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogTableAnnotationComposer(
            $db: $db,
            $table: $db.activityLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syncedHearingsRefs<T extends Object>(
    Expression<T> Function($$SyncedHearingsTableAnnotationComposer a) f,
  ) {
    final $$SyncedHearingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncedHearings,
      getReferencedColumn: (t) => t.linkedCaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncedHearingsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncedHearings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> caseContactsRefs<T extends Object>(
    Expression<T> Function($$CaseContactsTableAnnotationComposer a) f,
  ) {
    final $$CaseContactsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseContacts,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseContactsTableAnnotationComposer(
            $db: $db,
            $table: $db.caseContacts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> caseDeadlinesRefs<T extends Object>(
    Expression<T> Function($$CaseDeadlinesTableAnnotationComposer a) f,
  ) {
    final $$CaseDeadlinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseDeadlines,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseDeadlinesTableAnnotationComposer(
            $db: $db,
            $table: $db.caseDeadlines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CasesTable,
          Case,
          $$CasesTableFilterComposer,
          $$CasesTableOrderingComposer,
          $$CasesTableAnnotationComposer,
          $$CasesTableCreateCompanionBuilder,
          $$CasesTableUpdateCompanionBuilder,
          (Case, $$CasesTableReferences),
          Case,
          PrefetchHooks Function({
            bool courtId,
            bool hearingsRefs,
            bool documentFoldersRefs,
            bool activityLogRefs,
            bool syncedHearingsRefs,
            bool caseContactsRefs,
            bool paymentsRefs,
            bool caseDeadlinesRefs,
          })
        > {
  $$CasesTableTableManager(_$AppDatabase db, $CasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> caseType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> registrationNumber = const Value.absent(),
                Value<String?> dateFiled = const Value.absent(),
                Value<int?> courtId = const Value.absent(),
                Value<String?> bench = const Value.absent(),
                Value<String?> courtroomNumber = const Value.absent(),
                Value<String?> clientName = const Value.absent(),
                Value<String?> clientPhone = const Value.absent(),
                Value<String?> clientCnic = const Value.absent(),
                Value<String?> clientAddress = const Value.absent(),
                Value<String?> oppositeParty = const Value.absent(),
                Value<String?> oppositeCounsel = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> feeAgreed = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => CasesCompanion(
                id: id,
                title: title,
                caseType: caseType,
                status: status,
                registrationNumber: registrationNumber,
                dateFiled: dateFiled,
                courtId: courtId,
                bench: bench,
                courtroomNumber: courtroomNumber,
                clientName: clientName,
                clientPhone: clientPhone,
                clientCnic: clientCnic,
                clientAddress: clientAddress,
                oppositeParty: oppositeParty,
                oppositeCounsel: oppositeCounsel,
                notes: notes,
                feeAgreed: feeAgreed,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> caseType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> registrationNumber = const Value.absent(),
                Value<String?> dateFiled = const Value.absent(),
                Value<int?> courtId = const Value.absent(),
                Value<String?> bench = const Value.absent(),
                Value<String?> courtroomNumber = const Value.absent(),
                Value<String?> clientName = const Value.absent(),
                Value<String?> clientPhone = const Value.absent(),
                Value<String?> clientCnic = const Value.absent(),
                Value<String?> clientAddress = const Value.absent(),
                Value<String?> oppositeParty = const Value.absent(),
                Value<String?> oppositeCounsel = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> feeAgreed = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => CasesCompanion.insert(
                id: id,
                title: title,
                caseType: caseType,
                status: status,
                registrationNumber: registrationNumber,
                dateFiled: dateFiled,
                courtId: courtId,
                bench: bench,
                courtroomNumber: courtroomNumber,
                clientName: clientName,
                clientPhone: clientPhone,
                clientCnic: clientCnic,
                clientAddress: clientAddress,
                oppositeParty: oppositeParty,
                oppositeCounsel: oppositeCounsel,
                notes: notes,
                feeAgreed: feeAgreed,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CasesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                courtId = false,
                hearingsRefs = false,
                documentFoldersRefs = false,
                activityLogRefs = false,
                syncedHearingsRefs = false,
                caseContactsRefs = false,
                paymentsRefs = false,
                caseDeadlinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (hearingsRefs) db.hearings,
                    if (documentFoldersRefs) db.documentFolders,
                    if (activityLogRefs) db.activityLog,
                    if (syncedHearingsRefs) db.syncedHearings,
                    if (caseContactsRefs) db.caseContacts,
                    if (paymentsRefs) db.payments,
                    if (caseDeadlinesRefs) db.caseDeadlines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (courtId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.courtId,
                                    referencedTable: $$CasesTableReferences
                                        ._courtIdTable(db),
                                    referencedColumn: $$CasesTableReferences
                                        ._courtIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (hearingsRefs)
                        await $_getPrefetchedData<Case, $CasesTable, Hearing>(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._hearingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).hearingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (documentFoldersRefs)
                        await $_getPrefetchedData<
                          Case,
                          $CasesTable,
                          DocumentFolder
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._documentFoldersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentFoldersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (activityLogRefs)
                        await $_getPrefetchedData<
                          Case,
                          $CasesTable,
                          ActivityLogData
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._activityLogRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).activityLogRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (syncedHearingsRefs)
                        await $_getPrefetchedData<
                          Case,
                          $CasesTable,
                          SyncedHearing
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._syncedHearingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).syncedHearingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.linkedCaseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (caseContactsRefs)
                        await $_getPrefetchedData<
                          Case,
                          $CasesTable,
                          CaseContact
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._caseContactsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).caseContactsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedData<Case, $CasesTable, Payment>(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (caseDeadlinesRefs)
                        await $_getPrefetchedData<
                          Case,
                          $CasesTable,
                          CaseDeadline
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._caseDeadlinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).caseDeadlinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.caseId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CasesTable,
      Case,
      $$CasesTableFilterComposer,
      $$CasesTableOrderingComposer,
      $$CasesTableAnnotationComposer,
      $$CasesTableCreateCompanionBuilder,
      $$CasesTableUpdateCompanionBuilder,
      (Case, $$CasesTableReferences),
      Case,
      PrefetchHooks Function({
        bool courtId,
        bool hearingsRefs,
        bool documentFoldersRefs,
        bool activityLogRefs,
        bool syncedHearingsRefs,
        bool caseContactsRefs,
        bool paymentsRefs,
        bool caseDeadlinesRefs,
      })
    >;
typedef $$HearingsTableCreateCompanionBuilder =
    HearingsCompanion Function({
      Value<int> id,
      required int caseId,
      required String hearingDate,
      Value<String?> hearingTime,
      Value<String?> purpose,
      Value<String?> outcome,
      Value<String?> notes,
    });
typedef $$HearingsTableUpdateCompanionBuilder =
    HearingsCompanion Function({
      Value<int> id,
      Value<int> caseId,
      Value<String> hearingDate,
      Value<String?> hearingTime,
      Value<String?> purpose,
      Value<String?> outcome,
      Value<String?> notes,
    });

final class $$HearingsTableReferences
    extends BaseReferences<_$AppDatabase, $HearingsTable, Hearing> {
  $$HearingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.hearings.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<int>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HearingsTableFilterComposer
    extends Composer<_$AppDatabase, $HearingsTable> {
  $$HearingsTableFilterComposer({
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

  ColumnFilters<String> get hearingDate => $composableBuilder(
    column: $table.hearingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hearingTime => $composableBuilder(
    column: $table.hearingTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HearingsTableOrderingComposer
    extends Composer<_$AppDatabase, $HearingsTable> {
  $$HearingsTableOrderingComposer({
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

  ColumnOrderings<String> get hearingDate => $composableBuilder(
    column: $table.hearingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hearingTime => $composableBuilder(
    column: $table.hearingTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HearingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HearingsTable> {
  $$HearingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get hearingDate => $composableBuilder(
    column: $table.hearingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hearingTime => $composableBuilder(
    column: $table.hearingTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HearingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HearingsTable,
          Hearing,
          $$HearingsTableFilterComposer,
          $$HearingsTableOrderingComposer,
          $$HearingsTableAnnotationComposer,
          $$HearingsTableCreateCompanionBuilder,
          $$HearingsTableUpdateCompanionBuilder,
          (Hearing, $$HearingsTableReferences),
          Hearing,
          PrefetchHooks Function({bool caseId})
        > {
  $$HearingsTableTableManager(_$AppDatabase db, $HearingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HearingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HearingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HearingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caseId = const Value.absent(),
                Value<String> hearingDate = const Value.absent(),
                Value<String?> hearingTime = const Value.absent(),
                Value<String?> purpose = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => HearingsCompanion(
                id: id,
                caseId: caseId,
                hearingDate: hearingDate,
                hearingTime: hearingTime,
                purpose: purpose,
                outcome: outcome,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caseId,
                required String hearingDate,
                Value<String?> hearingTime = const Value.absent(),
                Value<String?> purpose = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => HearingsCompanion.insert(
                id: id,
                caseId: caseId,
                hearingDate: hearingDate,
                hearingTime: hearingTime,
                purpose: purpose,
                outcome: outcome,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HearingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({caseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (caseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.caseId,
                                referencedTable: $$HearingsTableReferences
                                    ._caseIdTable(db),
                                referencedColumn: $$HearingsTableReferences
                                    ._caseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HearingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HearingsTable,
      Hearing,
      $$HearingsTableFilterComposer,
      $$HearingsTableOrderingComposer,
      $$HearingsTableAnnotationComposer,
      $$HearingsTableCreateCompanionBuilder,
      $$HearingsTableUpdateCompanionBuilder,
      (Hearing, $$HearingsTableReferences),
      Hearing,
      PrefetchHooks Function({bool caseId})
    >;
typedef $$DocumentFoldersTableCreateCompanionBuilder =
    DocumentFoldersCompanion Function({
      Value<int> id,
      required int caseId,
      required String name,
      required String createdAt,
    });
typedef $$DocumentFoldersTableUpdateCompanionBuilder =
    DocumentFoldersCompanion Function({
      Value<int> id,
      Value<int> caseId,
      Value<String> name,
      Value<String> createdAt,
    });

final class $$DocumentFoldersTableReferences
    extends
        BaseReferences<_$AppDatabase, $DocumentFoldersTable, DocumentFolder> {
  $$DocumentFoldersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.documentFolders.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<int>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DocumentImagesTable, List<DocumentImage>>
  _documentImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentImages,
    aliasName: $_aliasNameGenerator(
      db.documentFolders.id,
      db.documentImages.folderId,
    ),
  );

  $$DocumentImagesTableProcessedTableManager get documentImagesRefs {
    final manager = $$DocumentImagesTableTableManager(
      $_db,
      $_db.documentImages,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentFoldersTable> {
  $$DocumentFoldersTableFilterComposer({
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

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentImagesRefs(
    Expression<bool> Function($$DocumentImagesTableFilterComposer f) f,
  ) {
    final $$DocumentImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentImages,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentImagesTableFilterComposer(
            $db: $db,
            $table: $db.documentImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentFoldersTable> {
  $$DocumentFoldersTableOrderingComposer({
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

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentFoldersTable> {
  $$DocumentFoldersTableAnnotationComposer({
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

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentImagesRefs<T extends Object>(
    Expression<T> Function($$DocumentImagesTableAnnotationComposer a) f,
  ) {
    final $$DocumentImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentImages,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.documentImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentFoldersTable,
          DocumentFolder,
          $$DocumentFoldersTableFilterComposer,
          $$DocumentFoldersTableOrderingComposer,
          $$DocumentFoldersTableAnnotationComposer,
          $$DocumentFoldersTableCreateCompanionBuilder,
          $$DocumentFoldersTableUpdateCompanionBuilder,
          (DocumentFolder, $$DocumentFoldersTableReferences),
          DocumentFolder,
          PrefetchHooks Function({bool caseId, bool documentImagesRefs})
        > {
  $$DocumentFoldersTableTableManager(
    _$AppDatabase db,
    $DocumentFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => DocumentFoldersCompanion(
                id: id,
                caseId: caseId,
                name: name,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caseId,
                required String name,
                required String createdAt,
              }) => DocumentFoldersCompanion.insert(
                id: id,
                caseId: caseId,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DocumentFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({caseId = false, documentImagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentImagesRefs) db.documentImages,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (caseId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.caseId,
                                    referencedTable:
                                        $$DocumentFoldersTableReferences
                                            ._caseIdTable(db),
                                    referencedColumn:
                                        $$DocumentFoldersTableReferences
                                            ._caseIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentImagesRefs)
                        await $_getPrefetchedData<
                          DocumentFolder,
                          $DocumentFoldersTable,
                          DocumentImage
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentFoldersTableReferences
                              ._documentImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentFoldersTableReferences(
                                db,
                                table,
                                p0,
                              ).documentImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.folderId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DocumentFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentFoldersTable,
      DocumentFolder,
      $$DocumentFoldersTableFilterComposer,
      $$DocumentFoldersTableOrderingComposer,
      $$DocumentFoldersTableAnnotationComposer,
      $$DocumentFoldersTableCreateCompanionBuilder,
      $$DocumentFoldersTableUpdateCompanionBuilder,
      (DocumentFolder, $$DocumentFoldersTableReferences),
      DocumentFolder,
      PrefetchHooks Function({bool caseId, bool documentImagesRefs})
    >;
typedef $$DocumentImagesTableCreateCompanionBuilder =
    DocumentImagesCompanion Function({
      Value<int> id,
      required int folderId,
      required String filePath,
      Value<int> sortOrder,
      required String addedAt,
    });
typedef $$DocumentImagesTableUpdateCompanionBuilder =
    DocumentImagesCompanion Function({
      Value<int> id,
      Value<int> folderId,
      Value<String> filePath,
      Value<int> sortOrder,
      Value<String> addedAt,
    });

final class $$DocumentImagesTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentImagesTable, DocumentImage> {
  $$DocumentImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentFoldersTable _folderIdTable(_$AppDatabase db) =>
      db.documentFolders.createAlias(
        $_aliasNameGenerator(db.documentImages.folderId, db.documentFolders.id),
      );

  $$DocumentFoldersTableProcessedTableManager get folderId {
    final $_column = $_itemColumn<int>('folder_id')!;

    final manager = $$DocumentFoldersTableTableManager(
      $_db,
      $_db.documentFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentImagesTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentImagesTable> {
  $$DocumentImagesTableFilterComposer({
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

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentFoldersTableFilterComposer get folderId {
    final $$DocumentFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.documentFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentFoldersTableFilterComposer(
            $db: $db,
            $table: $db.documentFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentImagesTable> {
  $$DocumentImagesTableOrderingComposer({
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

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentFoldersTableOrderingComposer get folderId {
    final $$DocumentFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.documentFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.documentFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentImagesTable> {
  $$DocumentImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$DocumentFoldersTableAnnotationComposer get folderId {
    final $$DocumentFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.documentFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.documentFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentImagesTable,
          DocumentImage,
          $$DocumentImagesTableFilterComposer,
          $$DocumentImagesTableOrderingComposer,
          $$DocumentImagesTableAnnotationComposer,
          $$DocumentImagesTableCreateCompanionBuilder,
          $$DocumentImagesTableUpdateCompanionBuilder,
          (DocumentImage, $$DocumentImagesTableReferences),
          DocumentImage,
          PrefetchHooks Function({bool folderId})
        > {
  $$DocumentImagesTableTableManager(
    _$AppDatabase db,
    $DocumentImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> folderId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> addedAt = const Value.absent(),
              }) => DocumentImagesCompanion(
                id: id,
                folderId: folderId,
                filePath: filePath,
                sortOrder: sortOrder,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int folderId,
                required String filePath,
                Value<int> sortOrder = const Value.absent(),
                required String addedAt,
              }) => DocumentImagesCompanion.insert(
                id: id,
                folderId: folderId,
                filePath: filePath,
                sortOrder: sortOrder,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DocumentImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({folderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (folderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.folderId,
                                referencedTable: $$DocumentImagesTableReferences
                                    ._folderIdTable(db),
                                referencedColumn:
                                    $$DocumentImagesTableReferences
                                        ._folderIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DocumentImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentImagesTable,
      DocumentImage,
      $$DocumentImagesTableFilterComposer,
      $$DocumentImagesTableOrderingComposer,
      $$DocumentImagesTableAnnotationComposer,
      $$DocumentImagesTableCreateCompanionBuilder,
      $$DocumentImagesTableUpdateCompanionBuilder,
      (DocumentImage, $$DocumentImagesTableReferences),
      DocumentImage,
      PrefetchHooks Function({bool folderId})
    >;
typedef $$ActivityLogTableCreateCompanionBuilder =
    ActivityLogCompanion Function({
      Value<int> id,
      required String type,
      Value<int?> caseId,
      Value<int?> hearingId,
      required String title,
      required String createdAt,
    });
typedef $$ActivityLogTableUpdateCompanionBuilder =
    ActivityLogCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<int?> caseId,
      Value<int?> hearingId,
      Value<String> title,
      Value<String> createdAt,
    });

final class $$ActivityLogTableReferences
    extends BaseReferences<_$AppDatabase, $ActivityLogTable, ActivityLogData> {
  $$ActivityLogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.activityLog.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager? get caseId {
    final $_column = $_itemColumn<int>('case_id');
    if ($_column == null) return null;
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityLogTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hearingId => $composableBuilder(
    column: $table.hearingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hearingId => $composableBuilder(
    column: $table.hearingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get hearingId =>
      $composableBuilder(column: $table.hearingId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogTable,
          ActivityLogData,
          $$ActivityLogTableFilterComposer,
          $$ActivityLogTableOrderingComposer,
          $$ActivityLogTableAnnotationComposer,
          $$ActivityLogTableCreateCompanionBuilder,
          $$ActivityLogTableUpdateCompanionBuilder,
          (ActivityLogData, $$ActivityLogTableReferences),
          ActivityLogData,
          PrefetchHooks Function({bool caseId})
        > {
  $$ActivityLogTableTableManager(_$AppDatabase db, $ActivityLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> caseId = const Value.absent(),
                Value<int?> hearingId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => ActivityLogCompanion(
                id: id,
                type: type,
                caseId: caseId,
                hearingId: hearingId,
                title: title,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                Value<int?> caseId = const Value.absent(),
                Value<int?> hearingId = const Value.absent(),
                required String title,
                required String createdAt,
              }) => ActivityLogCompanion.insert(
                id: id,
                type: type,
                caseId: caseId,
                hearingId: hearingId,
                title: title,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActivityLogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({caseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (caseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.caseId,
                                referencedTable: $$ActivityLogTableReferences
                                    ._caseIdTable(db),
                                referencedColumn: $$ActivityLogTableReferences
                                    ._caseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivityLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogTable,
      ActivityLogData,
      $$ActivityLogTableFilterComposer,
      $$ActivityLogTableOrderingComposer,
      $$ActivityLogTableAnnotationComposer,
      $$ActivityLogTableCreateCompanionBuilder,
      $$ActivityLogTableUpdateCompanionBuilder,
      (ActivityLogData, $$ActivityLogTableReferences),
      ActivityLogData,
      PrefetchHooks Function({bool caseId})
    >;
typedef $$NotificationHistoryTableCreateCompanionBuilder =
    NotificationHistoryCompanion Function({
      Value<int> id,
      required String triggeredAt,
      required String summary,
    });
typedef $$NotificationHistoryTableUpdateCompanionBuilder =
    NotificationHistoryCompanion Function({
      Value<int> id,
      Value<String> triggeredAt,
      Value<String> summary,
    });

class $$NotificationHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableFilterComposer({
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

  ColumnFilters<String> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationHistoryTable> {
  $$NotificationHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);
}

class $$NotificationHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationHistoryTable,
          NotificationHistoryData,
          $$NotificationHistoryTableFilterComposer,
          $$NotificationHistoryTableOrderingComposer,
          $$NotificationHistoryTableAnnotationComposer,
          $$NotificationHistoryTableCreateCompanionBuilder,
          $$NotificationHistoryTableUpdateCompanionBuilder,
          (
            NotificationHistoryData,
            BaseReferences<
              _$AppDatabase,
              $NotificationHistoryTable,
              NotificationHistoryData
            >,
          ),
          NotificationHistoryData,
          PrefetchHooks Function()
        > {
  $$NotificationHistoryTableTableManager(
    _$AppDatabase db,
    $NotificationHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> triggeredAt = const Value.absent(),
                Value<String> summary = const Value.absent(),
              }) => NotificationHistoryCompanion(
                id: id,
                triggeredAt: triggeredAt,
                summary: summary,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String triggeredAt,
                required String summary,
              }) => NotificationHistoryCompanion.insert(
                id: id,
                triggeredAt: triggeredAt,
                summary: summary,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationHistoryTable,
      NotificationHistoryData,
      $$NotificationHistoryTableFilterComposer,
      $$NotificationHistoryTableOrderingComposer,
      $$NotificationHistoryTableAnnotationComposer,
      $$NotificationHistoryTableCreateCompanionBuilder,
      $$NotificationHistoryTableUpdateCompanionBuilder,
      (
        NotificationHistoryData,
        BaseReferences<
          _$AppDatabase,
          $NotificationHistoryTable,
          NotificationHistoryData
        >,
      ),
      NotificationHistoryData,
      PrefetchHooks Function()
    >;
typedef $$SyncedHearingsTableCreateCompanionBuilder =
    SyncedHearingsCompanion Function({
      Value<int> id,
      required String source,
      required String caseTitle,
      Value<String?> caseNumber,
      Value<String?> courtName,
      Value<String?> judgeName,
      Value<String?> nextHearingDate,
      Value<String?> previousHearingDate,
      Value<String?> nextHearingPurpose,
      Value<String?> lastOutcome,
      Value<String?> firNumber,
      Value<String?> offence,
      Value<String?> policeStation,
      Value<String?> partyName,
      Value<String?> lawyerName,
      Value<String?> judgmentDate,
      Value<String?> judgmentUrl,
      Value<int?> linkedCaseId,
      required String firstSeenAt,
      required String lastSeenAt,
      Value<bool> dateChanged,
    });
typedef $$SyncedHearingsTableUpdateCompanionBuilder =
    SyncedHearingsCompanion Function({
      Value<int> id,
      Value<String> source,
      Value<String> caseTitle,
      Value<String?> caseNumber,
      Value<String?> courtName,
      Value<String?> judgeName,
      Value<String?> nextHearingDate,
      Value<String?> previousHearingDate,
      Value<String?> nextHearingPurpose,
      Value<String?> lastOutcome,
      Value<String?> firNumber,
      Value<String?> offence,
      Value<String?> policeStation,
      Value<String?> partyName,
      Value<String?> lawyerName,
      Value<String?> judgmentDate,
      Value<String?> judgmentUrl,
      Value<int?> linkedCaseId,
      Value<String> firstSeenAt,
      Value<String> lastSeenAt,
      Value<bool> dateChanged,
    });

final class $$SyncedHearingsTableReferences
    extends BaseReferences<_$AppDatabase, $SyncedHearingsTable, SyncedHearing> {
  $$SyncedHearingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CasesTable _linkedCaseIdTable(_$AppDatabase db) =>
      db.cases.createAlias(
        $_aliasNameGenerator(db.syncedHearings.linkedCaseId, db.cases.id),
      );

  $$CasesTableProcessedTableManager? get linkedCaseId {
    final $_column = $_itemColumn<int>('linked_case_id');
    if ($_column == null) return null;
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedCaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SyncedHearingsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncedHearingsTable> {
  $$SyncedHearingsTableFilterComposer({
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caseTitle => $composableBuilder(
    column: $table.caseTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caseNumber => $composableBuilder(
    column: $table.caseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courtName => $composableBuilder(
    column: $table.courtName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get judgeName => $composableBuilder(
    column: $table.judgeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextHearingDate => $composableBuilder(
    column: $table.nextHearingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousHearingDate => $composableBuilder(
    column: $table.previousHearingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextHearingPurpose => $composableBuilder(
    column: $table.nextHearingPurpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastOutcome => $composableBuilder(
    column: $table.lastOutcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firNumber => $composableBuilder(
    column: $table.firNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offence => $composableBuilder(
    column: $table.offence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get policeStation => $composableBuilder(
    column: $table.policeStation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partyName => $composableBuilder(
    column: $table.partyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lawyerName => $composableBuilder(
    column: $table.lawyerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get judgmentDate => $composableBuilder(
    column: $table.judgmentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get judgmentUrl => $composableBuilder(
    column: $table.judgmentUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dateChanged => $composableBuilder(
    column: $table.dateChanged,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get linkedCaseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedCaseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncedHearingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncedHearingsTable> {
  $$SyncedHearingsTableOrderingComposer({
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caseTitle => $composableBuilder(
    column: $table.caseTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caseNumber => $composableBuilder(
    column: $table.caseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courtName => $composableBuilder(
    column: $table.courtName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get judgeName => $composableBuilder(
    column: $table.judgeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextHearingDate => $composableBuilder(
    column: $table.nextHearingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousHearingDate => $composableBuilder(
    column: $table.previousHearingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextHearingPurpose => $composableBuilder(
    column: $table.nextHearingPurpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastOutcome => $composableBuilder(
    column: $table.lastOutcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firNumber => $composableBuilder(
    column: $table.firNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offence => $composableBuilder(
    column: $table.offence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policeStation => $composableBuilder(
    column: $table.policeStation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partyName => $composableBuilder(
    column: $table.partyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lawyerName => $composableBuilder(
    column: $table.lawyerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get judgmentDate => $composableBuilder(
    column: $table.judgmentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get judgmentUrl => $composableBuilder(
    column: $table.judgmentUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dateChanged => $composableBuilder(
    column: $table.dateChanged,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get linkedCaseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedCaseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncedHearingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncedHearingsTable> {
  $$SyncedHearingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get caseTitle =>
      $composableBuilder(column: $table.caseTitle, builder: (column) => column);

  GeneratedColumn<String> get caseNumber => $composableBuilder(
    column: $table.caseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courtName =>
      $composableBuilder(column: $table.courtName, builder: (column) => column);

  GeneratedColumn<String> get judgeName =>
      $composableBuilder(column: $table.judgeName, builder: (column) => column);

  GeneratedColumn<String> get nextHearingDate => $composableBuilder(
    column: $table.nextHearingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousHearingDate => $composableBuilder(
    column: $table.previousHearingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nextHearingPurpose => $composableBuilder(
    column: $table.nextHearingPurpose,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastOutcome => $composableBuilder(
    column: $table.lastOutcome,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firNumber =>
      $composableBuilder(column: $table.firNumber, builder: (column) => column);

  GeneratedColumn<String> get offence =>
      $composableBuilder(column: $table.offence, builder: (column) => column);

  GeneratedColumn<String> get policeStation => $composableBuilder(
    column: $table.policeStation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partyName =>
      $composableBuilder(column: $table.partyName, builder: (column) => column);

  GeneratedColumn<String> get lawyerName => $composableBuilder(
    column: $table.lawyerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get judgmentDate => $composableBuilder(
    column: $table.judgmentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get judgmentUrl => $composableBuilder(
    column: $table.judgmentUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dateChanged => $composableBuilder(
    column: $table.dateChanged,
    builder: (column) => column,
  );

  $$CasesTableAnnotationComposer get linkedCaseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedCaseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncedHearingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncedHearingsTable,
          SyncedHearing,
          $$SyncedHearingsTableFilterComposer,
          $$SyncedHearingsTableOrderingComposer,
          $$SyncedHearingsTableAnnotationComposer,
          $$SyncedHearingsTableCreateCompanionBuilder,
          $$SyncedHearingsTableUpdateCompanionBuilder,
          (SyncedHearing, $$SyncedHearingsTableReferences),
          SyncedHearing,
          PrefetchHooks Function({bool linkedCaseId})
        > {
  $$SyncedHearingsTableTableManager(
    _$AppDatabase db,
    $SyncedHearingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncedHearingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncedHearingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncedHearingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> caseTitle = const Value.absent(),
                Value<String?> caseNumber = const Value.absent(),
                Value<String?> courtName = const Value.absent(),
                Value<String?> judgeName = const Value.absent(),
                Value<String?> nextHearingDate = const Value.absent(),
                Value<String?> previousHearingDate = const Value.absent(),
                Value<String?> nextHearingPurpose = const Value.absent(),
                Value<String?> lastOutcome = const Value.absent(),
                Value<String?> firNumber = const Value.absent(),
                Value<String?> offence = const Value.absent(),
                Value<String?> policeStation = const Value.absent(),
                Value<String?> partyName = const Value.absent(),
                Value<String?> lawyerName = const Value.absent(),
                Value<String?> judgmentDate = const Value.absent(),
                Value<String?> judgmentUrl = const Value.absent(),
                Value<int?> linkedCaseId = const Value.absent(),
                Value<String> firstSeenAt = const Value.absent(),
                Value<String> lastSeenAt = const Value.absent(),
                Value<bool> dateChanged = const Value.absent(),
              }) => SyncedHearingsCompanion(
                id: id,
                source: source,
                caseTitle: caseTitle,
                caseNumber: caseNumber,
                courtName: courtName,
                judgeName: judgeName,
                nextHearingDate: nextHearingDate,
                previousHearingDate: previousHearingDate,
                nextHearingPurpose: nextHearingPurpose,
                lastOutcome: lastOutcome,
                firNumber: firNumber,
                offence: offence,
                policeStation: policeStation,
                partyName: partyName,
                lawyerName: lawyerName,
                judgmentDate: judgmentDate,
                judgmentUrl: judgmentUrl,
                linkedCaseId: linkedCaseId,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                dateChanged: dateChanged,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String caseTitle,
                Value<String?> caseNumber = const Value.absent(),
                Value<String?> courtName = const Value.absent(),
                Value<String?> judgeName = const Value.absent(),
                Value<String?> nextHearingDate = const Value.absent(),
                Value<String?> previousHearingDate = const Value.absent(),
                Value<String?> nextHearingPurpose = const Value.absent(),
                Value<String?> lastOutcome = const Value.absent(),
                Value<String?> firNumber = const Value.absent(),
                Value<String?> offence = const Value.absent(),
                Value<String?> policeStation = const Value.absent(),
                Value<String?> partyName = const Value.absent(),
                Value<String?> lawyerName = const Value.absent(),
                Value<String?> judgmentDate = const Value.absent(),
                Value<String?> judgmentUrl = const Value.absent(),
                Value<int?> linkedCaseId = const Value.absent(),
                required String firstSeenAt,
                required String lastSeenAt,
                Value<bool> dateChanged = const Value.absent(),
              }) => SyncedHearingsCompanion.insert(
                id: id,
                source: source,
                caseTitle: caseTitle,
                caseNumber: caseNumber,
                courtName: courtName,
                judgeName: judgeName,
                nextHearingDate: nextHearingDate,
                previousHearingDate: previousHearingDate,
                nextHearingPurpose: nextHearingPurpose,
                lastOutcome: lastOutcome,
                firNumber: firNumber,
                offence: offence,
                policeStation: policeStation,
                partyName: partyName,
                lawyerName: lawyerName,
                judgmentDate: judgmentDate,
                judgmentUrl: judgmentUrl,
                linkedCaseId: linkedCaseId,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                dateChanged: dateChanged,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SyncedHearingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({linkedCaseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (linkedCaseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.linkedCaseId,
                                referencedTable: $$SyncedHearingsTableReferences
                                    ._linkedCaseIdTable(db),
                                referencedColumn:
                                    $$SyncedHearingsTableReferences
                                        ._linkedCaseIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SyncedHearingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncedHearingsTable,
      SyncedHearing,
      $$SyncedHearingsTableFilterComposer,
      $$SyncedHearingsTableOrderingComposer,
      $$SyncedHearingsTableAnnotationComposer,
      $$SyncedHearingsTableCreateCompanionBuilder,
      $$SyncedHearingsTableUpdateCompanionBuilder,
      (SyncedHearing, $$SyncedHearingsTableReferences),
      SyncedHearing,
      PrefetchHooks Function({bool linkedCaseId})
    >;
typedef $$SyncLogsTableCreateCompanionBuilder =
    SyncLogsCompanion Function({
      Value<int> id,
      required String source,
      required String ranAt,
      required bool success,
      Value<String?> message,
      Value<int> foundCount,
      Value<int> newCount,
      Value<int> changedCount,
    });
typedef $$SyncLogsTableUpdateCompanionBuilder =
    SyncLogsCompanion Function({
      Value<int> id,
      Value<String> source,
      Value<String> ranAt,
      Value<bool> success,
      Value<String?> message,
      Value<int> foundCount,
      Value<int> newCount,
      Value<int> changedCount,
    });

class $$SyncLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableFilterComposer({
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ranAt => $composableBuilder(
    column: $table.ranAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foundCount => $composableBuilder(
    column: $table.foundCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newCount => $composableBuilder(
    column: $table.newCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedCount => $composableBuilder(
    column: $table.changedCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableOrderingComposer({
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ranAt => $composableBuilder(
    column: $table.ranAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foundCount => $composableBuilder(
    column: $table.foundCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newCount => $composableBuilder(
    column: $table.newCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedCount => $composableBuilder(
    column: $table.changedCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get ranAt =>
      $composableBuilder(column: $table.ranAt, builder: (column) => column);

  GeneratedColumn<bool> get success =>
      $composableBuilder(column: $table.success, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<int> get foundCount => $composableBuilder(
    column: $table.foundCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newCount =>
      $composableBuilder(column: $table.newCount, builder: (column) => column);

  GeneratedColumn<int> get changedCount => $composableBuilder(
    column: $table.changedCount,
    builder: (column) => column,
  );
}

class $$SyncLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogsTable,
          SyncLog,
          $$SyncLogsTableFilterComposer,
          $$SyncLogsTableOrderingComposer,
          $$SyncLogsTableAnnotationComposer,
          $$SyncLogsTableCreateCompanionBuilder,
          $$SyncLogsTableUpdateCompanionBuilder,
          (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
          SyncLog,
          PrefetchHooks Function()
        > {
  $$SyncLogsTableTableManager(_$AppDatabase db, $SyncLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> ranAt = const Value.absent(),
                Value<bool> success = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<int> foundCount = const Value.absent(),
                Value<int> newCount = const Value.absent(),
                Value<int> changedCount = const Value.absent(),
              }) => SyncLogsCompanion(
                id: id,
                source: source,
                ranAt: ranAt,
                success: success,
                message: message,
                foundCount: foundCount,
                newCount: newCount,
                changedCount: changedCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String ranAt,
                required bool success,
                Value<String?> message = const Value.absent(),
                Value<int> foundCount = const Value.absent(),
                Value<int> newCount = const Value.absent(),
                Value<int> changedCount = const Value.absent(),
              }) => SyncLogsCompanion.insert(
                id: id,
                source: source,
                ranAt: ranAt,
                success: success,
                message: message,
                foundCount: foundCount,
                newCount: newCount,
                changedCount: changedCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogsTable,
      SyncLog,
      $$SyncLogsTableFilterComposer,
      $$SyncLogsTableOrderingComposer,
      $$SyncLogsTableAnnotationComposer,
      $$SyncLogsTableCreateCompanionBuilder,
      $$SyncLogsTableUpdateCompanionBuilder,
      (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
      SyncLog,
      PrefetchHooks Function()
    >;
typedef $$CaseContactsTableCreateCompanionBuilder =
    CaseContactsCompanion Function({
      Value<int> id,
      required int caseId,
      required String name,
      required String phone,
      Value<String> role,
      Value<bool> isPrimary,
      required String createdAt,
    });
typedef $$CaseContactsTableUpdateCompanionBuilder =
    CaseContactsCompanion Function({
      Value<int> id,
      Value<int> caseId,
      Value<String> name,
      Value<String> phone,
      Value<String> role,
      Value<bool> isPrimary,
      Value<String> createdAt,
    });

final class $$CaseContactsTableReferences
    extends BaseReferences<_$AppDatabase, $CaseContactsTable, CaseContact> {
  $$CaseContactsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.caseContacts.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<int>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CaseContactsTableFilterComposer
    extends Composer<_$AppDatabase, $CaseContactsTable> {
  $$CaseContactsTableFilterComposer({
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

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $CaseContactsTable> {
  $$CaseContactsTableOrderingComposer({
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

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaseContactsTable> {
  $$CaseContactsTableAnnotationComposer({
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

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaseContactsTable,
          CaseContact,
          $$CaseContactsTableFilterComposer,
          $$CaseContactsTableOrderingComposer,
          $$CaseContactsTableAnnotationComposer,
          $$CaseContactsTableCreateCompanionBuilder,
          $$CaseContactsTableUpdateCompanionBuilder,
          (CaseContact, $$CaseContactsTableReferences),
          CaseContact,
          PrefetchHooks Function({bool caseId})
        > {
  $$CaseContactsTableTableManager(_$AppDatabase db, $CaseContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaseContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaseContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaseContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => CaseContactsCompanion(
                id: id,
                caseId: caseId,
                name: name,
                phone: phone,
                role: role,
                isPrimary: isPrimary,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caseId,
                required String name,
                required String phone,
                Value<String> role = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                required String createdAt,
              }) => CaseContactsCompanion.insert(
                id: id,
                caseId: caseId,
                name: name,
                phone: phone,
                role: role,
                isPrimary: isPrimary,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CaseContactsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({caseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (caseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.caseId,
                                referencedTable: $$CaseContactsTableReferences
                                    ._caseIdTable(db),
                                referencedColumn: $$CaseContactsTableReferences
                                    ._caseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CaseContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaseContactsTable,
      CaseContact,
      $$CaseContactsTableFilterComposer,
      $$CaseContactsTableOrderingComposer,
      $$CaseContactsTableAnnotationComposer,
      $$CaseContactsTableCreateCompanionBuilder,
      $$CaseContactsTableUpdateCompanionBuilder,
      (CaseContact, $$CaseContactsTableReferences),
      CaseContact,
      PrefetchHooks Function({bool caseId})
    >;
typedef $$PaymentsTableCreateCompanionBuilder =
    PaymentsCompanion Function({
      Value<int> id,
      required int caseId,
      Value<String> kind,
      required double amount,
      required String date,
      Value<String?> note,
      required String createdAt,
    });
typedef $$PaymentsTableUpdateCompanionBuilder =
    PaymentsCompanion Function({
      Value<int> id,
      Value<int> caseId,
      Value<String> kind,
      Value<double> amount,
      Value<String> date,
      Value<String?> note,
      Value<String> createdAt,
    });

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentsTable, Payment> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.payments.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<int>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentsTable,
          Payment,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (Payment, $$PaymentsTableReferences),
          Payment,
          PrefetchHooks Function({bool caseId})
        > {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caseId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                caseId: caseId,
                kind: kind,
                amount: amount,
                date: date,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caseId,
                Value<String> kind = const Value.absent(),
                required double amount,
                required String date,
                Value<String?> note = const Value.absent(),
                required String createdAt,
              }) => PaymentsCompanion.insert(
                id: id,
                caseId: caseId,
                kind: kind,
                amount: amount,
                date: date,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({caseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (caseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.caseId,
                                referencedTable: $$PaymentsTableReferences
                                    ._caseIdTable(db),
                                referencedColumn: $$PaymentsTableReferences
                                    ._caseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentsTable,
      Payment,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (Payment, $$PaymentsTableReferences),
      Payment,
      PrefetchHooks Function({bool caseId})
    >;
typedef $$CaseDeadlinesTableCreateCompanionBuilder =
    CaseDeadlinesCompanion Function({
      Value<int> id,
      required int caseId,
      required String title,
      Value<String> kind,
      Value<String?> baseDate,
      required String dueDate,
      Value<String?> periodLabel,
      Value<bool> completed,
      required String createdAt,
    });
typedef $$CaseDeadlinesTableUpdateCompanionBuilder =
    CaseDeadlinesCompanion Function({
      Value<int> id,
      Value<int> caseId,
      Value<String> title,
      Value<String> kind,
      Value<String?> baseDate,
      Value<String> dueDate,
      Value<String?> periodLabel,
      Value<bool> completed,
      Value<String> createdAt,
    });

final class $$CaseDeadlinesTableReferences
    extends BaseReferences<_$AppDatabase, $CaseDeadlinesTable, CaseDeadline> {
  $$CaseDeadlinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CasesTable _caseIdTable(_$AppDatabase db) => db.cases.createAlias(
    $_aliasNameGenerator(db.caseDeadlines.caseId, db.cases.id),
  );

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<int>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CaseDeadlinesTableFilterComposer
    extends Composer<_$AppDatabase, $CaseDeadlinesTable> {
  $$CaseDeadlinesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseDate => $composableBuilder(
    column: $table.baseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseDeadlinesTableOrderingComposer
    extends Composer<_$AppDatabase, $CaseDeadlinesTable> {
  $$CaseDeadlinesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseDate => $composableBuilder(
    column: $table.baseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseDeadlinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaseDeadlinesTable> {
  $$CaseDeadlinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get baseDate =>
      $composableBuilder(column: $table.baseDate, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get periodLabel => $composableBuilder(
    column: $table.periodLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseDeadlinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaseDeadlinesTable,
          CaseDeadline,
          $$CaseDeadlinesTableFilterComposer,
          $$CaseDeadlinesTableOrderingComposer,
          $$CaseDeadlinesTableAnnotationComposer,
          $$CaseDeadlinesTableCreateCompanionBuilder,
          $$CaseDeadlinesTableUpdateCompanionBuilder,
          (CaseDeadline, $$CaseDeadlinesTableReferences),
          CaseDeadline,
          PrefetchHooks Function({bool caseId})
        > {
  $$CaseDeadlinesTableTableManager(_$AppDatabase db, $CaseDeadlinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaseDeadlinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaseDeadlinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaseDeadlinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> caseId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> baseDate = const Value.absent(),
                Value<String> dueDate = const Value.absent(),
                Value<String?> periodLabel = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => CaseDeadlinesCompanion(
                id: id,
                caseId: caseId,
                title: title,
                kind: kind,
                baseDate: baseDate,
                dueDate: dueDate,
                periodLabel: periodLabel,
                completed: completed,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int caseId,
                required String title,
                Value<String> kind = const Value.absent(),
                Value<String?> baseDate = const Value.absent(),
                required String dueDate,
                Value<String?> periodLabel = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                required String createdAt,
              }) => CaseDeadlinesCompanion.insert(
                id: id,
                caseId: caseId,
                title: title,
                kind: kind,
                baseDate: baseDate,
                dueDate: dueDate,
                periodLabel: periodLabel,
                completed: completed,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CaseDeadlinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({caseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (caseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.caseId,
                                referencedTable: $$CaseDeadlinesTableReferences
                                    ._caseIdTable(db),
                                referencedColumn: $$CaseDeadlinesTableReferences
                                    ._caseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CaseDeadlinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaseDeadlinesTable,
      CaseDeadline,
      $$CaseDeadlinesTableFilterComposer,
      $$CaseDeadlinesTableOrderingComposer,
      $$CaseDeadlinesTableAnnotationComposer,
      $$CaseDeadlinesTableCreateCompanionBuilder,
      $$CaseDeadlinesTableUpdateCompanionBuilder,
      (CaseDeadline, $$CaseDeadlinesTableReferences),
      CaseDeadline,
      PrefetchHooks Function({bool caseId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CourtsTableTableManager get courts =>
      $$CourtsTableTableManager(_db, _db.courts);
  $$CasesTableTableManager get cases =>
      $$CasesTableTableManager(_db, _db.cases);
  $$HearingsTableTableManager get hearings =>
      $$HearingsTableTableManager(_db, _db.hearings);
  $$DocumentFoldersTableTableManager get documentFolders =>
      $$DocumentFoldersTableTableManager(_db, _db.documentFolders);
  $$DocumentImagesTableTableManager get documentImages =>
      $$DocumentImagesTableTableManager(_db, _db.documentImages);
  $$ActivityLogTableTableManager get activityLog =>
      $$ActivityLogTableTableManager(_db, _db.activityLog);
  $$NotificationHistoryTableTableManager get notificationHistory =>
      $$NotificationHistoryTableTableManager(_db, _db.notificationHistory);
  $$SyncedHearingsTableTableManager get syncedHearings =>
      $$SyncedHearingsTableTableManager(_db, _db.syncedHearings);
  $$SyncLogsTableTableManager get syncLogs =>
      $$SyncLogsTableTableManager(_db, _db.syncLogs);
  $$CaseContactsTableTableManager get caseContacts =>
      $$CaseContactsTableTableManager(_db, _db.caseContacts);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$CaseDeadlinesTableTableManager get caseDeadlines =>
      $$CaseDeadlinesTableTableManager(_db, _db.caseDeadlines);
}
