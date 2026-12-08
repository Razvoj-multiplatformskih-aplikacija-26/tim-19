// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $SavedUsersTable extends SavedUsers with TableInfo<$SavedUsersTable, SavedUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [slot, id, name, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_users';
  @override
  VerificationContext validateIntegrity(Insertable<SavedUser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(_slotMeta, slot.isAcceptableOrUnknown(data['slot']!, _slotMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(_roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  SavedUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedUser(
      slot: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}slot'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      role: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}role'])!,
    );
  }

  @override
  $SavedUsersTable createAlias(String alias) {
    return $SavedUsersTable(attachedDatabase, alias);
  }
}

class SavedUser extends DataClass implements Insertable<SavedUser> {
  final int slot;
  final String id;
  final String name;
  final String role;
  const SavedUser({required this.slot, required this.id, required this.name, required this.role});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    return map;
  }

  SavedUsersCompanion toCompanion(bool nullToAbsent) {
    return SavedUsersCompanion(slot: Value(slot), id: Value(id), name: Value(name), role: Value(role));
  }

  factory SavedUser.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedUser(
      slot: serializer.fromJson<int>(json['slot']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
    };
  }

  SavedUser copyWith({int? slot, String? id, String? name, String? role}) =>
      SavedUser(slot: slot ?? this.slot, id: id ?? this.id, name: name ?? this.name, role: role ?? this.role);
  SavedUser copyWithCompanion(SavedUsersCompanion data) {
    return SavedUser(
      slot: data.slot.present ? data.slot.value : this.slot,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedUser(')
          ..write('slot: $slot, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, id, name, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedUser &&
          other.slot == this.slot &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role);
}

class SavedUsersCompanion extends UpdateCompanion<SavedUser> {
  final Value<int> slot;
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  const SavedUsersCompanion({
    this.slot = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
  });
  SavedUsersCompanion.insert({
    this.slot = const Value.absent(),
    required String id,
    required String name,
    required String role,
  }) : id = Value(id),
       name = Value(name),
       role = Value(role);
  static Insertable<SavedUser> custom({
    Expression<int>? slot,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
    });
  }

  SavedUsersCompanion copyWith({Value<int>? slot, Value<String>? id, Value<String>? name, Value<String>? role}) {
    return SavedUsersCompanion(
      slot: slot ?? this.slot,
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedUsersCompanion(')
          ..write('slot: $slot, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }
}

class $CachedRequestsTable extends CachedRequests with TableInfo<$CachedRequestsTable, CachedRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta('clientId');
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta('providerId');
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceMeta = const VerificationMeta('service');
  @override
  late final GeneratedColumn<String> service = GeneratedColumn<String>(
    'service',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionsMeta = const VerificationMeta('revisions');
  @override
  late final GeneratedColumn<int> revisions = GeneratedColumn<int>(
    'revisions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, id, clientId, providerId, service, note, status, revisions, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_requests';
  @override
  VerificationContext validateIntegrity(Insertable<CachedRequest> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(_clientIdMeta, clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta));
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(_providerIdMeta, providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta));
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('service')) {
      context.handle(_serviceMeta, service.isAcceptableOrUnknown(data['service']!, _serviceMeta));
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('revisions')) {
      context.handle(_revisionsMeta, revisions.isAcceptableOrUnknown(data['revisions']!, _revisionsMeta));
    } else if (isInserting) {
      context.missing(_revisionsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, id};
  @override
  CachedRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRequest(
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      clientId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}client_id'])!,
      providerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}provider_id'])!,
      service: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}service'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      revisions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revisions'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CachedRequestsTable createAlias(String alias) {
    return $CachedRequestsTable(attachedDatabase, alias);
  }
}

class CachedRequest extends DataClass implements Insertable<CachedRequest> {
  final String userId;
  final String id;
  final String clientId;
  final String providerId;
  final String service;
  final String note;
  final String status;
  final int revisions;
  final DateTime createdAt;
  const CachedRequest({
    required this.userId,
    required this.id,
    required this.clientId,
    required this.providerId,
    required this.service,
    required this.note,
    required this.status,
    required this.revisions,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['id'] = Variable<String>(id);
    map['client_id'] = Variable<String>(clientId);
    map['provider_id'] = Variable<String>(providerId);
    map['service'] = Variable<String>(service);
    map['note'] = Variable<String>(note);
    map['status'] = Variable<String>(status);
    map['revisions'] = Variable<int>(revisions);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CachedRequestsCompanion toCompanion(bool nullToAbsent) {
    return CachedRequestsCompanion(
      userId: Value(userId),
      id: Value(id),
      clientId: Value(clientId),
      providerId: Value(providerId),
      service: Value(service),
      note: Value(note),
      status: Value(status),
      revisions: Value(revisions),
      createdAt: Value(createdAt),
    );
  }

  factory CachedRequest.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRequest(
      userId: serializer.fromJson<String>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      clientId: serializer.fromJson<String>(json['clientId']),
      providerId: serializer.fromJson<String>(json['providerId']),
      service: serializer.fromJson<String>(json['service']),
      note: serializer.fromJson<String>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      revisions: serializer.fromJson<int>(json['revisions']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'id': serializer.toJson<String>(id),
      'clientId': serializer.toJson<String>(clientId),
      'providerId': serializer.toJson<String>(providerId),
      'service': serializer.toJson<String>(service),
      'note': serializer.toJson<String>(note),
      'status': serializer.toJson<String>(status),
      'revisions': serializer.toJson<int>(revisions),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CachedRequest copyWith({
    String? userId,
    String? id,
    String? clientId,
    String? providerId,
    String? service,
    String? note,
    String? status,
    int? revisions,
    DateTime? createdAt,
  }) => CachedRequest(
    userId: userId ?? this.userId,
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    providerId: providerId ?? this.providerId,
    service: service ?? this.service,
    note: note ?? this.note,
    status: status ?? this.status,
    revisions: revisions ?? this.revisions,
    createdAt: createdAt ?? this.createdAt,
  );
  CachedRequest copyWithCompanion(CachedRequestsCompanion data) {
    return CachedRequest(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      providerId: data.providerId.present ? data.providerId.value : this.providerId,
      service: data.service.present ? data.service.value : this.service,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      revisions: data.revisions.present ? data.revisions.value : this.revisions,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRequest(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('providerId: $providerId, ')
          ..write('service: $service, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('revisions: $revisions, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, id, clientId, providerId, service, note, status, revisions, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRequest &&
          other.userId == this.userId &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.providerId == this.providerId &&
          other.service == this.service &&
          other.note == this.note &&
          other.status == this.status &&
          other.revisions == this.revisions &&
          other.createdAt == this.createdAt);
}

class CachedRequestsCompanion extends UpdateCompanion<CachedRequest> {
  final Value<String> userId;
  final Value<String> id;
  final Value<String> clientId;
  final Value<String> providerId;
  final Value<String> service;
  final Value<String> note;
  final Value<String> status;
  final Value<int> revisions;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CachedRequestsCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.service = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.revisions = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRequestsCompanion.insert({
    required String userId,
    required String id,
    required String clientId,
    required String providerId,
    required String service,
    required String note,
    required String status,
    required int revisions,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       id = Value(id),
       clientId = Value(clientId),
       providerId = Value(providerId),
       service = Value(service),
       note = Value(note),
       status = Value(status),
       revisions = Value(revisions),
       createdAt = Value(createdAt);
  static Insertable<CachedRequest> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<String>? clientId,
    Expression<String>? providerId,
    Expression<String>? service,
    Expression<String>? note,
    Expression<String>? status,
    Expression<int>? revisions,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (providerId != null) 'provider_id': providerId,
      if (service != null) 'service': service,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (revisions != null) 'revisions': revisions,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRequestsCompanion copyWith({
    Value<String>? userId,
    Value<String>? id,
    Value<String>? clientId,
    Value<String>? providerId,
    Value<String>? service,
    Value<String>? note,
    Value<String>? status,
    Value<int>? revisions,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CachedRequestsCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      providerId: providerId ?? this.providerId,
      service: service ?? this.service,
      note: note ?? this.note,
      status: status ?? this.status,
      revisions: revisions ?? this.revisions,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (service.present) {
      map['service'] = Variable<String>(service.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (revisions.present) {
      map['revisions'] = Variable<int>(revisions.value);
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
    return (StringBuffer('CachedRequestsCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('providerId: $providerId, ')
          ..write('service: $service, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('revisions: $revisions, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedProvidersTable extends CachedProviders with TableInfo<$CachedProvidersTable, CachedProvider> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProvidersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _verifiedMeta = const VerificationMeta('verified');
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("verified" IN (0, 1))'),
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servicesMeta = const VerificationMeta('services');
  @override
  late final GeneratedColumn<String> services = GeneratedColumn<String>(
    'services',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceFromMeta = const VerificationMeta('priceFrom');
  @override
  late final GeneratedColumn<int> priceFrom = GeneratedColumn<int>(
    'price_from',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta('capacity');
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, id, name, verified, genres, services, priceFrom, capacity, bio];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_providers';
  @override
  VerificationContext validateIntegrity(Insertable<CachedProvider> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('verified')) {
      context.handle(_verifiedMeta, verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta));
    } else if (isInserting) {
      context.missing(_verifiedMeta);
    }
    if (data.containsKey('genres')) {
      context.handle(_genresMeta, genres.isAcceptableOrUnknown(data['genres']!, _genresMeta));
    } else if (isInserting) {
      context.missing(_genresMeta);
    }
    if (data.containsKey('services')) {
      context.handle(_servicesMeta, services.isAcceptableOrUnknown(data['services']!, _servicesMeta));
    } else if (isInserting) {
      context.missing(_servicesMeta);
    }
    if (data.containsKey('price_from')) {
      context.handle(_priceFromMeta, priceFrom.isAcceptableOrUnknown(data['price_from']!, _priceFromMeta));
    } else if (isInserting) {
      context.missing(_priceFromMeta);
    }
    if (data.containsKey('capacity')) {
      context.handle(_capacityMeta, capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta));
    } else if (isInserting) {
      context.missing(_capacityMeta);
    }
    if (data.containsKey('bio')) {
      context.handle(_bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    } else if (isInserting) {
      context.missing(_bioMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, id};
  @override
  CachedProvider map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedProvider(
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      verified: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}verified'])!,
      genres: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}genres'])!,
      services: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}services'])!,
      priceFrom: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}price_from'])!,
      capacity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}capacity'])!,
      bio: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}bio'])!,
    );
  }

  @override
  $CachedProvidersTable createAlias(String alias) {
    return $CachedProvidersTable(attachedDatabase, alias);
  }
}

class CachedProvider extends DataClass implements Insertable<CachedProvider> {
  final String userId;
  final String id;
  final String name;
  final bool verified;
  final String genres;
  final String services;
  final int priceFrom;
  final int capacity;
  final String bio;
  const CachedProvider({
    required this.userId,
    required this.id,
    required this.name,
    required this.verified,
    required this.genres,
    required this.services,
    required this.priceFrom,
    required this.capacity,
    required this.bio,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['verified'] = Variable<bool>(verified);
    map['genres'] = Variable<String>(genres);
    map['services'] = Variable<String>(services);
    map['price_from'] = Variable<int>(priceFrom);
    map['capacity'] = Variable<int>(capacity);
    map['bio'] = Variable<String>(bio);
    return map;
  }

  CachedProvidersCompanion toCompanion(bool nullToAbsent) {
    return CachedProvidersCompanion(
      userId: Value(userId),
      id: Value(id),
      name: Value(name),
      verified: Value(verified),
      genres: Value(genres),
      services: Value(services),
      priceFrom: Value(priceFrom),
      capacity: Value(capacity),
      bio: Value(bio),
    );
  }

  factory CachedProvider.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedProvider(
      userId: serializer.fromJson<String>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      verified: serializer.fromJson<bool>(json['verified']),
      genres: serializer.fromJson<String>(json['genres']),
      services: serializer.fromJson<String>(json['services']),
      priceFrom: serializer.fromJson<int>(json['priceFrom']),
      capacity: serializer.fromJson<int>(json['capacity']),
      bio: serializer.fromJson<String>(json['bio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'verified': serializer.toJson<bool>(verified),
      'genres': serializer.toJson<String>(genres),
      'services': serializer.toJson<String>(services),
      'priceFrom': serializer.toJson<int>(priceFrom),
      'capacity': serializer.toJson<int>(capacity),
      'bio': serializer.toJson<String>(bio),
    };
  }

  CachedProvider copyWith({
    String? userId,
    String? id,
    String? name,
    bool? verified,
    String? genres,
    String? services,
    int? priceFrom,
    int? capacity,
    String? bio,
  }) => CachedProvider(
    userId: userId ?? this.userId,
    id: id ?? this.id,
    name: name ?? this.name,
    verified: verified ?? this.verified,
    genres: genres ?? this.genres,
    services: services ?? this.services,
    priceFrom: priceFrom ?? this.priceFrom,
    capacity: capacity ?? this.capacity,
    bio: bio ?? this.bio,
  );
  CachedProvider copyWithCompanion(CachedProvidersCompanion data) {
    return CachedProvider(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      verified: data.verified.present ? data.verified.value : this.verified,
      genres: data.genres.present ? data.genres.value : this.genres,
      services: data.services.present ? data.services.value : this.services,
      priceFrom: data.priceFrom.present ? data.priceFrom.value : this.priceFrom,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      bio: data.bio.present ? data.bio.value : this.bio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedProvider(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('verified: $verified, ')
          ..write('genres: $genres, ')
          ..write('services: $services, ')
          ..write('priceFrom: $priceFrom, ')
          ..write('capacity: $capacity, ')
          ..write('bio: $bio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, id, name, verified, genres, services, priceFrom, capacity, bio);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedProvider &&
          other.userId == this.userId &&
          other.id == this.id &&
          other.name == this.name &&
          other.verified == this.verified &&
          other.genres == this.genres &&
          other.services == this.services &&
          other.priceFrom == this.priceFrom &&
          other.capacity == this.capacity &&
          other.bio == this.bio);
}

class CachedProvidersCompanion extends UpdateCompanion<CachedProvider> {
  final Value<String> userId;
  final Value<String> id;
  final Value<String> name;
  final Value<bool> verified;
  final Value<String> genres;
  final Value<String> services;
  final Value<int> priceFrom;
  final Value<int> capacity;
  final Value<String> bio;
  final Value<int> rowid;
  const CachedProvidersCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.verified = const Value.absent(),
    this.genres = const Value.absent(),
    this.services = const Value.absent(),
    this.priceFrom = const Value.absent(),
    this.capacity = const Value.absent(),
    this.bio = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProvidersCompanion.insert({
    required String userId,
    required String id,
    required String name,
    required bool verified,
    required String genres,
    required String services,
    required int priceFrom,
    required int capacity,
    required String bio,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       id = Value(id),
       name = Value(name),
       verified = Value(verified),
       genres = Value(genres),
       services = Value(services),
       priceFrom = Value(priceFrom),
       capacity = Value(capacity),
       bio = Value(bio);
  static Insertable<CachedProvider> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? verified,
    Expression<String>? genres,
    Expression<String>? services,
    Expression<int>? priceFrom,
    Expression<int>? capacity,
    Expression<String>? bio,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (verified != null) 'verified': verified,
      if (genres != null) 'genres': genres,
      if (services != null) 'services': services,
      if (priceFrom != null) 'price_from': priceFrom,
      if (capacity != null) 'capacity': capacity,
      if (bio != null) 'bio': bio,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProvidersCompanion copyWith({
    Value<String>? userId,
    Value<String>? id,
    Value<String>? name,
    Value<bool>? verified,
    Value<String>? genres,
    Value<String>? services,
    Value<int>? priceFrom,
    Value<int>? capacity,
    Value<String>? bio,
    Value<int>? rowid,
  }) {
    return CachedProvidersCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      name: name ?? this.name,
      verified: verified ?? this.verified,
      genres: genres ?? this.genres,
      services: services ?? this.services,
      priceFrom: priceFrom ?? this.priceFrom,
      capacity: capacity ?? this.capacity,
      bio: bio ?? this.bio,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (services.present) {
      map['services'] = Variable<String>(services.value);
    }
    if (priceFrom.present) {
      map['price_from'] = Variable<int>(priceFrom.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedProvidersCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('verified: $verified, ')
          ..write('genres: $genres, ')
          ..write('services: $services, ')
          ..write('priceFrom: $priceFrom, ')
          ..write('capacity: $capacity, ')
          ..write('bio: $bio, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedClientsTable extends CachedClients with TableInfo<$CachedClientsTable, CachedClient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  @override
  List<GeneratedColumn> get $columns => [userId, id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_clients';
  @override
  VerificationContext validateIntegrity(Insertable<CachedClient> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, id};
  @override
  CachedClient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedClient(
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  $CachedClientsTable createAlias(String alias) {
    return $CachedClientsTable(attachedDatabase, alias);
  }
}

class CachedClient extends DataClass implements Insertable<CachedClient> {
  final String userId;
  final String id;
  final String name;
  const CachedClient({required this.userId, required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CachedClientsCompanion toCompanion(bool nullToAbsent) {
    return CachedClientsCompanion(userId: Value(userId), id: Value(id), name: Value(name));
  }

  factory CachedClient.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedClient(
      userId: serializer.fromJson<String>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  CachedClient copyWith({String? userId, String? id, String? name}) =>
      CachedClient(userId: userId ?? this.userId, id: id ?? this.id, name: name ?? this.name);
  CachedClient copyWithCompanion(CachedClientsCompanion data) {
    return CachedClient(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedClient(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedClient && other.userId == this.userId && other.id == this.id && other.name == this.name);
}

class CachedClientsCompanion extends UpdateCompanion<CachedClient> {
  final Value<String> userId;
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const CachedClientsCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedClientsCompanion.insert({
    required String userId,
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       id = Value(id),
       name = Value(name);
  static Insertable<CachedClient> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedClientsCompanion copyWith({Value<String>? userId, Value<String>? id, Value<String>? name, Value<int>? rowid}) {
    return CachedClientsCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedClientsCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RefreshesTable extends Refreshes with TableInfo<$RefreshesTable, RefreshRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefreshesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refreshes';
  @override
  VerificationContext validateIntegrity(Insertable<RefreshRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  RefreshRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefreshRow(
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $RefreshesTable createAlias(String alias) {
    return $RefreshesTable(attachedDatabase, alias);
  }
}

class RefreshRow extends DataClass implements Insertable<RefreshRow> {
  final String userId;
  final DateTime refreshedAt;
  const RefreshRow({required this.userId, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  RefreshesCompanion toCompanion(bool nullToAbsent) {
    return RefreshesCompanion(userId: Value(userId), refreshedAt: Value(refreshedAt));
  }

  factory RefreshRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefreshRow(
      userId: serializer.fromJson<String>(json['userId']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  RefreshRow copyWith({String? userId, DateTime? refreshedAt}) =>
      RefreshRow(userId: userId ?? this.userId, refreshedAt: refreshedAt ?? this.refreshedAt);
  RefreshRow copyWithCompanion(RefreshesCompanion data) {
    return RefreshRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefreshRow(')
          ..write('userId: $userId, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefreshRow && other.userId == this.userId && other.refreshedAt == this.refreshedAt);
}

class RefreshesCompanion extends UpdateCompanion<RefreshRow> {
  final Value<String> userId;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const RefreshesCompanion({
    this.userId = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RefreshesCompanion.insert({required String userId, required DateTime refreshedAt, this.rowid = const Value.absent()})
    : userId = Value(userId),
      refreshedAt = Value(refreshedAt);
  static Insertable<RefreshRow> custom({
    Expression<String>? userId,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RefreshesCompanion copyWith({Value<String>? userId, Value<DateTime>? refreshedAt, Value<int>? rowid}) {
    return RefreshesCompanion(
      userId: userId ?? this.userId,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefreshesCompanion(')
          ..write('userId: $userId, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations with TableInfo<$PendingOperationsTable, PendingOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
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
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<String> seen = GeneratedColumn<String>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt = GeneratedColumn<DateTime>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFailureMeta = const VerificationMeta('lastFailure');
  @override
  late final GeneratedColumn<String> lastFailure = GeneratedColumn<String>(
    'last_failure',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    userId,
    requestId,
    action,
    seen,
    recordedAt,
    attempts,
    nextAttemptAt,
    lastFailure,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(Insertable<PendingOperationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta, action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(_seenMeta, seen.isAcceptableOrUnknown(data['seen']!, _seenMeta));
    } else if (isInserting) {
      context.missing(_seenMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(_recordedAtMeta, recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(data['next_attempt_at']!, _nextAttemptAtMeta),
      );
    }
    if (data.containsKey('last_failure')) {
      context.handle(_lastFailureMeta, lastFailure.isAcceptableOrUnknown(data['last_failure']!, _lastFailureMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PendingOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperationRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      action: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      seen: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}seen'])!,
      recordedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}recorded_at'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastFailure: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_failure']),
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }
}

class PendingOperationRow extends DataClass implements Insertable<PendingOperationRow> {
  final String key;
  final String userId;
  final String requestId;
  final String action;
  final String seen;
  final DateTime recordedAt;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastFailure;
  const PendingOperationRow({
    required this.key,
    required this.userId,
    required this.requestId,
    required this.action,
    required this.seen,
    required this.recordedAt,
    required this.attempts,
    this.nextAttemptAt,
    this.lastFailure,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['user_id'] = Variable<String>(userId);
    map['request_id'] = Variable<String>(requestId);
    map['action'] = Variable<String>(action);
    map['seen'] = Variable<String>(seen);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastFailure != null) {
      map['last_failure'] = Variable<String>(lastFailure);
    }
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      key: Value(key),
      userId: Value(userId),
      requestId: Value(requestId),
      action: Value(action),
      seen: Value(seen),
      recordedAt: Value(recordedAt),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent ? const Value.absent() : Value(nextAttemptAt),
      lastFailure: lastFailure == null && nullToAbsent ? const Value.absent() : Value(lastFailure),
    );
  }

  factory PendingOperationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperationRow(
      key: serializer.fromJson<String>(json['key']),
      userId: serializer.fromJson<String>(json['userId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      action: serializer.fromJson<String>(json['action']),
      seen: serializer.fromJson<String>(json['seen']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastFailure: serializer.fromJson<String?>(json['lastFailure']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'userId': serializer.toJson<String>(userId),
      'requestId': serializer.toJson<String>(requestId),
      'action': serializer.toJson<String>(action),
      'seen': serializer.toJson<String>(seen),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastFailure': serializer.toJson<String?>(lastFailure),
    };
  }

  PendingOperationRow copyWith({
    String? key,
    String? userId,
    String? requestId,
    String? action,
    String? seen,
    DateTime? recordedAt,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastFailure = const Value.absent(),
  }) => PendingOperationRow(
    key: key ?? this.key,
    userId: userId ?? this.userId,
    requestId: requestId ?? this.requestId,
    action: action ?? this.action,
    seen: seen ?? this.seen,
    recordedAt: recordedAt ?? this.recordedAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present ? nextAttemptAt.value : this.nextAttemptAt,
    lastFailure: lastFailure.present ? lastFailure.value : this.lastFailure,
  );
  PendingOperationRow copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperationRow(
      key: data.key.present ? data.key.value : this.key,
      userId: data.userId.present ? data.userId.value : this.userId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      action: data.action.present ? data.action.value : this.action,
      seen: data.seen.present ? data.seen.value : this.seen,
      recordedAt: data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
      lastFailure: data.lastFailure.present ? data.lastFailure.value : this.lastFailure,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationRow(')
          ..write('key: $key, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('action: $action, ')
          ..write('seen: $seen, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastFailure: $lastFailure')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(key, userId, requestId, action, seen, recordedAt, attempts, nextAttemptAt, lastFailure);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperationRow &&
          other.key == this.key &&
          other.userId == this.userId &&
          other.requestId == this.requestId &&
          other.action == this.action &&
          other.seen == this.seen &&
          other.recordedAt == this.recordedAt &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastFailure == this.lastFailure);
}

class PendingOperationsCompanion extends UpdateCompanion<PendingOperationRow> {
  final Value<String> key;
  final Value<String> userId;
  final Value<String> requestId;
  final Value<String> action;
  final Value<String> seen;
  final Value<DateTime> recordedAt;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastFailure;
  final Value<int> rowid;
  const PendingOperationsCompanion({
    this.key = const Value.absent(),
    this.userId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.action = const Value.absent(),
    this.seen = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastFailure = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    required String key,
    required String userId,
    required String requestId,
    required String action,
    required String seen,
    required DateTime recordedAt,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastFailure = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       userId = Value(userId),
       requestId = Value(requestId),
       action = Value(action),
       seen = Value(seen),
       recordedAt = Value(recordedAt);
  static Insertable<PendingOperationRow> custom({
    Expression<String>? key,
    Expression<String>? userId,
    Expression<String>? requestId,
    Expression<String>? action,
    Expression<String>? seen,
    Expression<DateTime>? recordedAt,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastFailure,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (userId != null) 'user_id': userId,
      if (requestId != null) 'request_id': requestId,
      if (action != null) 'action': action,
      if (seen != null) 'seen': seen,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastFailure != null) 'last_failure': lastFailure,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<String>? key,
    Value<String>? userId,
    Value<String>? requestId,
    Value<String>? action,
    Value<String>? seen,
    Value<DateTime>? recordedAt,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastFailure,
    Value<int>? rowid,
  }) {
    return PendingOperationsCompanion(
      key: key ?? this.key,
      userId: userId ?? this.userId,
      requestId: requestId ?? this.requestId,
      action: action ?? this.action,
      seen: seen ?? this.seen,
      recordedAt: recordedAt ?? this.recordedAt,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastFailure: lastFailure ?? this.lastFailure,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (seen.present) {
      map['seen'] = Variable<String>(seen.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastFailure.present) {
      map['last_failure'] = Variable<String>(lastFailure.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('key: $key, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('action: $action, ')
          ..write('seen: $seen, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastFailure: $lastFailure, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RejectedOperationsTable extends RejectedOperations
    with TableInfo<$RejectedOperationsTable, RejectedOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RejectedOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rejectedAtMeta = const VerificationMeta('rejectedAt');
  @override
  late final GeneratedColumn<DateTime> rejectedAt = GeneratedColumn<DateTime>(
    'rejected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, userId, requestId, action, reason, recordedAt, rejectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rejected_operations';
  @override
  VerificationContext validateIntegrity(Insertable<RejectedOperationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta, action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(_recordedAtMeta, recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('rejected_at')) {
      context.handle(_rejectedAtMeta, rejectedAt.isAcceptableOrUnknown(data['rejected_at']!, _rejectedAtMeta));
    } else if (isInserting) {
      context.missing(_rejectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  RejectedOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RejectedOperationRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      userId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      action: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      recordedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}recorded_at'])!,
      rejectedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}rejected_at'])!,
    );
  }

  @override
  $RejectedOperationsTable createAlias(String alias) {
    return $RejectedOperationsTable(attachedDatabase, alias);
  }
}

class RejectedOperationRow extends DataClass implements Insertable<RejectedOperationRow> {
  final String key;
  final String userId;
  final String requestId;
  final String action;
  final String reason;
  final DateTime recordedAt;
  final DateTime rejectedAt;
  const RejectedOperationRow({
    required this.key,
    required this.userId,
    required this.requestId,
    required this.action,
    required this.reason,
    required this.recordedAt,
    required this.rejectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['user_id'] = Variable<String>(userId);
    map['request_id'] = Variable<String>(requestId);
    map['action'] = Variable<String>(action);
    map['reason'] = Variable<String>(reason);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['rejected_at'] = Variable<DateTime>(rejectedAt);
    return map;
  }

  RejectedOperationsCompanion toCompanion(bool nullToAbsent) {
    return RejectedOperationsCompanion(
      key: Value(key),
      userId: Value(userId),
      requestId: Value(requestId),
      action: Value(action),
      reason: Value(reason),
      recordedAt: Value(recordedAt),
      rejectedAt: Value(rejectedAt),
    );
  }

  factory RejectedOperationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RejectedOperationRow(
      key: serializer.fromJson<String>(json['key']),
      userId: serializer.fromJson<String>(json['userId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      action: serializer.fromJson<String>(json['action']),
      reason: serializer.fromJson<String>(json['reason']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      rejectedAt: serializer.fromJson<DateTime>(json['rejectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'userId': serializer.toJson<String>(userId),
      'requestId': serializer.toJson<String>(requestId),
      'action': serializer.toJson<String>(action),
      'reason': serializer.toJson<String>(reason),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'rejectedAt': serializer.toJson<DateTime>(rejectedAt),
    };
  }

  RejectedOperationRow copyWith({
    String? key,
    String? userId,
    String? requestId,
    String? action,
    String? reason,
    DateTime? recordedAt,
    DateTime? rejectedAt,
  }) => RejectedOperationRow(
    key: key ?? this.key,
    userId: userId ?? this.userId,
    requestId: requestId ?? this.requestId,
    action: action ?? this.action,
    reason: reason ?? this.reason,
    recordedAt: recordedAt ?? this.recordedAt,
    rejectedAt: rejectedAt ?? this.rejectedAt,
  );
  RejectedOperationRow copyWithCompanion(RejectedOperationsCompanion data) {
    return RejectedOperationRow(
      key: data.key.present ? data.key.value : this.key,
      userId: data.userId.present ? data.userId.value : this.userId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      action: data.action.present ? data.action.value : this.action,
      reason: data.reason.present ? data.reason.value : this.reason,
      recordedAt: data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      rejectedAt: data.rejectedAt.present ? data.rejectedAt.value : this.rejectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RejectedOperationRow(')
          ..write('key: $key, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('action: $action, ')
          ..write('reason: $reason, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rejectedAt: $rejectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, userId, requestId, action, reason, recordedAt, rejectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RejectedOperationRow &&
          other.key == this.key &&
          other.userId == this.userId &&
          other.requestId == this.requestId &&
          other.action == this.action &&
          other.reason == this.reason &&
          other.recordedAt == this.recordedAt &&
          other.rejectedAt == this.rejectedAt);
}

class RejectedOperationsCompanion extends UpdateCompanion<RejectedOperationRow> {
  final Value<String> key;
  final Value<String> userId;
  final Value<String> requestId;
  final Value<String> action;
  final Value<String> reason;
  final Value<DateTime> recordedAt;
  final Value<DateTime> rejectedAt;
  final Value<int> rowid;
  const RejectedOperationsCompanion({
    this.key = const Value.absent(),
    this.userId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.action = const Value.absent(),
    this.reason = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rejectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RejectedOperationsCompanion.insert({
    required String key,
    required String userId,
    required String requestId,
    required String action,
    required String reason,
    required DateTime recordedAt,
    required DateTime rejectedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       userId = Value(userId),
       requestId = Value(requestId),
       action = Value(action),
       reason = Value(reason),
       recordedAt = Value(recordedAt),
       rejectedAt = Value(rejectedAt);
  static Insertable<RejectedOperationRow> custom({
    Expression<String>? key,
    Expression<String>? userId,
    Expression<String>? requestId,
    Expression<String>? action,
    Expression<String>? reason,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? rejectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (userId != null) 'user_id': userId,
      if (requestId != null) 'request_id': requestId,
      if (action != null) 'action': action,
      if (reason != null) 'reason': reason,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rejectedAt != null) 'rejected_at': rejectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RejectedOperationsCompanion copyWith({
    Value<String>? key,
    Value<String>? userId,
    Value<String>? requestId,
    Value<String>? action,
    Value<String>? reason,
    Value<DateTime>? recordedAt,
    Value<DateTime>? rejectedAt,
    Value<int>? rowid,
  }) {
    return RejectedOperationsCompanion(
      key: key ?? this.key,
      userId: userId ?? this.userId,
      requestId: requestId ?? this.requestId,
      action: action ?? this.action,
      reason: reason ?? this.reason,
      recordedAt: recordedAt ?? this.recordedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rejectedAt.present) {
      map['rejected_at'] = Variable<DateTime>(rejectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RejectedOperationsCompanion(')
          ..write('key: $key, ')
          ..write('userId: $userId, ')
          ..write('requestId: $requestId, ')
          ..write('action: $action, ')
          ..write('reason: $reason, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rejectedAt: $rejectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $SavedUsersTable savedUsers = $SavedUsersTable(this);
  late final $CachedRequestsTable cachedRequests = $CachedRequestsTable(this);
  late final $CachedProvidersTable cachedProviders = $CachedProvidersTable(this);
  late final $CachedClientsTable cachedClients = $CachedClientsTable(this);
  late final $RefreshesTable refreshes = $RefreshesTable(this);
  late final $PendingOperationsTable pendingOperations = $PendingOperationsTable(this);
  late final $RejectedOperationsTable rejectedOperations = $RejectedOperationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedUsers,
    cachedRequests,
    cachedProviders,
    cachedClients,
    refreshes,
    pendingOperations,
    rejectedOperations,
  ];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SavedUsersTableCreateCompanionBuilder = SavedUsersCompanion Function({
  Value<int> slot,
  required String id,
  required String name,
  required String role,
});
typedef $$SavedUsersTableUpdateCompanionBuilder = SavedUsersCompanion Function({
  Value<int> slot,
  Value<String> id,
  Value<String> name,
  Value<String> role,
});

class $$SavedUsersTableFilterComposer extends Composer<_$LocalDatabase, $SavedUsersTable> {
  $$SavedUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(column: $table.slot, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(column: $table.role, builder: (column) => ColumnFilters(column));
}

class $$SavedUsersTableOrderingComposer extends Composer<_$LocalDatabase, $SavedUsersTable> {
  $$SavedUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => ColumnOrderings(column));
}

class $$SavedUsersTableAnnotationComposer extends Composer<_$LocalDatabase, $SavedUsersTable> {
  $$SavedUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot => $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role => $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$SavedUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SavedUsersTable,
          SavedUser,
          $$SavedUsersTableFilterComposer,
          $$SavedUsersTableOrderingComposer,
          $$SavedUsersTableAnnotationComposer,
          $$SavedUsersTableCreateCompanionBuilder,
          $$SavedUsersTableUpdateCompanionBuilder,
          (SavedUser, BaseReferences<_$LocalDatabase, $SavedUsersTable, SavedUser>),
          SavedUser,
          PrefetchHooks Function()
        > {
  $$SavedUsersTableTableManager(_$LocalDatabase db, $SavedUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> slot = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> role = const Value.absent(),
          }) => SavedUsersCompanion(slot: slot, id: id, name: name, role: role),
          createCompanionCallback: ({
            Value<int> slot = const Value.absent(),
            required String id,
            required String name,
            required String role,
          }) => SavedUsersCompanion.insert(slot: slot, id: id, name: name, role: role),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedUsersTable, SavedUser>(table),
                  BaseReferences<_$LocalDatabase, $SavedUsersTable, SavedUser>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SavedUsersTable,
      SavedUser,
      $$SavedUsersTableFilterComposer,
      $$SavedUsersTableOrderingComposer,
      $$SavedUsersTableAnnotationComposer,
      $$SavedUsersTableCreateCompanionBuilder,
      $$SavedUsersTableUpdateCompanionBuilder,
      (SavedUser, BaseReferences<_$LocalDatabase, $SavedUsersTable, SavedUser>),
      SavedUser,
      PrefetchHooks Function()
    >;
typedef $$CachedRequestsTableCreateCompanionBuilder = CachedRequestsCompanion Function({
  required String userId,
  required String id,
  required String clientId,
  required String providerId,
  required String service,
  required String note,
  required String status,
  required int revisions,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$CachedRequestsTableUpdateCompanionBuilder = CachedRequestsCompanion Function({
  Value<String> userId,
  Value<String> id,
  Value<String> clientId,
  Value<String> providerId,
  Value<String> service,
  Value<String> note,
  Value<String> status,
  Value<int> revisions,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$CachedRequestsTableFilterComposer extends Composer<_$LocalDatabase, $CachedRequestsTable> {
  $$CachedRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get providerId =>
      $composableBuilder(column: $table.providerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revisions =>
      $composableBuilder(column: $table.revisions, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CachedRequestsTableOrderingComposer extends Composer<_$LocalDatabase, $CachedRequestsTable> {
  $$CachedRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get providerId =>
      $composableBuilder(column: $table.providerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revisions =>
      $composableBuilder(column: $table.revisions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedRequestsTableAnnotationComposer extends Composer<_$LocalDatabase, $CachedRequestsTable> {
  $$CachedRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientId => $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(column: $table.providerId, builder: (column) => column);

  GeneratedColumn<String> get service => $composableBuilder(column: $table.service, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get revisions => $composableBuilder(column: $table.revisions, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CachedRequestsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CachedRequestsTable,
          CachedRequest,
          $$CachedRequestsTableFilterComposer,
          $$CachedRequestsTableOrderingComposer,
          $$CachedRequestsTableAnnotationComposer,
          $$CachedRequestsTableCreateCompanionBuilder,
          $$CachedRequestsTableUpdateCompanionBuilder,
          (CachedRequest, BaseReferences<_$LocalDatabase, $CachedRequestsTable, CachedRequest>),
          CachedRequest,
          PrefetchHooks Function()
        > {
  $$CachedRequestsTableTableManager(_$LocalDatabase db, $CachedRequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<String> service = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> revisions = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRequestsCompanion(
                userId: userId,
                id: id,
                clientId: clientId,
                providerId: providerId,
                service: service,
                note: note,
                status: status,
                revisions: revisions,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String id,
                required String clientId,
                required String providerId,
                required String service,
                required String note,
                required String status,
                required int revisions,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedRequestsCompanion.insert(
                userId: userId,
                id: id,
                clientId: clientId,
                providerId: providerId,
                service: service,
                note: note,
                status: status,
                revisions: revisions,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedRequestsTable, CachedRequest>(table),
                  BaseReferences<_$LocalDatabase, $CachedRequestsTable, CachedRequest>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CachedRequestsTable,
      CachedRequest,
      $$CachedRequestsTableFilterComposer,
      $$CachedRequestsTableOrderingComposer,
      $$CachedRequestsTableAnnotationComposer,
      $$CachedRequestsTableCreateCompanionBuilder,
      $$CachedRequestsTableUpdateCompanionBuilder,
      (CachedRequest, BaseReferences<_$LocalDatabase, $CachedRequestsTable, CachedRequest>),
      CachedRequest,
      PrefetchHooks Function()
    >;
typedef $$CachedProvidersTableCreateCompanionBuilder = CachedProvidersCompanion Function({
  required String userId,
  required String id,
  required String name,
  required bool verified,
  required String genres,
  required String services,
  required int priceFrom,
  required int capacity,
  required String bio,
  Value<int> rowid,
});
typedef $$CachedProvidersTableUpdateCompanionBuilder = CachedProvidersCompanion Function({
  Value<String> userId,
  Value<String> id,
  Value<String> name,
  Value<bool> verified,
  Value<String> genres,
  Value<String> services,
  Value<int> priceFrom,
  Value<int> capacity,
  Value<String> bio,
  Value<int> rowid,
});

class $$CachedProvidersTableFilterComposer extends Composer<_$LocalDatabase, $CachedProvidersTable> {
  $$CachedProvidersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get services =>
      $composableBuilder(column: $table.services, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priceFrom =>
      $composableBuilder(column: $table.priceFrom, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(column: $table.bio, builder: (column) => ColumnFilters(column));
}

class $$CachedProvidersTableOrderingComposer extends Composer<_$LocalDatabase, $CachedProvidersTable> {
  $$CachedProvidersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get services =>
      $composableBuilder(column: $table.services, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priceFrom =>
      $composableBuilder(column: $table.priceFrom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => ColumnOrderings(column));
}

class $$CachedProvidersTableAnnotationComposer extends Composer<_$LocalDatabase, $CachedProvidersTable> {
  $$CachedProvidersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get verified => $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<String> get genres => $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<String> get services => $composableBuilder(column: $table.services, builder: (column) => column);

  GeneratedColumn<int> get priceFrom => $composableBuilder(column: $table.priceFrom, builder: (column) => column);

  GeneratedColumn<int> get capacity => $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<String> get bio => $composableBuilder(column: $table.bio, builder: (column) => column);
}

class $$CachedProvidersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CachedProvidersTable,
          CachedProvider,
          $$CachedProvidersTableFilterComposer,
          $$CachedProvidersTableOrderingComposer,
          $$CachedProvidersTableAnnotationComposer,
          $$CachedProvidersTableCreateCompanionBuilder,
          $$CachedProvidersTableUpdateCompanionBuilder,
          (CachedProvider, BaseReferences<_$LocalDatabase, $CachedProvidersTable, CachedProvider>),
          CachedProvider,
          PrefetchHooks Function()
        > {
  $$CachedProvidersTableTableManager(_$LocalDatabase db, $CachedProvidersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedProvidersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedProvidersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedProvidersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<String> services = const Value.absent(),
                Value<int> priceFrom = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<String> bio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProvidersCompanion(
                userId: userId,
                id: id,
                name: name,
                verified: verified,
                genres: genres,
                services: services,
                priceFrom: priceFrom,
                capacity: capacity,
                bio: bio,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String id,
                required String name,
                required bool verified,
                required String genres,
                required String services,
                required int priceFrom,
                required int capacity,
                required String bio,
                Value<int> rowid = const Value.absent(),
              }) => CachedProvidersCompanion.insert(
                userId: userId,
                id: id,
                name: name,
                verified: verified,
                genres: genres,
                services: services,
                priceFrom: priceFrom,
                capacity: capacity,
                bio: bio,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedProvidersTable, CachedProvider>(table),
                  BaseReferences<_$LocalDatabase, $CachedProvidersTable, CachedProvider>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedProvidersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CachedProvidersTable,
      CachedProvider,
      $$CachedProvidersTableFilterComposer,
      $$CachedProvidersTableOrderingComposer,
      $$CachedProvidersTableAnnotationComposer,
      $$CachedProvidersTableCreateCompanionBuilder,
      $$CachedProvidersTableUpdateCompanionBuilder,
      (CachedProvider, BaseReferences<_$LocalDatabase, $CachedProvidersTable, CachedProvider>),
      CachedProvider,
      PrefetchHooks Function()
    >;
typedef $$CachedClientsTableCreateCompanionBuilder = CachedClientsCompanion Function({
  required String userId,
  required String id,
  required String name,
  Value<int> rowid,
});
typedef $$CachedClientsTableUpdateCompanionBuilder = CachedClientsCompanion Function({
  Value<String> userId,
  Value<String> id,
  Value<String> name,
  Value<int> rowid,
});

class $$CachedClientsTableFilterComposer extends Composer<_$LocalDatabase, $CachedClientsTable> {
  $$CachedClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));
}

class $$CachedClientsTableOrderingComposer extends Composer<_$LocalDatabase, $CachedClientsTable> {
  $$CachedClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));
}

class $$CachedClientsTableAnnotationComposer extends Composer<_$LocalDatabase, $CachedClientsTable> {
  $$CachedClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$CachedClientsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $CachedClientsTable,
          CachedClient,
          $$CachedClientsTableFilterComposer,
          $$CachedClientsTableOrderingComposer,
          $$CachedClientsTableAnnotationComposer,
          $$CachedClientsTableCreateCompanionBuilder,
          $$CachedClientsTableUpdateCompanionBuilder,
          (CachedClient, BaseReferences<_$LocalDatabase, $CachedClientsTable, CachedClient>),
          CachedClient,
          PrefetchHooks Function()
        > {
  $$CachedClientsTableTableManager(_$LocalDatabase db, $CachedClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CachedClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CachedClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CachedClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CachedClientsCompanion(userId: userId, id: id, name: name, rowid: rowid),
          createCompanionCallback: ({
            required String userId,
            required String id,
            required String name,
            Value<int> rowid = const Value.absent(),
          }) => CachedClientsCompanion.insert(userId: userId, id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedClientsTable, CachedClient>(table),
                  BaseReferences<_$LocalDatabase, $CachedClientsTable, CachedClient>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $CachedClientsTable,
      CachedClient,
      $$CachedClientsTableFilterComposer,
      $$CachedClientsTableOrderingComposer,
      $$CachedClientsTableAnnotationComposer,
      $$CachedClientsTableCreateCompanionBuilder,
      $$CachedClientsTableUpdateCompanionBuilder,
      (CachedClient, BaseReferences<_$LocalDatabase, $CachedClientsTable, CachedClient>),
      CachedClient,
      PrefetchHooks Function()
    >;
typedef $$RefreshesTableCreateCompanionBuilder = RefreshesCompanion Function({
  required String userId,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$RefreshesTableUpdateCompanionBuilder = RefreshesCompanion Function({
  Value<String> userId,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$RefreshesTableFilterComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$RefreshesTableOrderingComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$RefreshesTableAnnotationComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$RefreshesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RefreshesTable,
          RefreshRow,
          $$RefreshesTableFilterComposer,
          $$RefreshesTableOrderingComposer,
          $$RefreshesTableAnnotationComposer,
          $$RefreshesTableCreateCompanionBuilder,
          $$RefreshesTableUpdateCompanionBuilder,
          (RefreshRow, BaseReferences<_$LocalDatabase, $RefreshesTable, RefreshRow>),
          RefreshRow,
          PrefetchHooks Function()
        > {
  $$RefreshesTableTableManager(_$LocalDatabase db, $RefreshesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RefreshesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RefreshesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RefreshesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion(userId: userId, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String userId,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion.insert(userId: userId, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RefreshesTable, RefreshRow>(table),
                  BaseReferences<_$LocalDatabase, $RefreshesTable, RefreshRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefreshesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RefreshesTable,
      RefreshRow,
      $$RefreshesTableFilterComposer,
      $$RefreshesTableOrderingComposer,
      $$RefreshesTableAnnotationComposer,
      $$RefreshesTableCreateCompanionBuilder,
      $$RefreshesTableUpdateCompanionBuilder,
      (RefreshRow, BaseReferences<_$LocalDatabase, $RefreshesTable, RefreshRow>),
      RefreshRow,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder = PendingOperationsCompanion Function({
  required String key,
  required String userId,
  required String requestId,
  required String action,
  required String seen,
  required DateTime recordedAt,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastFailure,
  Value<int> rowid,
});
typedef $$PendingOperationsTableUpdateCompanionBuilder = PendingOperationsCompanion Function({
  Value<String> key,
  Value<String> userId,
  Value<String> requestId,
  Value<String> action,
  Value<String> seen,
  Value<DateTime> recordedAt,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastFailure,
  Value<int> rowid,
});

class $$PendingOperationsTableFilterComposer extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get seen => $composableBuilder(column: $table.seen, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastFailure =>
      $composableBuilder(column: $table.lastFailure, builder: (column) => ColumnFilters(column));
}

class $$PendingOperationsTableOrderingComposer extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastFailure =>
      $composableBuilder(column: $table.lastFailure, builder: (column) => ColumnOrderings(column));
}

class $$PendingOperationsTableAnnotationComposer extends Composer<_$LocalDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get action => $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get seen => $composableBuilder(column: $table.seen, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastFailure =>
      $composableBuilder(column: $table.lastFailure, builder: (column) => column);
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $PendingOperationsTable,
          PendingOperationRow,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (PendingOperationRow, BaseReferences<_$LocalDatabase, $PendingOperationsTable, PendingOperationRow>),
          PendingOperationRow,
          PrefetchHooks Function()
        > {
  $$PendingOperationsTableTableManager(_$LocalDatabase db, $PendingOperationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PendingOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> seen = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastFailure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion(
                key: key,
                userId: userId,
                requestId: requestId,
                action: action,
                seen: seen,
                recordedAt: recordedAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastFailure: lastFailure,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String userId,
                required String requestId,
                required String action,
                required String seen,
                required DateTime recordedAt,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastFailure = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingOperationsCompanion.insert(
                key: key,
                userId: userId,
                requestId: requestId,
                action: action,
                seen: seen,
                recordedAt: recordedAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastFailure: lastFailure,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOperationsTable, PendingOperationRow>(table),
                  BaseReferences<_$LocalDatabase, $PendingOperationsTable, PendingOperationRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $PendingOperationsTable,
      PendingOperationRow,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (PendingOperationRow, BaseReferences<_$LocalDatabase, $PendingOperationsTable, PendingOperationRow>),
      PendingOperationRow,
      PrefetchHooks Function()
    >;
typedef $$RejectedOperationsTableCreateCompanionBuilder = RejectedOperationsCompanion Function({
  required String key,
  required String userId,
  required String requestId,
  required String action,
  required String reason,
  required DateTime recordedAt,
  required DateTime rejectedAt,
  Value<int> rowid,
});
typedef $$RejectedOperationsTableUpdateCompanionBuilder = RejectedOperationsCompanion Function({
  Value<String> key,
  Value<String> userId,
  Value<String> requestId,
  Value<String> action,
  Value<String> reason,
  Value<DateTime> recordedAt,
  Value<DateTime> rejectedAt,
  Value<int> rowid,
});

class $$RejectedOperationsTableFilterComposer extends Composer<_$LocalDatabase, $RejectedOperationsTable> {
  $$RejectedOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get rejectedAt =>
      $composableBuilder(column: $table.rejectedAt, builder: (column) => ColumnFilters(column));
}

class $$RejectedOperationsTableOrderingComposer extends Composer<_$LocalDatabase, $RejectedOperationsTable> {
  $$RejectedOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get rejectedAt =>
      $composableBuilder(column: $table.rejectedAt, builder: (column) => ColumnOrderings(column));
}

class $$RejectedOperationsTableAnnotationComposer extends Composer<_$LocalDatabase, $RejectedOperationsTable> {
  $$RejectedOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get userId => $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get action => $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get rejectedAt =>
      $composableBuilder(column: $table.rejectedAt, builder: (column) => column);
}

class $$RejectedOperationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RejectedOperationsTable,
          RejectedOperationRow,
          $$RejectedOperationsTableFilterComposer,
          $$RejectedOperationsTableOrderingComposer,
          $$RejectedOperationsTableAnnotationComposer,
          $$RejectedOperationsTableCreateCompanionBuilder,
          $$RejectedOperationsTableUpdateCompanionBuilder,
          (RejectedOperationRow, BaseReferences<_$LocalDatabase, $RejectedOperationsTable, RejectedOperationRow>),
          RejectedOperationRow,
          PrefetchHooks Function()
        > {
  $$RejectedOperationsTableTableManager(_$LocalDatabase db, $RejectedOperationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RejectedOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RejectedOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RejectedOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<DateTime> rejectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RejectedOperationsCompanion(
                key: key,
                userId: userId,
                requestId: requestId,
                action: action,
                reason: reason,
                recordedAt: recordedAt,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String userId,
                required String requestId,
                required String action,
                required String reason,
                required DateTime recordedAt,
                required DateTime rejectedAt,
                Value<int> rowid = const Value.absent(),
              }) => RejectedOperationsCompanion.insert(
                key: key,
                userId: userId,
                requestId: requestId,
                action: action,
                reason: reason,
                recordedAt: recordedAt,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RejectedOperationsTable, RejectedOperationRow>(table),
                  BaseReferences<_$LocalDatabase, $RejectedOperationsTable, RejectedOperationRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RejectedOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RejectedOperationsTable,
      RejectedOperationRow,
      $$RejectedOperationsTableFilterComposer,
      $$RejectedOperationsTableOrderingComposer,
      $$RejectedOperationsTableAnnotationComposer,
      $$RejectedOperationsTableCreateCompanionBuilder,
      $$RejectedOperationsTableUpdateCompanionBuilder,
      (RejectedOperationRow, BaseReferences<_$LocalDatabase, $RejectedOperationsTable, RejectedOperationRow>),
      RejectedOperationRow,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$SavedUsersTableTableManager get savedUsers => $$SavedUsersTableTableManager(_db, _db.savedUsers);
  $$CachedRequestsTableTableManager get cachedRequests => $$CachedRequestsTableTableManager(_db, _db.cachedRequests);
  $$CachedProvidersTableTableManager get cachedProviders =>
      $$CachedProvidersTableTableManager(_db, _db.cachedProviders);
  $$CachedClientsTableTableManager get cachedClients => $$CachedClientsTableTableManager(_db, _db.cachedClients);
  $$RefreshesTableTableManager get refreshes => $$RefreshesTableTableManager(_db, _db.refreshes);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
  $$RejectedOperationsTableTableManager get rejectedOperations =>
      $$RejectedOperationsTableTableManager(_db, _db.rejectedOperations);
}
