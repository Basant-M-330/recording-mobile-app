// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalMeetingsTable extends LocalMeetings
    with TableInfo<$LocalMeetingsTable, LocalMeeting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMeetingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MeetingStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MeetingStatus>($LocalMeetingsTable.$converterstatus);
  static const VerificationMeta _backendIdMeta = const VerificationMeta(
    'backendId',
  );
  @override
  late final GeneratedColumn<String> backendId = GeneratedColumn<String>(
    'backend_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    startedAt,
    endedAt,
    status,
    backendId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_meetings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMeeting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('backend_id')) {
      context.handle(
        _backendIdMeta,
        backendId.isAcceptableOrUnknown(data['backend_id']!, _backendIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMeeting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMeeting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      status: $LocalMeetingsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      backendId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backend_id'],
      ),
    );
  }

  @override
  $LocalMeetingsTable createAlias(String alias) {
    return $LocalMeetingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MeetingStatus, String, String> $converterstatus =
      const EnumNameConverter<MeetingStatus>(MeetingStatus.values);
}

class LocalMeeting extends DataClass implements Insertable<LocalMeeting> {
  final String id;
  final String title;
  final DateTime startedAt;
  final DateTime? endedAt;
  final MeetingStatus status;
  final String? backendId;
  const LocalMeeting({
    required this.id,
    required this.title,
    required this.startedAt,
    this.endedAt,
    required this.status,
    this.backendId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    {
      map['status'] = Variable<String>(
        $LocalMeetingsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || backendId != null) {
      map['backend_id'] = Variable<String>(backendId);
    }
    return map;
  }

  LocalMeetingsCompanion toCompanion(bool nullToAbsent) {
    return LocalMeetingsCompanion(
      id: Value(id),
      title: Value(title),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      status: Value(status),
      backendId: backendId == null && nullToAbsent
          ? const Value.absent()
          : Value(backendId),
    );
  }

  factory LocalMeeting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMeeting(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      status: $LocalMeetingsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      backendId: serializer.fromJson<String?>(json['backendId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'status': serializer.toJson<String>(
        $LocalMeetingsTable.$converterstatus.toJson(status),
      ),
      'backendId': serializer.toJson<String?>(backendId),
    };
  }

  LocalMeeting copyWith({
    String? id,
    String? title,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    MeetingStatus? status,
    Value<String?> backendId = const Value.absent(),
  }) => LocalMeeting(
    id: id ?? this.id,
    title: title ?? this.title,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    status: status ?? this.status,
    backendId: backendId.present ? backendId.value : this.backendId,
  );
  LocalMeeting copyWithCompanion(LocalMeetingsCompanion data) {
    return LocalMeeting(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      status: data.status.present ? data.status.value : this.status,
      backendId: data.backendId.present ? data.backendId.value : this.backendId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMeeting(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status, ')
          ..write('backendId: $backendId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, startedAt, endedAt, status, backendId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMeeting &&
          other.id == this.id &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.status == this.status &&
          other.backendId == this.backendId);
}

class LocalMeetingsCompanion extends UpdateCompanion<LocalMeeting> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<MeetingStatus> status;
  final Value<String?> backendId;
  final Value<int> rowid;
  const LocalMeetingsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.backendId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMeetingsCompanion.insert({
    required String id,
    required String title,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required MeetingStatus status,
    this.backendId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<LocalMeeting> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? status,
    Expression<String>? backendId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (status != null) 'status': status,
      if (backendId != null) 'backend_id': backendId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMeetingsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<MeetingStatus>? status,
    Value<String?>? backendId,
    Value<int>? rowid,
  }) {
    return LocalMeetingsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      status: status ?? this.status,
      backendId: backendId ?? this.backendId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $LocalMeetingsTable.$converterstatus.toSql(status.value),
      );
    }
    if (backendId.present) {
      map['backend_id'] = Variable<String>(backendId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMeetingsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('status: $status, ')
          ..write('backendId: $backendId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRecordingsTable extends LocalRecordings
    with TableInfo<$LocalRecordingsTable, LocalRecording> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meetingIdMeta = const VerificationMeta(
    'meetingId',
  );
  @override
  late final GeneratedColumn<String> meetingId = GeneratedColumn<String>(
    'meeting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_meetings (id)',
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
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('m4a'),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _finalizedAtMeta = const VerificationMeta(
    'finalizedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finalizedAt = GeneratedColumn<DateTime>(
    'finalized_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioIdMeta = const VerificationMeta(
    'audioId',
  );
  @override
  late final GeneratedColumn<String> audioId = GeneratedColumn<String>(
    'audio_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isStreamedMeta = const VerificationMeta(
    'isStreamed',
  );
  @override
  late final GeneratedColumn<bool> isStreamed = GeneratedColumn<bool>(
    'is_streamed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_streamed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _streamingAudioIdMeta = const VerificationMeta(
    'streamingAudioId',
  );
  @override
  late final GeneratedColumn<String> streamingAudioId = GeneratedColumn<String>(
    'streaming_audio_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordingFinishedMeta = const VerificationMeta(
    'recordingFinished',
  );
  @override
  late final GeneratedColumn<bool> recordingFinished = GeneratedColumn<bool>(
    'recording_finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recording_finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _streamingFinalizedAtMeta =
      const VerificationMeta('streamingFinalizedAt');
  @override
  late final GeneratedColumn<DateTime> streamingFinalizedAt =
      GeneratedColumn<DateTime>(
        'streaming_finalized_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    meetingId,
    filePath,
    format,
    durationMs,
    fileSizeBytes,
    createdAt,
    finalizedAt,
    audioId,
    isStreamed,
    streamingAudioId,
    recordingFinished,
    streamingFinalizedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRecording> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('meeting_id')) {
      context.handle(
        _meetingIdMeta,
        meetingId.isAcceptableOrUnknown(data['meeting_id']!, _meetingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_meetingIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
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
    if (data.containsKey('finalized_at')) {
      context.handle(
        _finalizedAtMeta,
        finalizedAt.isAcceptableOrUnknown(
          data['finalized_at']!,
          _finalizedAtMeta,
        ),
      );
    }
    if (data.containsKey('audio_id')) {
      context.handle(
        _audioIdMeta,
        audioId.isAcceptableOrUnknown(data['audio_id']!, _audioIdMeta),
      );
    }
    if (data.containsKey('is_streamed')) {
      context.handle(
        _isStreamedMeta,
        isStreamed.isAcceptableOrUnknown(data['is_streamed']!, _isStreamedMeta),
      );
    }
    if (data.containsKey('streaming_audio_id')) {
      context.handle(
        _streamingAudioIdMeta,
        streamingAudioId.isAcceptableOrUnknown(
          data['streaming_audio_id']!,
          _streamingAudioIdMeta,
        ),
      );
    }
    if (data.containsKey('recording_finished')) {
      context.handle(
        _recordingFinishedMeta,
        recordingFinished.isAcceptableOrUnknown(
          data['recording_finished']!,
          _recordingFinishedMeta,
        ),
      );
    }
    if (data.containsKey('streaming_finalized_at')) {
      context.handle(
        _streamingFinalizedAtMeta,
        streamingFinalizedAt.isAcceptableOrUnknown(
          data['streaming_finalized_at']!,
          _streamingFinalizedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRecording map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRecording(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      meetingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      finalizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finalized_at'],
      ),
      audioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_id'],
      ),
      isStreamed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_streamed'],
      )!,
      streamingAudioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}streaming_audio_id'],
      ),
      recordingFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recording_finished'],
      )!,
      streamingFinalizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}streaming_finalized_at'],
      ),
    );
  }

  @override
  $LocalRecordingsTable createAlias(String alias) {
    return $LocalRecordingsTable(attachedDatabase, alias);
  }
}

class LocalRecording extends DataClass implements Insertable<LocalRecording> {
  final String id;
  final String meetingId;
  final String filePath;
  final String format;
  final int? durationMs;
  final int? fileSizeBytes;
  final DateTime createdAt;
  final DateTime? finalizedAt;
  final String? audioId;
  final bool isStreamed;
  final String? streamingAudioId;
  final bool recordingFinished;
  final DateTime? streamingFinalizedAt;
  const LocalRecording({
    required this.id,
    required this.meetingId,
    required this.filePath,
    required this.format,
    this.durationMs,
    this.fileSizeBytes,
    required this.createdAt,
    this.finalizedAt,
    this.audioId,
    required this.isStreamed,
    this.streamingAudioId,
    required this.recordingFinished,
    this.streamingFinalizedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['meeting_id'] = Variable<String>(meetingId);
    map['file_path'] = Variable<String>(filePath);
    map['format'] = Variable<String>(format);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || fileSizeBytes != null) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || finalizedAt != null) {
      map['finalized_at'] = Variable<DateTime>(finalizedAt);
    }
    if (!nullToAbsent || audioId != null) {
      map['audio_id'] = Variable<String>(audioId);
    }
    map['is_streamed'] = Variable<bool>(isStreamed);
    if (!nullToAbsent || streamingAudioId != null) {
      map['streaming_audio_id'] = Variable<String>(streamingAudioId);
    }
    map['recording_finished'] = Variable<bool>(recordingFinished);
    if (!nullToAbsent || streamingFinalizedAt != null) {
      map['streaming_finalized_at'] = Variable<DateTime>(streamingFinalizedAt);
    }
    return map;
  }

  LocalRecordingsCompanion toCompanion(bool nullToAbsent) {
    return LocalRecordingsCompanion(
      id: Value(id),
      meetingId: Value(meetingId),
      filePath: Value(filePath),
      format: Value(format),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      fileSizeBytes: fileSizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSizeBytes),
      createdAt: Value(createdAt),
      finalizedAt: finalizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finalizedAt),
      audioId: audioId == null && nullToAbsent
          ? const Value.absent()
          : Value(audioId),
      isStreamed: Value(isStreamed),
      streamingAudioId: streamingAudioId == null && nullToAbsent
          ? const Value.absent()
          : Value(streamingAudioId),
      recordingFinished: Value(recordingFinished),
      streamingFinalizedAt: streamingFinalizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(streamingFinalizedAt),
    );
  }

  factory LocalRecording.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRecording(
      id: serializer.fromJson<String>(json['id']),
      meetingId: serializer.fromJson<String>(json['meetingId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      format: serializer.fromJson<String>(json['format']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      fileSizeBytes: serializer.fromJson<int?>(json['fileSizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      finalizedAt: serializer.fromJson<DateTime?>(json['finalizedAt']),
      audioId: serializer.fromJson<String?>(json['audioId']),
      isStreamed: serializer.fromJson<bool>(json['isStreamed']),
      streamingAudioId: serializer.fromJson<String?>(json['streamingAudioId']),
      recordingFinished: serializer.fromJson<bool>(json['recordingFinished']),
      streamingFinalizedAt: serializer.fromJson<DateTime?>(
        json['streamingFinalizedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'meetingId': serializer.toJson<String>(meetingId),
      'filePath': serializer.toJson<String>(filePath),
      'format': serializer.toJson<String>(format),
      'durationMs': serializer.toJson<int?>(durationMs),
      'fileSizeBytes': serializer.toJson<int?>(fileSizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'finalizedAt': serializer.toJson<DateTime?>(finalizedAt),
      'audioId': serializer.toJson<String?>(audioId),
      'isStreamed': serializer.toJson<bool>(isStreamed),
      'streamingAudioId': serializer.toJson<String?>(streamingAudioId),
      'recordingFinished': serializer.toJson<bool>(recordingFinished),
      'streamingFinalizedAt': serializer.toJson<DateTime?>(
        streamingFinalizedAt,
      ),
    };
  }

  LocalRecording copyWith({
    String? id,
    String? meetingId,
    String? filePath,
    String? format,
    Value<int?> durationMs = const Value.absent(),
    Value<int?> fileSizeBytes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> finalizedAt = const Value.absent(),
    Value<String?> audioId = const Value.absent(),
    bool? isStreamed,
    Value<String?> streamingAudioId = const Value.absent(),
    bool? recordingFinished,
    Value<DateTime?> streamingFinalizedAt = const Value.absent(),
  }) => LocalRecording(
    id: id ?? this.id,
    meetingId: meetingId ?? this.meetingId,
    filePath: filePath ?? this.filePath,
    format: format ?? this.format,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    fileSizeBytes: fileSizeBytes.present
        ? fileSizeBytes.value
        : this.fileSizeBytes,
    createdAt: createdAt ?? this.createdAt,
    finalizedAt: finalizedAt.present ? finalizedAt.value : this.finalizedAt,
    audioId: audioId.present ? audioId.value : this.audioId,
    isStreamed: isStreamed ?? this.isStreamed,
    streamingAudioId: streamingAudioId.present
        ? streamingAudioId.value
        : this.streamingAudioId,
    recordingFinished: recordingFinished ?? this.recordingFinished,
    streamingFinalizedAt: streamingFinalizedAt.present
        ? streamingFinalizedAt.value
        : this.streamingFinalizedAt,
  );
  LocalRecording copyWithCompanion(LocalRecordingsCompanion data) {
    return LocalRecording(
      id: data.id.present ? data.id.value : this.id,
      meetingId: data.meetingId.present ? data.meetingId.value : this.meetingId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      format: data.format.present ? data.format.value : this.format,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finalizedAt: data.finalizedAt.present
          ? data.finalizedAt.value
          : this.finalizedAt,
      audioId: data.audioId.present ? data.audioId.value : this.audioId,
      isStreamed: data.isStreamed.present
          ? data.isStreamed.value
          : this.isStreamed,
      streamingAudioId: data.streamingAudioId.present
          ? data.streamingAudioId.value
          : this.streamingAudioId,
      recordingFinished: data.recordingFinished.present
          ? data.recordingFinished.value
          : this.recordingFinished,
      streamingFinalizedAt: data.streamingFinalizedAt.present
          ? data.streamingFinalizedAt.value
          : this.streamingFinalizedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecording(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('filePath: $filePath, ')
          ..write('format: $format, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('audioId: $audioId, ')
          ..write('isStreamed: $isStreamed, ')
          ..write('streamingAudioId: $streamingAudioId, ')
          ..write('recordingFinished: $recordingFinished, ')
          ..write('streamingFinalizedAt: $streamingFinalizedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    meetingId,
    filePath,
    format,
    durationMs,
    fileSizeBytes,
    createdAt,
    finalizedAt,
    audioId,
    isStreamed,
    streamingAudioId,
    recordingFinished,
    streamingFinalizedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRecording &&
          other.id == this.id &&
          other.meetingId == this.meetingId &&
          other.filePath == this.filePath &&
          other.format == this.format &&
          other.durationMs == this.durationMs &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.createdAt == this.createdAt &&
          other.finalizedAt == this.finalizedAt &&
          other.audioId == this.audioId &&
          other.isStreamed == this.isStreamed &&
          other.streamingAudioId == this.streamingAudioId &&
          other.recordingFinished == this.recordingFinished &&
          other.streamingFinalizedAt == this.streamingFinalizedAt);
}

class LocalRecordingsCompanion extends UpdateCompanion<LocalRecording> {
  final Value<String> id;
  final Value<String> meetingId;
  final Value<String> filePath;
  final Value<String> format;
  final Value<int?> durationMs;
  final Value<int?> fileSizeBytes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> finalizedAt;
  final Value<String?> audioId;
  final Value<bool> isStreamed;
  final Value<String?> streamingAudioId;
  final Value<bool> recordingFinished;
  final Value<DateTime?> streamingFinalizedAt;
  final Value<int> rowid;
  const LocalRecordingsCompanion({
    this.id = const Value.absent(),
    this.meetingId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.format = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finalizedAt = const Value.absent(),
    this.audioId = const Value.absent(),
    this.isStreamed = const Value.absent(),
    this.streamingAudioId = const Value.absent(),
    this.recordingFinished = const Value.absent(),
    this.streamingFinalizedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRecordingsCompanion.insert({
    required String id,
    required String meetingId,
    required String filePath,
    this.format = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    required DateTime createdAt,
    this.finalizedAt = const Value.absent(),
    this.audioId = const Value.absent(),
    this.isStreamed = const Value.absent(),
    this.streamingAudioId = const Value.absent(),
    this.recordingFinished = const Value.absent(),
    this.streamingFinalizedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       meetingId = Value(meetingId),
       filePath = Value(filePath),
       createdAt = Value(createdAt);
  static Insertable<LocalRecording> custom({
    Expression<String>? id,
    Expression<String>? meetingId,
    Expression<String>? filePath,
    Expression<String>? format,
    Expression<int>? durationMs,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? finalizedAt,
    Expression<String>? audioId,
    Expression<bool>? isStreamed,
    Expression<String>? streamingAudioId,
    Expression<bool>? recordingFinished,
    Expression<DateTime>? streamingFinalizedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meetingId != null) 'meeting_id': meetingId,
      if (filePath != null) 'file_path': filePath,
      if (format != null) 'format': format,
      if (durationMs != null) 'duration_ms': durationMs,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (finalizedAt != null) 'finalized_at': finalizedAt,
      if (audioId != null) 'audio_id': audioId,
      if (isStreamed != null) 'is_streamed': isStreamed,
      if (streamingAudioId != null) 'streaming_audio_id': streamingAudioId,
      if (recordingFinished != null) 'recording_finished': recordingFinished,
      if (streamingFinalizedAt != null)
        'streaming_finalized_at': streamingFinalizedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRecordingsCompanion copyWith({
    Value<String>? id,
    Value<String>? meetingId,
    Value<String>? filePath,
    Value<String>? format,
    Value<int?>? durationMs,
    Value<int?>? fileSizeBytes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? finalizedAt,
    Value<String?>? audioId,
    Value<bool>? isStreamed,
    Value<String?>? streamingAudioId,
    Value<bool>? recordingFinished,
    Value<DateTime?>? streamingFinalizedAt,
    Value<int>? rowid,
  }) {
    return LocalRecordingsCompanion(
      id: id ?? this.id,
      meetingId: meetingId ?? this.meetingId,
      filePath: filePath ?? this.filePath,
      format: format ?? this.format,
      durationMs: durationMs ?? this.durationMs,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
      finalizedAt: finalizedAt ?? this.finalizedAt,
      audioId: audioId ?? this.audioId,
      isStreamed: isStreamed ?? this.isStreamed,
      streamingAudioId: streamingAudioId ?? this.streamingAudioId,
      recordingFinished: recordingFinished ?? this.recordingFinished,
      streamingFinalizedAt: streamingFinalizedAt ?? this.streamingFinalizedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (meetingId.present) {
      map['meeting_id'] = Variable<String>(meetingId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (finalizedAt.present) {
      map['finalized_at'] = Variable<DateTime>(finalizedAt.value);
    }
    if (audioId.present) {
      map['audio_id'] = Variable<String>(audioId.value);
    }
    if (isStreamed.present) {
      map['is_streamed'] = Variable<bool>(isStreamed.value);
    }
    if (streamingAudioId.present) {
      map['streaming_audio_id'] = Variable<String>(streamingAudioId.value);
    }
    if (recordingFinished.present) {
      map['recording_finished'] = Variable<bool>(recordingFinished.value);
    }
    if (streamingFinalizedAt.present) {
      map['streaming_finalized_at'] = Variable<DateTime>(
        streamingFinalizedAt.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRecordingsCompanion(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('filePath: $filePath, ')
          ..write('format: $format, ')
          ..write('durationMs: $durationMs, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('audioId: $audioId, ')
          ..write('isStreamed: $isStreamed, ')
          ..write('streamingAudioId: $streamingAudioId, ')
          ..write('recordingFinished: $recordingFinished, ')
          ..write('streamingFinalizedAt: $streamingFinalizedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UploadQueueEntriesTable extends UploadQueueEntries
    with TableInfo<$UploadQueueEntriesTable, UploadQueueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UploadQueueEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<String> recordingId = GeneratedColumn<String>(
    'recording_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_recordings (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<UploadStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UploadStatus>($UploadQueueEntriesTable.$converterstatus);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordingId,
    status,
    attempts,
    createdAt,
    lastAttemptAt,
    nextAttemptAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upload_queue_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<UploadQueueEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingIdMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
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
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UploadQueueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UploadQueueEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recording_id'],
      )!,
      status: $UploadQueueEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $UploadQueueEntriesTable createAlias(String alias) {
    return $UploadQueueEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UploadStatus, String, String> $converterstatus =
      const EnumNameConverter<UploadStatus>(UploadStatus.values);
}

class UploadQueueEntry extends DataClass
    implements Insertable<UploadQueueEntry> {
  final String id;
  final String recordingId;
  final UploadStatus status;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final DateTime? nextAttemptAt;
  final String? lastError;
  const UploadQueueEntry({
    required this.id,
    required this.recordingId,
    required this.status,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
    this.nextAttemptAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recording_id'] = Variable<String>(recordingId);
    {
      map['status'] = Variable<String>(
        $UploadQueueEntriesTable.$converterstatus.toSql(status),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  UploadQueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return UploadQueueEntriesCompanion(
      id: Value(id),
      recordingId: Value(recordingId),
      status: Value(status),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory UploadQueueEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UploadQueueEntry(
      id: serializer.fromJson<String>(json['id']),
      recordingId: serializer.fromJson<String>(json['recordingId']),
      status: $UploadQueueEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordingId': serializer.toJson<String>(recordingId),
      'status': serializer.toJson<String>(
        $UploadQueueEntriesTable.$converterstatus.toJson(status),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  UploadQueueEntry copyWith({
    String? id,
    String? recordingId,
    UploadStatus? status,
    int? attempts,
    DateTime? createdAt,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => UploadQueueEntry(
    id: id ?? this.id,
    recordingId: recordingId ?? this.recordingId,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    createdAt: createdAt ?? this.createdAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  UploadQueueEntry copyWithCompanion(UploadQueueEntriesCompanion data) {
    return UploadQueueEntry(
      id: data.id.present ? data.id.value : this.id,
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UploadQueueEntry(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordingId,
    status,
    attempts,
    createdAt,
    lastAttemptAt,
    nextAttemptAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UploadQueueEntry &&
          other.id == this.id &&
          other.recordingId == this.recordingId &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError);
}

class UploadQueueEntriesCompanion extends UpdateCompanion<UploadQueueEntry> {
  final Value<String> id;
  final Value<String> recordingId;
  final Value<UploadStatus> status;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const UploadQueueEntriesCompanion({
    this.id = const Value.absent(),
    this.recordingId = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UploadQueueEntriesCompanion.insert({
    required String id,
    required String recordingId,
    required UploadStatus status,
    this.attempts = const Value.absent(),
    required DateTime createdAt,
    this.lastAttemptAt = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordingId = Value(recordingId),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<UploadQueueEntry> custom({
    Expression<String>? id,
    Expression<String>? recordingId,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordingId != null) 'recording_id': recordingId,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UploadQueueEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? recordingId,
    Value<UploadStatus>? status,
    Value<int>? attempts,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastAttemptAt,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return UploadQueueEntriesCompanion(
      id: id ?? this.id,
      recordingId: recordingId ?? this.recordingId,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordingId.present) {
      map['recording_id'] = Variable<String>(recordingId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $UploadQueueEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UploadQueueEntriesCompanion(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordingRecoveryTable extends RecordingRecovery
    with TableInfo<$RecordingRecoveryTable, RecordingRecoveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingRecoveryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _meetingIdMeta = const VerificationMeta(
    'meetingId',
  );
  @override
  late final GeneratedColumn<String> meetingId = GeneratedColumn<String>(
    'meeting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastHeartbeatAtMeta = const VerificationMeta(
    'lastHeartbeatAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastHeartbeatAt =
      GeneratedColumn<DateTime>(
        'last_heartbeat_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    meetingId,
    filePath,
    startedAt,
    lastHeartbeatAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recording_recovery';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordingRecoveryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meeting_id')) {
      context.handle(
        _meetingIdMeta,
        meetingId.isAcceptableOrUnknown(data['meeting_id']!, _meetingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_meetingIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('last_heartbeat_at')) {
      context.handle(
        _lastHeartbeatAtMeta,
        lastHeartbeatAt.isAcceptableOrUnknown(
          data['last_heartbeat_at']!,
          _lastHeartbeatAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastHeartbeatAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {meetingId};
  @override
  RecordingRecoveryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordingRecoveryRow(
      meetingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      lastHeartbeatAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_heartbeat_at'],
      )!,
    );
  }

  @override
  $RecordingRecoveryTable createAlias(String alias) {
    return $RecordingRecoveryTable(attachedDatabase, alias);
  }
}

class RecordingRecoveryRow extends DataClass
    implements Insertable<RecordingRecoveryRow> {
  final String meetingId;
  final String filePath;
  final DateTime startedAt;
  final DateTime lastHeartbeatAt;
  const RecordingRecoveryRow({
    required this.meetingId,
    required this.filePath,
    required this.startedAt,
    required this.lastHeartbeatAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meeting_id'] = Variable<String>(meetingId);
    map['file_path'] = Variable<String>(filePath);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt);
    return map;
  }

  RecordingRecoveryCompanion toCompanion(bool nullToAbsent) {
    return RecordingRecoveryCompanion(
      meetingId: Value(meetingId),
      filePath: Value(filePath),
      startedAt: Value(startedAt),
      lastHeartbeatAt: Value(lastHeartbeatAt),
    );
  }

  factory RecordingRecoveryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordingRecoveryRow(
      meetingId: serializer.fromJson<String>(json['meetingId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      lastHeartbeatAt: serializer.fromJson<DateTime>(json['lastHeartbeatAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'meetingId': serializer.toJson<String>(meetingId),
      'filePath': serializer.toJson<String>(filePath),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'lastHeartbeatAt': serializer.toJson<DateTime>(lastHeartbeatAt),
    };
  }

  RecordingRecoveryRow copyWith({
    String? meetingId,
    String? filePath,
    DateTime? startedAt,
    DateTime? lastHeartbeatAt,
  }) => RecordingRecoveryRow(
    meetingId: meetingId ?? this.meetingId,
    filePath: filePath ?? this.filePath,
    startedAt: startedAt ?? this.startedAt,
    lastHeartbeatAt: lastHeartbeatAt ?? this.lastHeartbeatAt,
  );
  RecordingRecoveryRow copyWithCompanion(RecordingRecoveryCompanion data) {
    return RecordingRecoveryRow(
      meetingId: data.meetingId.present ? data.meetingId.value : this.meetingId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      lastHeartbeatAt: data.lastHeartbeatAt.present
          ? data.lastHeartbeatAt.value
          : this.lastHeartbeatAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordingRecoveryRow(')
          ..write('meetingId: $meetingId, ')
          ..write('filePath: $filePath, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(meetingId, filePath, startedAt, lastHeartbeatAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordingRecoveryRow &&
          other.meetingId == this.meetingId &&
          other.filePath == this.filePath &&
          other.startedAt == this.startedAt &&
          other.lastHeartbeatAt == this.lastHeartbeatAt);
}

class RecordingRecoveryCompanion extends UpdateCompanion<RecordingRecoveryRow> {
  final Value<String> meetingId;
  final Value<String> filePath;
  final Value<DateTime> startedAt;
  final Value<DateTime> lastHeartbeatAt;
  final Value<int> rowid;
  const RecordingRecoveryCompanion({
    this.meetingId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.lastHeartbeatAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordingRecoveryCompanion.insert({
    required String meetingId,
    required String filePath,
    required DateTime startedAt,
    required DateTime lastHeartbeatAt,
    this.rowid = const Value.absent(),
  }) : meetingId = Value(meetingId),
       filePath = Value(filePath),
       startedAt = Value(startedAt),
       lastHeartbeatAt = Value(lastHeartbeatAt);
  static Insertable<RecordingRecoveryRow> custom({
    Expression<String>? meetingId,
    Expression<String>? filePath,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? lastHeartbeatAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (meetingId != null) 'meeting_id': meetingId,
      if (filePath != null) 'file_path': filePath,
      if (startedAt != null) 'started_at': startedAt,
      if (lastHeartbeatAt != null) 'last_heartbeat_at': lastHeartbeatAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordingRecoveryCompanion copyWith({
    Value<String>? meetingId,
    Value<String>? filePath,
    Value<DateTime>? startedAt,
    Value<DateTime>? lastHeartbeatAt,
    Value<int>? rowid,
  }) {
    return RecordingRecoveryCompanion(
      meetingId: meetingId ?? this.meetingId,
      filePath: filePath ?? this.filePath,
      startedAt: startedAt ?? this.startedAt,
      lastHeartbeatAt: lastHeartbeatAt ?? this.lastHeartbeatAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (meetingId.present) {
      map['meeting_id'] = Variable<String>(meetingId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (lastHeartbeatAt.present) {
      map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingRecoveryCompanion(')
          ..write('meetingId: $meetingId, ')
          ..write('filePath: $filePath, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAudioChunksTable extends LocalAudioChunks
    with TableInfo<$LocalAudioChunksTable, LocalAudioChunk> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAudioChunksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordingIdMeta = const VerificationMeta(
    'recordingId',
  );
  @override
  late final GeneratedColumn<String> recordingId = GeneratedColumn<String>(
    'recording_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_recordings (id)',
    ),
  );
  static const VerificationMeta _chunkIndexMeta = const VerificationMeta(
    'chunkIndex',
  );
  @override
  late final GeneratedColumn<int> chunkIndex = GeneratedColumn<int>(
    'chunk_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<UploadStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UploadStatus>($LocalAudioChunksTable.$converterstatus);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordingId,
    chunkIndex,
    filePath,
    status,
    attempts,
    createdAt,
    lastAttemptAt,
    nextAttemptAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_audio_chunks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalAudioChunk> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recording_id')) {
      context.handle(
        _recordingIdMeta,
        recordingId.isAcceptableOrUnknown(
          data['recording_id']!,
          _recordingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordingIdMeta);
    }
    if (data.containsKey('chunk_index')) {
      context.handle(
        _chunkIndexMeta,
        chunkIndex.isAcceptableOrUnknown(data['chunk_index']!, _chunkIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_chunkIndexMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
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
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalAudioChunk map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAudioChunk(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recording_id'],
      )!,
      chunkIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chunk_index'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      status: $LocalAudioChunksTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $LocalAudioChunksTable createAlias(String alias) {
    return $LocalAudioChunksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UploadStatus, String, String> $converterstatus =
      const EnumNameConverter<UploadStatus>(UploadStatus.values);
}

class LocalAudioChunk extends DataClass implements Insertable<LocalAudioChunk> {
  final String id;
  final String recordingId;
  final int chunkIndex;
  final String filePath;
  final UploadStatus status;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final DateTime? nextAttemptAt;
  final String? lastError;
  const LocalAudioChunk({
    required this.id,
    required this.recordingId,
    required this.chunkIndex,
    required this.filePath,
    required this.status,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
    this.nextAttemptAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recording_id'] = Variable<String>(recordingId);
    map['chunk_index'] = Variable<int>(chunkIndex);
    map['file_path'] = Variable<String>(filePath);
    {
      map['status'] = Variable<String>(
        $LocalAudioChunksTable.$converterstatus.toSql(status),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  LocalAudioChunksCompanion toCompanion(bool nullToAbsent) {
    return LocalAudioChunksCompanion(
      id: Value(id),
      recordingId: Value(recordingId),
      chunkIndex: Value(chunkIndex),
      filePath: Value(filePath),
      status: Value(status),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory LocalAudioChunk.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAudioChunk(
      id: serializer.fromJson<String>(json['id']),
      recordingId: serializer.fromJson<String>(json['recordingId']),
      chunkIndex: serializer.fromJson<int>(json['chunkIndex']),
      filePath: serializer.fromJson<String>(json['filePath']),
      status: $LocalAudioChunksTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordingId': serializer.toJson<String>(recordingId),
      'chunkIndex': serializer.toJson<int>(chunkIndex),
      'filePath': serializer.toJson<String>(filePath),
      'status': serializer.toJson<String>(
        $LocalAudioChunksTable.$converterstatus.toJson(status),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  LocalAudioChunk copyWith({
    String? id,
    String? recordingId,
    int? chunkIndex,
    String? filePath,
    UploadStatus? status,
    int? attempts,
    DateTime? createdAt,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => LocalAudioChunk(
    id: id ?? this.id,
    recordingId: recordingId ?? this.recordingId,
    chunkIndex: chunkIndex ?? this.chunkIndex,
    filePath: filePath ?? this.filePath,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    createdAt: createdAt ?? this.createdAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  LocalAudioChunk copyWithCompanion(LocalAudioChunksCompanion data) {
    return LocalAudioChunk(
      id: data.id.present ? data.id.value : this.id,
      recordingId: data.recordingId.present
          ? data.recordingId.value
          : this.recordingId,
      chunkIndex: data.chunkIndex.present
          ? data.chunkIndex.value
          : this.chunkIndex,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAudioChunk(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('filePath: $filePath, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordingId,
    chunkIndex,
    filePath,
    status,
    attempts,
    createdAt,
    lastAttemptAt,
    nextAttemptAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAudioChunk &&
          other.id == this.id &&
          other.recordingId == this.recordingId &&
          other.chunkIndex == this.chunkIndex &&
          other.filePath == this.filePath &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastError == this.lastError);
}

class LocalAudioChunksCompanion extends UpdateCompanion<LocalAudioChunk> {
  final Value<String> id;
  final Value<String> recordingId;
  final Value<int> chunkIndex;
  final Value<String> filePath;
  final Value<UploadStatus> status;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const LocalAudioChunksCompanion({
    this.id = const Value.absent(),
    this.recordingId = const Value.absent(),
    this.chunkIndex = const Value.absent(),
    this.filePath = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAudioChunksCompanion.insert({
    required String id,
    required String recordingId,
    required int chunkIndex,
    required String filePath,
    required UploadStatus status,
    this.attempts = const Value.absent(),
    required DateTime createdAt,
    this.lastAttemptAt = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordingId = Value(recordingId),
       chunkIndex = Value(chunkIndex),
       filePath = Value(filePath),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<LocalAudioChunk> custom({
    Expression<String>? id,
    Expression<String>? recordingId,
    Expression<int>? chunkIndex,
    Expression<String>? filePath,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordingId != null) 'recording_id': recordingId,
      if (chunkIndex != null) 'chunk_index': chunkIndex,
      if (filePath != null) 'file_path': filePath,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAudioChunksCompanion copyWith({
    Value<String>? id,
    Value<String>? recordingId,
    Value<int>? chunkIndex,
    Value<String>? filePath,
    Value<UploadStatus>? status,
    Value<int>? attempts,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastAttemptAt,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return LocalAudioChunksCompanion(
      id: id ?? this.id,
      recordingId: recordingId ?? this.recordingId,
      chunkIndex: chunkIndex ?? this.chunkIndex,
      filePath: filePath ?? this.filePath,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordingId.present) {
      map['recording_id'] = Variable<String>(recordingId.value);
    }
    if (chunkIndex.present) {
      map['chunk_index'] = Variable<int>(chunkIndex.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $LocalAudioChunksTable.$converterstatus.toSql(status.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAudioChunksCompanion(')
          ..write('id: $id, ')
          ..write('recordingId: $recordingId, ')
          ..write('chunkIndex: $chunkIndex, ')
          ..write('filePath: $filePath, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalMeetingsTable localMeetings = $LocalMeetingsTable(this);
  late final $LocalRecordingsTable localRecordings = $LocalRecordingsTable(
    this,
  );
  late final $UploadQueueEntriesTable uploadQueueEntries =
      $UploadQueueEntriesTable(this);
  late final $RecordingRecoveryTable recordingRecovery =
      $RecordingRecoveryTable(this);
  late final $LocalAudioChunksTable localAudioChunks = $LocalAudioChunksTable(
    this,
  );
  late final MeetingsDao meetingsDao = MeetingsDao(this as AppDatabase);
  late final RecordingsDao recordingsDao = RecordingsDao(this as AppDatabase);
  late final UploadQueueDao uploadQueueDao = UploadQueueDao(
    this as AppDatabase,
  );
  late final RecordingRecoveryDao recordingRecoveryDao = RecordingRecoveryDao(
    this as AppDatabase,
  );
  late final AudioChunksDao audioChunksDao = AudioChunksDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localMeetings,
    localRecordings,
    uploadQueueEntries,
    recordingRecovery,
    localAudioChunks,
  ];
}

typedef $$LocalMeetingsTableCreateCompanionBuilder =
    LocalMeetingsCompanion Function({
      required String id,
      required String title,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      required MeetingStatus status,
      Value<String?> backendId,
      Value<int> rowid,
    });
typedef $$LocalMeetingsTableUpdateCompanionBuilder =
    LocalMeetingsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<MeetingStatus> status,
      Value<String?> backendId,
      Value<int> rowid,
    });

final class $$LocalMeetingsTableReferences
    extends BaseReferences<_$AppDatabase, $LocalMeetingsTable, LocalMeeting> {
  $$LocalMeetingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LocalRecordingsTable, List<LocalRecording>>
  _localRecordingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localRecordings,
    aliasName: $_aliasNameGenerator(
      db.localMeetings.id,
      db.localRecordings.meetingId,
    ),
  );

  $$LocalRecordingsTableProcessedTableManager get localRecordingsRefs {
    final manager = $$LocalRecordingsTableTableManager(
      $_db,
      $_db.localRecordings,
    ).filter((f) => f.meetingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localRecordingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalMeetingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMeetingsTable> {
  $$LocalMeetingsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MeetingStatus, MeetingStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get backendId => $composableBuilder(
    column: $table.backendId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> localRecordingsRefs(
    Expression<bool> Function($$LocalRecordingsTableFilterComposer f) f,
  ) {
    final $$LocalRecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableFilterComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalMeetingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMeetingsTable> {
  $$LocalMeetingsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backendId => $composableBuilder(
    column: $table.backendId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMeetingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMeetingsTable> {
  $$LocalMeetingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MeetingStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get backendId =>
      $composableBuilder(column: $table.backendId, builder: (column) => column);

  Expression<T> localRecordingsRefs<T extends Object>(
    Expression<T> Function($$LocalRecordingsTableAnnotationComposer a) f,
  ) {
    final $$LocalRecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalMeetingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMeetingsTable,
          LocalMeeting,
          $$LocalMeetingsTableFilterComposer,
          $$LocalMeetingsTableOrderingComposer,
          $$LocalMeetingsTableAnnotationComposer,
          $$LocalMeetingsTableCreateCompanionBuilder,
          $$LocalMeetingsTableUpdateCompanionBuilder,
          (LocalMeeting, $$LocalMeetingsTableReferences),
          LocalMeeting,
          PrefetchHooks Function({bool localRecordingsRefs})
        > {
  $$LocalMeetingsTableTableManager(_$AppDatabase db, $LocalMeetingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMeetingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMeetingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMeetingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<MeetingStatus> status = const Value.absent(),
                Value<String?> backendId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMeetingsCompanion(
                id: id,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                backendId: backendId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required MeetingStatus status,
                Value<String?> backendId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMeetingsCompanion.insert(
                id: id,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                status: status,
                backendId: backendId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalMeetingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localRecordingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localRecordingsRefs) db.localRecordings,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localRecordingsRefs)
                    await $_getPrefetchedData<
                      LocalMeeting,
                      $LocalMeetingsTable,
                      LocalRecording
                    >(
                      currentTable: table,
                      referencedTable: $$LocalMeetingsTableReferences
                          ._localRecordingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalMeetingsTableReferences(
                            db,
                            table,
                            p0,
                          ).localRecordingsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.meetingId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalMeetingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMeetingsTable,
      LocalMeeting,
      $$LocalMeetingsTableFilterComposer,
      $$LocalMeetingsTableOrderingComposer,
      $$LocalMeetingsTableAnnotationComposer,
      $$LocalMeetingsTableCreateCompanionBuilder,
      $$LocalMeetingsTableUpdateCompanionBuilder,
      (LocalMeeting, $$LocalMeetingsTableReferences),
      LocalMeeting,
      PrefetchHooks Function({bool localRecordingsRefs})
    >;
typedef $$LocalRecordingsTableCreateCompanionBuilder =
    LocalRecordingsCompanion Function({
      required String id,
      required String meetingId,
      required String filePath,
      Value<String> format,
      Value<int?> durationMs,
      Value<int?> fileSizeBytes,
      required DateTime createdAt,
      Value<DateTime?> finalizedAt,
      Value<String?> audioId,
      Value<bool> isStreamed,
      Value<String?> streamingAudioId,
      Value<bool> recordingFinished,
      Value<DateTime?> streamingFinalizedAt,
      Value<int> rowid,
    });
typedef $$LocalRecordingsTableUpdateCompanionBuilder =
    LocalRecordingsCompanion Function({
      Value<String> id,
      Value<String> meetingId,
      Value<String> filePath,
      Value<String> format,
      Value<int?> durationMs,
      Value<int?> fileSizeBytes,
      Value<DateTime> createdAt,
      Value<DateTime?> finalizedAt,
      Value<String?> audioId,
      Value<bool> isStreamed,
      Value<String?> streamingAudioId,
      Value<bool> recordingFinished,
      Value<DateTime?> streamingFinalizedAt,
      Value<int> rowid,
    });

final class $$LocalRecordingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocalRecordingsTable, LocalRecording> {
  $$LocalRecordingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalMeetingsTable _meetingIdTable(_$AppDatabase db) =>
      db.localMeetings.createAlias(
        $_aliasNameGenerator(db.localRecordings.meetingId, db.localMeetings.id),
      );

  $$LocalMeetingsTableProcessedTableManager get meetingId {
    final $_column = $_itemColumn<String>('meeting_id')!;

    final manager = $$LocalMeetingsTableTableManager(
      $_db,
      $_db.localMeetings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$UploadQueueEntriesTable, List<UploadQueueEntry>>
  _uploadQueueEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.uploadQueueEntries,
        aliasName: $_aliasNameGenerator(
          db.localRecordings.id,
          db.uploadQueueEntries.recordingId,
        ),
      );

  $$UploadQueueEntriesTableProcessedTableManager get uploadQueueEntriesRefs {
    final manager = $$UploadQueueEntriesTableTableManager(
      $_db,
      $_db.uploadQueueEntries,
    ).filter((f) => f.recordingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _uploadQueueEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalAudioChunksTable, List<LocalAudioChunk>>
  _localAudioChunksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localAudioChunks,
    aliasName: $_aliasNameGenerator(
      db.localRecordings.id,
      db.localAudioChunks.recordingId,
    ),
  );

  $$LocalAudioChunksTableProcessedTableManager get localAudioChunksRefs {
    final manager = $$LocalAudioChunksTableTableManager(
      $_db,
      $_db.localAudioChunks,
    ).filter((f) => f.recordingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localAudioChunksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalRecordingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableFilterComposer({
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

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioId => $composableBuilder(
    column: $table.audioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStreamed => $composableBuilder(
    column: $table.isStreamed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streamingAudioId => $composableBuilder(
    column: $table.streamingAudioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recordingFinished => $composableBuilder(
    column: $table.recordingFinished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get streamingFinalizedAt => $composableBuilder(
    column: $table.streamingFinalizedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalMeetingsTableFilterComposer get meetingId {
    final $$LocalMeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.localMeetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalMeetingsTableFilterComposer(
            $db: $db,
            $table: $db.localMeetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> uploadQueueEntriesRefs(
    Expression<bool> Function($$UploadQueueEntriesTableFilterComposer f) f,
  ) {
    final $$UploadQueueEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.uploadQueueEntries,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UploadQueueEntriesTableFilterComposer(
            $db: $db,
            $table: $db.uploadQueueEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localAudioChunksRefs(
    Expression<bool> Function($$LocalAudioChunksTableFilterComposer f) f,
  ) {
    final $$LocalAudioChunksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localAudioChunks,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalAudioChunksTableFilterComposer(
            $db: $db,
            $table: $db.localAudioChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalRecordingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableOrderingComposer({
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

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioId => $composableBuilder(
    column: $table.audioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStreamed => $composableBuilder(
    column: $table.isStreamed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streamingAudioId => $composableBuilder(
    column: $table.streamingAudioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recordingFinished => $composableBuilder(
    column: $table.recordingFinished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get streamingFinalizedAt => $composableBuilder(
    column: $table.streamingFinalizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalMeetingsTableOrderingComposer get meetingId {
    final $$LocalMeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.localMeetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalMeetingsTableOrderingComposer(
            $db: $db,
            $table: $db.localMeetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalRecordingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRecordingsTable> {
  $$LocalRecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finalizedAt => $composableBuilder(
    column: $table.finalizedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioId =>
      $composableBuilder(column: $table.audioId, builder: (column) => column);

  GeneratedColumn<bool> get isStreamed => $composableBuilder(
    column: $table.isStreamed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get streamingAudioId => $composableBuilder(
    column: $table.streamingAudioId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get recordingFinished => $composableBuilder(
    column: $table.recordingFinished,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get streamingFinalizedAt => $composableBuilder(
    column: $table.streamingFinalizedAt,
    builder: (column) => column,
  );

  $$LocalMeetingsTableAnnotationComposer get meetingId {
    final $$LocalMeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.localMeetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalMeetingsTableAnnotationComposer(
            $db: $db,
            $table: $db.localMeetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> uploadQueueEntriesRefs<T extends Object>(
    Expression<T> Function($$UploadQueueEntriesTableAnnotationComposer a) f,
  ) {
    final $$UploadQueueEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.uploadQueueEntries,
          getReferencedColumn: (t) => t.recordingId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UploadQueueEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.uploadQueueEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> localAudioChunksRefs<T extends Object>(
    Expression<T> Function($$LocalAudioChunksTableAnnotationComposer a) f,
  ) {
    final $$LocalAudioChunksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localAudioChunks,
      getReferencedColumn: (t) => t.recordingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalAudioChunksTableAnnotationComposer(
            $db: $db,
            $table: $db.localAudioChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalRecordingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalRecordingsTable,
          LocalRecording,
          $$LocalRecordingsTableFilterComposer,
          $$LocalRecordingsTableOrderingComposer,
          $$LocalRecordingsTableAnnotationComposer,
          $$LocalRecordingsTableCreateCompanionBuilder,
          $$LocalRecordingsTableUpdateCompanionBuilder,
          (LocalRecording, $$LocalRecordingsTableReferences),
          LocalRecording,
          PrefetchHooks Function({
            bool meetingId,
            bool uploadQueueEntriesRefs,
            bool localAudioChunksRefs,
          })
        > {
  $$LocalRecordingsTableTableManager(
    _$AppDatabase db,
    $LocalRecordingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRecordingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> meetingId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> finalizedAt = const Value.absent(),
                Value<String?> audioId = const Value.absent(),
                Value<bool> isStreamed = const Value.absent(),
                Value<String?> streamingAudioId = const Value.absent(),
                Value<bool> recordingFinished = const Value.absent(),
                Value<DateTime?> streamingFinalizedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecordingsCompanion(
                id: id,
                meetingId: meetingId,
                filePath: filePath,
                format: format,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
                finalizedAt: finalizedAt,
                audioId: audioId,
                isStreamed: isStreamed,
                streamingAudioId: streamingAudioId,
                recordingFinished: recordingFinished,
                streamingFinalizedAt: streamingFinalizedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String meetingId,
                required String filePath,
                Value<String> format = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> fileSizeBytes = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> finalizedAt = const Value.absent(),
                Value<String?> audioId = const Value.absent(),
                Value<bool> isStreamed = const Value.absent(),
                Value<String?> streamingAudioId = const Value.absent(),
                Value<bool> recordingFinished = const Value.absent(),
                Value<DateTime?> streamingFinalizedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalRecordingsCompanion.insert(
                id: id,
                meetingId: meetingId,
                filePath: filePath,
                format: format,
                durationMs: durationMs,
                fileSizeBytes: fileSizeBytes,
                createdAt: createdAt,
                finalizedAt: finalizedAt,
                audioId: audioId,
                isStreamed: isStreamed,
                streamingAudioId: streamingAudioId,
                recordingFinished: recordingFinished,
                streamingFinalizedAt: streamingFinalizedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalRecordingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                meetingId = false,
                uploadQueueEntriesRefs = false,
                localAudioChunksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (uploadQueueEntriesRefs) db.uploadQueueEntries,
                    if (localAudioChunksRefs) db.localAudioChunks,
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
                        if (meetingId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.meetingId,
                                    referencedTable:
                                        $$LocalRecordingsTableReferences
                                            ._meetingIdTable(db),
                                    referencedColumn:
                                        $$LocalRecordingsTableReferences
                                            ._meetingIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (uploadQueueEntriesRefs)
                        await $_getPrefetchedData<
                          LocalRecording,
                          $LocalRecordingsTable,
                          UploadQueueEntry
                        >(
                          currentTable: table,
                          referencedTable: $$LocalRecordingsTableReferences
                              ._uploadQueueEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalRecordingsTableReferences(
                                db,
                                table,
                                p0,
                              ).uploadQueueEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.recordingId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localAudioChunksRefs)
                        await $_getPrefetchedData<
                          LocalRecording,
                          $LocalRecordingsTable,
                          LocalAudioChunk
                        >(
                          currentTable: table,
                          referencedTable: $$LocalRecordingsTableReferences
                              ._localAudioChunksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalRecordingsTableReferences(
                                db,
                                table,
                                p0,
                              ).localAudioChunksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.recordingId == item.id,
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

typedef $$LocalRecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalRecordingsTable,
      LocalRecording,
      $$LocalRecordingsTableFilterComposer,
      $$LocalRecordingsTableOrderingComposer,
      $$LocalRecordingsTableAnnotationComposer,
      $$LocalRecordingsTableCreateCompanionBuilder,
      $$LocalRecordingsTableUpdateCompanionBuilder,
      (LocalRecording, $$LocalRecordingsTableReferences),
      LocalRecording,
      PrefetchHooks Function({
        bool meetingId,
        bool uploadQueueEntriesRefs,
        bool localAudioChunksRefs,
      })
    >;
typedef $$UploadQueueEntriesTableCreateCompanionBuilder =
    UploadQueueEntriesCompanion Function({
      required String id,
      required String recordingId,
      required UploadStatus status,
      Value<int> attempts,
      required DateTime createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$UploadQueueEntriesTableUpdateCompanionBuilder =
    UploadQueueEntriesCompanion Function({
      Value<String> id,
      Value<String> recordingId,
      Value<UploadStatus> status,
      Value<int> attempts,
      Value<DateTime> createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<int> rowid,
    });

final class $$UploadQueueEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UploadQueueEntriesTable,
          UploadQueueEntry
        > {
  $$UploadQueueEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalRecordingsTable _recordingIdTable(_$AppDatabase db) =>
      db.localRecordings.createAlias(
        $_aliasNameGenerator(
          db.uploadQueueEntries.recordingId,
          db.localRecordings.id,
        ),
      );

  $$LocalRecordingsTableProcessedTableManager get recordingId {
    final $_column = $_itemColumn<String>('recording_id')!;

    final manager = $$LocalRecordingsTableTableManager(
      $_db,
      $_db.localRecordings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UploadQueueEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $UploadQueueEntriesTable> {
  $$UploadQueueEntriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<UploadStatus, UploadStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalRecordingsTableFilterComposer get recordingId {
    final $$LocalRecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableFilterComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UploadQueueEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $UploadQueueEntriesTable> {
  $$UploadQueueEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalRecordingsTableOrderingComposer get recordingId {
    final $$LocalRecordingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableOrderingComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UploadQueueEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UploadQueueEntriesTable> {
  $$UploadQueueEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UploadStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$LocalRecordingsTableAnnotationComposer get recordingId {
    final $$LocalRecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UploadQueueEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UploadQueueEntriesTable,
          UploadQueueEntry,
          $$UploadQueueEntriesTableFilterComposer,
          $$UploadQueueEntriesTableOrderingComposer,
          $$UploadQueueEntriesTableAnnotationComposer,
          $$UploadQueueEntriesTableCreateCompanionBuilder,
          $$UploadQueueEntriesTableUpdateCompanionBuilder,
          (UploadQueueEntry, $$UploadQueueEntriesTableReferences),
          UploadQueueEntry,
          PrefetchHooks Function({bool recordingId})
        > {
  $$UploadQueueEntriesTableTableManager(
    _$AppDatabase db,
    $UploadQueueEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UploadQueueEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UploadQueueEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UploadQueueEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recordingId = const Value.absent(),
                Value<UploadStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UploadQueueEntriesCompanion(
                id: id,
                recordingId: recordingId,
                status: status,
                attempts: attempts,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recordingId,
                required UploadStatus status,
                Value<int> attempts = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UploadQueueEntriesCompanion.insert(
                id: id,
                recordingId: recordingId,
                status: status,
                attempts: attempts,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UploadQueueEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordingId = false}) {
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
                    if (recordingId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordingId,
                                referencedTable:
                                    $$UploadQueueEntriesTableReferences
                                        ._recordingIdTable(db),
                                referencedColumn:
                                    $$UploadQueueEntriesTableReferences
                                        ._recordingIdTable(db)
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

typedef $$UploadQueueEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UploadQueueEntriesTable,
      UploadQueueEntry,
      $$UploadQueueEntriesTableFilterComposer,
      $$UploadQueueEntriesTableOrderingComposer,
      $$UploadQueueEntriesTableAnnotationComposer,
      $$UploadQueueEntriesTableCreateCompanionBuilder,
      $$UploadQueueEntriesTableUpdateCompanionBuilder,
      (UploadQueueEntry, $$UploadQueueEntriesTableReferences),
      UploadQueueEntry,
      PrefetchHooks Function({bool recordingId})
    >;
typedef $$RecordingRecoveryTableCreateCompanionBuilder =
    RecordingRecoveryCompanion Function({
      required String meetingId,
      required String filePath,
      required DateTime startedAt,
      required DateTime lastHeartbeatAt,
      Value<int> rowid,
    });
typedef $$RecordingRecoveryTableUpdateCompanionBuilder =
    RecordingRecoveryCompanion Function({
      Value<String> meetingId,
      Value<String> filePath,
      Value<DateTime> startedAt,
      Value<DateTime> lastHeartbeatAt,
      Value<int> rowid,
    });

class $$RecordingRecoveryTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingRecoveryTable> {
  $$RecordingRecoveryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get meetingId => $composableBuilder(
    column: $table.meetingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordingRecoveryTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingRecoveryTable> {
  $$RecordingRecoveryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get meetingId => $composableBuilder(
    column: $table.meetingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordingRecoveryTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingRecoveryTable> {
  $$RecordingRecoveryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get meetingId =>
      $composableBuilder(column: $table.meetingId, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => column,
  );
}

class $$RecordingRecoveryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingRecoveryTable,
          RecordingRecoveryRow,
          $$RecordingRecoveryTableFilterComposer,
          $$RecordingRecoveryTableOrderingComposer,
          $$RecordingRecoveryTableAnnotationComposer,
          $$RecordingRecoveryTableCreateCompanionBuilder,
          $$RecordingRecoveryTableUpdateCompanionBuilder,
          (
            RecordingRecoveryRow,
            BaseReferences<
              _$AppDatabase,
              $RecordingRecoveryTable,
              RecordingRecoveryRow
            >,
          ),
          RecordingRecoveryRow,
          PrefetchHooks Function()
        > {
  $$RecordingRecoveryTableTableManager(
    _$AppDatabase db,
    $RecordingRecoveryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingRecoveryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingRecoveryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingRecoveryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> meetingId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> lastHeartbeatAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordingRecoveryCompanion(
                meetingId: meetingId,
                filePath: filePath,
                startedAt: startedAt,
                lastHeartbeatAt: lastHeartbeatAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String meetingId,
                required String filePath,
                required DateTime startedAt,
                required DateTime lastHeartbeatAt,
                Value<int> rowid = const Value.absent(),
              }) => RecordingRecoveryCompanion.insert(
                meetingId: meetingId,
                filePath: filePath,
                startedAt: startedAt,
                lastHeartbeatAt: lastHeartbeatAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordingRecoveryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingRecoveryTable,
      RecordingRecoveryRow,
      $$RecordingRecoveryTableFilterComposer,
      $$RecordingRecoveryTableOrderingComposer,
      $$RecordingRecoveryTableAnnotationComposer,
      $$RecordingRecoveryTableCreateCompanionBuilder,
      $$RecordingRecoveryTableUpdateCompanionBuilder,
      (
        RecordingRecoveryRow,
        BaseReferences<
          _$AppDatabase,
          $RecordingRecoveryTable,
          RecordingRecoveryRow
        >,
      ),
      RecordingRecoveryRow,
      PrefetchHooks Function()
    >;
typedef $$LocalAudioChunksTableCreateCompanionBuilder =
    LocalAudioChunksCompanion Function({
      required String id,
      required String recordingId,
      required int chunkIndex,
      required String filePath,
      required UploadStatus status,
      Value<int> attempts,
      required DateTime createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$LocalAudioChunksTableUpdateCompanionBuilder =
    LocalAudioChunksCompanion Function({
      Value<String> id,
      Value<String> recordingId,
      Value<int> chunkIndex,
      Value<String> filePath,
      Value<UploadStatus> status,
      Value<int> attempts,
      Value<DateTime> createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastError,
      Value<int> rowid,
    });

final class $$LocalAudioChunksTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocalAudioChunksTable, LocalAudioChunk> {
  $$LocalAudioChunksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalRecordingsTable _recordingIdTable(_$AppDatabase db) =>
      db.localRecordings.createAlias(
        $_aliasNameGenerator(
          db.localAudioChunks.recordingId,
          db.localRecordings.id,
        ),
      );

  $$LocalRecordingsTableProcessedTableManager get recordingId {
    final $_column = $_itemColumn<String>('recording_id')!;

    final manager = $$LocalRecordingsTableTableManager(
      $_db,
      $_db.localRecordings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalAudioChunksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAudioChunksTable> {
  $$LocalAudioChunksTableFilterComposer({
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

  ColumnFilters<int> get chunkIndex => $composableBuilder(
    column: $table.chunkIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UploadStatus, UploadStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalRecordingsTableFilterComposer get recordingId {
    final $$LocalRecordingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableFilterComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAudioChunksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAudioChunksTable> {
  $$LocalAudioChunksTableOrderingComposer({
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

  ColumnOrderings<int> get chunkIndex => $composableBuilder(
    column: $table.chunkIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalRecordingsTableOrderingComposer get recordingId {
    final $$LocalRecordingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableOrderingComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAudioChunksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAudioChunksTable> {
  $$LocalAudioChunksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get chunkIndex => $composableBuilder(
    column: $table.chunkIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UploadStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$LocalRecordingsTableAnnotationComposer get recordingId {
    final $$LocalRecordingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordingId,
      referencedTable: $db.localRecordings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalRecordingsTableAnnotationComposer(
            $db: $db,
            $table: $db.localRecordings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAudioChunksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAudioChunksTable,
          LocalAudioChunk,
          $$LocalAudioChunksTableFilterComposer,
          $$LocalAudioChunksTableOrderingComposer,
          $$LocalAudioChunksTableAnnotationComposer,
          $$LocalAudioChunksTableCreateCompanionBuilder,
          $$LocalAudioChunksTableUpdateCompanionBuilder,
          (LocalAudioChunk, $$LocalAudioChunksTableReferences),
          LocalAudioChunk,
          PrefetchHooks Function({bool recordingId})
        > {
  $$LocalAudioChunksTableTableManager(
    _$AppDatabase db,
    $LocalAudioChunksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAudioChunksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAudioChunksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAudioChunksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> recordingId = const Value.absent(),
                Value<int> chunkIndex = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<UploadStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAudioChunksCompanion(
                id: id,
                recordingId: recordingId,
                chunkIndex: chunkIndex,
                filePath: filePath,
                status: status,
                attempts: attempts,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String recordingId,
                required int chunkIndex,
                required String filePath,
                required UploadStatus status,
                Value<int> attempts = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalAudioChunksCompanion.insert(
                id: id,
                recordingId: recordingId,
                chunkIndex: chunkIndex,
                filePath: filePath,
                status: status,
                attempts: attempts,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                nextAttemptAt: nextAttemptAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalAudioChunksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordingId = false}) {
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
                    if (recordingId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordingId,
                                referencedTable:
                                    $$LocalAudioChunksTableReferences
                                        ._recordingIdTable(db),
                                referencedColumn:
                                    $$LocalAudioChunksTableReferences
                                        ._recordingIdTable(db)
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

typedef $$LocalAudioChunksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAudioChunksTable,
      LocalAudioChunk,
      $$LocalAudioChunksTableFilterComposer,
      $$LocalAudioChunksTableOrderingComposer,
      $$LocalAudioChunksTableAnnotationComposer,
      $$LocalAudioChunksTableCreateCompanionBuilder,
      $$LocalAudioChunksTableUpdateCompanionBuilder,
      (LocalAudioChunk, $$LocalAudioChunksTableReferences),
      LocalAudioChunk,
      PrefetchHooks Function({bool recordingId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalMeetingsTableTableManager get localMeetings =>
      $$LocalMeetingsTableTableManager(_db, _db.localMeetings);
  $$LocalRecordingsTableTableManager get localRecordings =>
      $$LocalRecordingsTableTableManager(_db, _db.localRecordings);
  $$UploadQueueEntriesTableTableManager get uploadQueueEntries =>
      $$UploadQueueEntriesTableTableManager(_db, _db.uploadQueueEntries);
  $$RecordingRecoveryTableTableManager get recordingRecovery =>
      $$RecordingRecoveryTableTableManager(_db, _db.recordingRecovery);
  $$LocalAudioChunksTableTableManager get localAudioChunks =>
      $$LocalAudioChunksTableTableManager(_db, _db.localAudioChunks);
}
