// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WritingRecordsTable extends WritingRecords
    with TableInfo<$WritingRecordsTable, WritingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WritingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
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
  static const VerificationMeta _toolIdMeta = const VerificationMeta('toolId');
  @override
  late final GeneratedColumn<String> toolId = GeneratedColumn<String>(
    'tool_id',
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
  static const VerificationMeta _inputTextMeta = const VerificationMeta(
    'inputText',
  );
  @override
  late final GeneratedColumn<String> inputText = GeneratedColumn<String>(
    'input_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputTextMeta = const VerificationMeta(
    'outputText',
  );
  @override
  late final GeneratedColumn<String> outputText = GeneratedColumn<String>(
    'output_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toneMeta = const VerificationMeta('tone');
  @override
  late final GeneratedColumn<String> tone = GeneratedColumn<String>(
    'tone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthSettingMeta = const VerificationMeta(
    'lengthSetting',
  );
  @override
  late final GeneratedColumn<String> lengthSetting = GeneratedColumn<String>(
    'length_setting',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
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
    ownerUserId,
    id,
    toolId,
    title,
    inputText,
    outputText,
    language,
    tone,
    lengthSetting,
    optionsJson,
    favorite,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'writing_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<WritingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tool_id')) {
      context.handle(
        _toolIdMeta,
        toolId.isAcceptableOrUnknown(data['tool_id']!, _toolIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toolIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('input_text')) {
      context.handle(
        _inputTextMeta,
        inputText.isAcceptableOrUnknown(data['input_text']!, _inputTextMeta),
      );
    } else if (isInserting) {
      context.missing(_inputTextMeta);
    }
    if (data.containsKey('output_text')) {
      context.handle(
        _outputTextMeta,
        outputText.isAcceptableOrUnknown(data['output_text']!, _outputTextMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('tone')) {
      context.handle(
        _toneMeta,
        tone.isAcceptableOrUnknown(data['tone']!, _toneMeta),
      );
    } else if (isInserting) {
      context.missing(_toneMeta);
    }
    if (data.containsKey('length_setting')) {
      context.handle(
        _lengthSettingMeta,
        lengthSetting.isAcceptableOrUnknown(
          data['length_setting']!,
          _lengthSettingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lengthSettingMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, id};
  @override
  WritingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WritingRecord(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      toolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      inputText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_text'],
      )!,
      outputText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_text'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      tone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tone'],
      )!,
      lengthSetting: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}length_setting'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WritingRecordsTable createAlias(String alias) {
    return $WritingRecordsTable(attachedDatabase, alias);
  }
}

class WritingRecord extends DataClass implements Insertable<WritingRecord> {
  final String ownerUserId;
  final String id;
  final String toolId;
  final String title;
  final String inputText;
  final String? outputText;
  final String language;
  final String tone;
  final String lengthSetting;
  final String optionsJson;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WritingRecord({
    required this.ownerUserId,
    required this.id,
    required this.toolId,
    required this.title,
    required this.inputText,
    this.outputText,
    required this.language,
    required this.tone,
    required this.lengthSetting,
    required this.optionsJson,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['id'] = Variable<String>(id);
    map['tool_id'] = Variable<String>(toolId);
    map['title'] = Variable<String>(title);
    map['input_text'] = Variable<String>(inputText);
    if (!nullToAbsent || outputText != null) {
      map['output_text'] = Variable<String>(outputText);
    }
    map['language'] = Variable<String>(language);
    map['tone'] = Variable<String>(tone);
    map['length_setting'] = Variable<String>(lengthSetting);
    map['options_json'] = Variable<String>(optionsJson);
    map['favorite'] = Variable<bool>(favorite);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WritingRecordsCompanion toCompanion(bool nullToAbsent) {
    return WritingRecordsCompanion(
      ownerUserId: Value(ownerUserId),
      id: Value(id),
      toolId: Value(toolId),
      title: Value(title),
      inputText: Value(inputText),
      outputText: outputText == null && nullToAbsent
          ? const Value.absent()
          : Value(outputText),
      language: Value(language),
      tone: Value(tone),
      lengthSetting: Value(lengthSetting),
      optionsJson: Value(optionsJson),
      favorite: Value(favorite),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WritingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WritingRecord(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      id: serializer.fromJson<String>(json['id']),
      toolId: serializer.fromJson<String>(json['toolId']),
      title: serializer.fromJson<String>(json['title']),
      inputText: serializer.fromJson<String>(json['inputText']),
      outputText: serializer.fromJson<String?>(json['outputText']),
      language: serializer.fromJson<String>(json['language']),
      tone: serializer.fromJson<String>(json['tone']),
      lengthSetting: serializer.fromJson<String>(json['lengthSetting']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'id': serializer.toJson<String>(id),
      'toolId': serializer.toJson<String>(toolId),
      'title': serializer.toJson<String>(title),
      'inputText': serializer.toJson<String>(inputText),
      'outputText': serializer.toJson<String?>(outputText),
      'language': serializer.toJson<String>(language),
      'tone': serializer.toJson<String>(tone),
      'lengthSetting': serializer.toJson<String>(lengthSetting),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'favorite': serializer.toJson<bool>(favorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WritingRecord copyWith({
    String? ownerUserId,
    String? id,
    String? toolId,
    String? title,
    String? inputText,
    Value<String?> outputText = const Value.absent(),
    String? language,
    String? tone,
    String? lengthSetting,
    String? optionsJson,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WritingRecord(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    id: id ?? this.id,
    toolId: toolId ?? this.toolId,
    title: title ?? this.title,
    inputText: inputText ?? this.inputText,
    outputText: outputText.present ? outputText.value : this.outputText,
    language: language ?? this.language,
    tone: tone ?? this.tone,
    lengthSetting: lengthSetting ?? this.lengthSetting,
    optionsJson: optionsJson ?? this.optionsJson,
    favorite: favorite ?? this.favorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WritingRecord copyWithCompanion(WritingRecordsCompanion data) {
    return WritingRecord(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      id: data.id.present ? data.id.value : this.id,
      toolId: data.toolId.present ? data.toolId.value : this.toolId,
      title: data.title.present ? data.title.value : this.title,
      inputText: data.inputText.present ? data.inputText.value : this.inputText,
      outputText: data.outputText.present
          ? data.outputText.value
          : this.outputText,
      language: data.language.present ? data.language.value : this.language,
      tone: data.tone.present ? data.tone.value : this.tone,
      lengthSetting: data.lengthSetting.present
          ? data.lengthSetting.value
          : this.lengthSetting,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WritingRecord(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('id: $id, ')
          ..write('toolId: $toolId, ')
          ..write('title: $title, ')
          ..write('inputText: $inputText, ')
          ..write('outputText: $outputText, ')
          ..write('language: $language, ')
          ..write('tone: $tone, ')
          ..write('lengthSetting: $lengthSetting, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    id,
    toolId,
    title,
    inputText,
    outputText,
    language,
    tone,
    lengthSetting,
    optionsJson,
    favorite,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WritingRecord &&
          other.ownerUserId == this.ownerUserId &&
          other.id == this.id &&
          other.toolId == this.toolId &&
          other.title == this.title &&
          other.inputText == this.inputText &&
          other.outputText == this.outputText &&
          other.language == this.language &&
          other.tone == this.tone &&
          other.lengthSetting == this.lengthSetting &&
          other.optionsJson == this.optionsJson &&
          other.favorite == this.favorite &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WritingRecordsCompanion extends UpdateCompanion<WritingRecord> {
  final Value<String> ownerUserId;
  final Value<String> id;
  final Value<String> toolId;
  final Value<String> title;
  final Value<String> inputText;
  final Value<String?> outputText;
  final Value<String> language;
  final Value<String> tone;
  final Value<String> lengthSetting;
  final Value<String> optionsJson;
  final Value<bool> favorite;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WritingRecordsCompanion({
    this.ownerUserId = const Value.absent(),
    this.id = const Value.absent(),
    this.toolId = const Value.absent(),
    this.title = const Value.absent(),
    this.inputText = const Value.absent(),
    this.outputText = const Value.absent(),
    this.language = const Value.absent(),
    this.tone = const Value.absent(),
    this.lengthSetting = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.favorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WritingRecordsCompanion.insert({
    required String ownerUserId,
    required String id,
    required String toolId,
    required String title,
    required String inputText,
    this.outputText = const Value.absent(),
    required String language,
    required String tone,
    required String lengthSetting,
    required String optionsJson,
    this.favorite = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       id = Value(id),
       toolId = Value(toolId),
       title = Value(title),
       inputText = Value(inputText),
       language = Value(language),
       tone = Value(tone),
       lengthSetting = Value(lengthSetting),
       optionsJson = Value(optionsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WritingRecord> custom({
    Expression<String>? ownerUserId,
    Expression<String>? id,
    Expression<String>? toolId,
    Expression<String>? title,
    Expression<String>? inputText,
    Expression<String>? outputText,
    Expression<String>? language,
    Expression<String>? tone,
    Expression<String>? lengthSetting,
    Expression<String>? optionsJson,
    Expression<bool>? favorite,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (id != null) 'id': id,
      if (toolId != null) 'tool_id': toolId,
      if (title != null) 'title': title,
      if (inputText != null) 'input_text': inputText,
      if (outputText != null) 'output_text': outputText,
      if (language != null) 'language': language,
      if (tone != null) 'tone': tone,
      if (lengthSetting != null) 'length_setting': lengthSetting,
      if (optionsJson != null) 'options_json': optionsJson,
      if (favorite != null) 'favorite': favorite,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WritingRecordsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? id,
    Value<String>? toolId,
    Value<String>? title,
    Value<String>? inputText,
    Value<String?>? outputText,
    Value<String>? language,
    Value<String>? tone,
    Value<String>? lengthSetting,
    Value<String>? optionsJson,
    Value<bool>? favorite,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WritingRecordsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      title: title ?? this.title,
      inputText: inputText ?? this.inputText,
      outputText: outputText ?? this.outputText,
      language: language ?? this.language,
      tone: tone ?? this.tone,
      lengthSetting: lengthSetting ?? this.lengthSetting,
      optionsJson: optionsJson ?? this.optionsJson,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (toolId.present) {
      map['tool_id'] = Variable<String>(toolId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (inputText.present) {
      map['input_text'] = Variable<String>(inputText.value);
    }
    if (outputText.present) {
      map['output_text'] = Variable<String>(outputText.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (tone.present) {
      map['tone'] = Variable<String>(tone.value);
    }
    if (lengthSetting.present) {
      map['length_setting'] = Variable<String>(lengthSetting.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('WritingRecordsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('id: $id, ')
          ..write('toolId: $toolId, ')
          ..write('title: $title, ')
          ..write('inputText: $inputText, ')
          ..write('outputText: $outputText, ')
          ..write('language: $language, ')
          ..write('tone: $tone, ')
          ..write('lengthSetting: $lengthSetting, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteToolsTable extends FavoriteTools
    with TableInfo<$FavoriteToolsTable, FavoriteTool> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteToolsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _toolNameMeta = const VerificationMeta(
    'toolName',
  );
  @override
  late final GeneratedColumn<String> toolName = GeneratedColumn<String>(
    'tool_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorySlugMeta = const VerificationMeta(
    'categorySlug',
  );
  @override
  late final GeneratedColumn<String> categorySlug = GeneratedColumn<String>(
    'category_slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortDescriptionMeta = const VerificationMeta(
    'shortDescription',
  );
  @override
  late final GeneratedColumn<String> shortDescription = GeneratedColumn<String>(
    'short_description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('build'),
  );
  static const VerificationMeta _executionModeMeta = const VerificationMeta(
    'executionMode',
  );
  @override
  late final GeneratedColumn<String> executionMode = GeneratedColumn<String>(
    'execution_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('offline'),
  );
  static const VerificationMeta _isPremiumMeta = const VerificationMeta(
    'isPremium',
  );
  @override
  late final GeneratedColumn<bool> isPremium = GeneratedColumn<bool>(
    'is_premium',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_premium" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('localOnly'),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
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
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    slug,
    toolName,
    categorySlug,
    categoryName,
    shortDescription,
    iconName,
    executionMode,
    isPremium,
    syncStatus,
    serverId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_tools';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteTool> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('tool_name')) {
      context.handle(
        _toolNameMeta,
        toolName.isAcceptableOrUnknown(data['tool_name']!, _toolNameMeta),
      );
    } else if (isInserting) {
      context.missing(_toolNameMeta);
    }
    if (data.containsKey('category_slug')) {
      context.handle(
        _categorySlugMeta,
        categorySlug.isAcceptableOrUnknown(
          data['category_slug']!,
          _categorySlugMeta,
        ),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('short_description')) {
      context.handle(
        _shortDescriptionMeta,
        shortDescription.isAcceptableOrUnknown(
          data['short_description']!,
          _shortDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    }
    if (data.containsKey('execution_mode')) {
      context.handle(
        _executionModeMeta,
        executionMode.isAcceptableOrUnknown(
          data['execution_mode']!,
          _executionModeMeta,
        ),
      );
    }
    if (data.containsKey('is_premium')) {
      context.handle(
        _isPremiumMeta,
        isPremium.isAcceptableOrUnknown(data['is_premium']!, _isPremiumMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, slug};
  @override
  FavoriteTool map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteTool(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      toolName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_name'],
      )!,
      categorySlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_slug'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      ),
      shortDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_description'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      executionMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}execution_mode'],
      )!,
      isPremium: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_premium'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoriteToolsTable createAlias(String alias) {
    return $FavoriteToolsTable(attachedDatabase, alias);
  }
}

class FavoriteTool extends DataClass implements Insertable<FavoriteTool> {
  final String ownerUserId;
  final String slug;
  final String toolName;
  final String? categorySlug;
  final String? categoryName;
  final String shortDescription;
  final String iconName;
  final String executionMode;
  final bool isPremium;
  final String syncStatus;
  final String? serverId;
  final DateTime createdAt;
  const FavoriteTool({
    required this.ownerUserId,
    required this.slug,
    required this.toolName,
    this.categorySlug,
    this.categoryName,
    required this.shortDescription,
    required this.iconName,
    required this.executionMode,
    required this.isPremium,
    required this.syncStatus,
    this.serverId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['slug'] = Variable<String>(slug);
    map['tool_name'] = Variable<String>(toolName);
    if (!nullToAbsent || categorySlug != null) {
      map['category_slug'] = Variable<String>(categorySlug);
    }
    if (!nullToAbsent || categoryName != null) {
      map['category_name'] = Variable<String>(categoryName);
    }
    map['short_description'] = Variable<String>(shortDescription);
    map['icon_name'] = Variable<String>(iconName);
    map['execution_mode'] = Variable<String>(executionMode);
    map['is_premium'] = Variable<bool>(isPremium);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoriteToolsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteToolsCompanion(
      ownerUserId: Value(ownerUserId),
      slug: Value(slug),
      toolName: Value(toolName),
      categorySlug: categorySlug == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySlug),
      categoryName: categoryName == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryName),
      shortDescription: Value(shortDescription),
      iconName: Value(iconName),
      executionMode: Value(executionMode),
      isPremium: Value(isPremium),
      syncStatus: Value(syncStatus),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      createdAt: Value(createdAt),
    );
  }

  factory FavoriteTool.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteTool(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      slug: serializer.fromJson<String>(json['slug']),
      toolName: serializer.fromJson<String>(json['toolName']),
      categorySlug: serializer.fromJson<String?>(json['categorySlug']),
      categoryName: serializer.fromJson<String?>(json['categoryName']),
      shortDescription: serializer.fromJson<String>(json['shortDescription']),
      iconName: serializer.fromJson<String>(json['iconName']),
      executionMode: serializer.fromJson<String>(json['executionMode']),
      isPremium: serializer.fromJson<bool>(json['isPremium']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'slug': serializer.toJson<String>(slug),
      'toolName': serializer.toJson<String>(toolName),
      'categorySlug': serializer.toJson<String?>(categorySlug),
      'categoryName': serializer.toJson<String?>(categoryName),
      'shortDescription': serializer.toJson<String>(shortDescription),
      'iconName': serializer.toJson<String>(iconName),
      'executionMode': serializer.toJson<String>(executionMode),
      'isPremium': serializer.toJson<bool>(isPremium),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'serverId': serializer.toJson<String?>(serverId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteTool copyWith({
    String? ownerUserId,
    String? slug,
    String? toolName,
    Value<String?> categorySlug = const Value.absent(),
    Value<String?> categoryName = const Value.absent(),
    String? shortDescription,
    String? iconName,
    String? executionMode,
    bool? isPremium,
    String? syncStatus,
    Value<String?> serverId = const Value.absent(),
    DateTime? createdAt,
  }) => FavoriteTool(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    slug: slug ?? this.slug,
    toolName: toolName ?? this.toolName,
    categorySlug: categorySlug.present ? categorySlug.value : this.categorySlug,
    categoryName: categoryName.present ? categoryName.value : this.categoryName,
    shortDescription: shortDescription ?? this.shortDescription,
    iconName: iconName ?? this.iconName,
    executionMode: executionMode ?? this.executionMode,
    isPremium: isPremium ?? this.isPremium,
    syncStatus: syncStatus ?? this.syncStatus,
    serverId: serverId.present ? serverId.value : this.serverId,
    createdAt: createdAt ?? this.createdAt,
  );
  FavoriteTool copyWithCompanion(FavoriteToolsCompanion data) {
    return FavoriteTool(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      slug: data.slug.present ? data.slug.value : this.slug,
      toolName: data.toolName.present ? data.toolName.value : this.toolName,
      categorySlug: data.categorySlug.present
          ? data.categorySlug.value
          : this.categorySlug,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      shortDescription: data.shortDescription.present
          ? data.shortDescription.value
          : this.shortDescription,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      executionMode: data.executionMode.present
          ? data.executionMode.value
          : this.executionMode,
      isPremium: data.isPremium.present ? data.isPremium.value : this.isPremium,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteTool(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('iconName: $iconName, ')
          ..write('executionMode: $executionMode, ')
          ..write('isPremium: $isPremium, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('serverId: $serverId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    slug,
    toolName,
    categorySlug,
    categoryName,
    shortDescription,
    iconName,
    executionMode,
    isPremium,
    syncStatus,
    serverId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteTool &&
          other.ownerUserId == this.ownerUserId &&
          other.slug == this.slug &&
          other.toolName == this.toolName &&
          other.categorySlug == this.categorySlug &&
          other.categoryName == this.categoryName &&
          other.shortDescription == this.shortDescription &&
          other.iconName == this.iconName &&
          other.executionMode == this.executionMode &&
          other.isPremium == this.isPremium &&
          other.syncStatus == this.syncStatus &&
          other.serverId == this.serverId &&
          other.createdAt == this.createdAt);
}

class FavoriteToolsCompanion extends UpdateCompanion<FavoriteTool> {
  final Value<String> ownerUserId;
  final Value<String> slug;
  final Value<String> toolName;
  final Value<String?> categorySlug;
  final Value<String?> categoryName;
  final Value<String> shortDescription;
  final Value<String> iconName;
  final Value<String> executionMode;
  final Value<bool> isPremium;
  final Value<String> syncStatus;
  final Value<String?> serverId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavoriteToolsCompanion({
    this.ownerUserId = const Value.absent(),
    this.slug = const Value.absent(),
    this.toolName = const Value.absent(),
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.shortDescription = const Value.absent(),
    this.iconName = const Value.absent(),
    this.executionMode = const Value.absent(),
    this.isPremium = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.serverId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteToolsCompanion.insert({
    this.ownerUserId = const Value.absent(),
    required String slug,
    required String toolName,
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.shortDescription = const Value.absent(),
    this.iconName = const Value.absent(),
    this.executionMode = const Value.absent(),
    this.isPremium = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.serverId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       toolName = Value(toolName),
       createdAt = Value(createdAt);
  static Insertable<FavoriteTool> custom({
    Expression<String>? ownerUserId,
    Expression<String>? slug,
    Expression<String>? toolName,
    Expression<String>? categorySlug,
    Expression<String>? categoryName,
    Expression<String>? shortDescription,
    Expression<String>? iconName,
    Expression<String>? executionMode,
    Expression<bool>? isPremium,
    Expression<String>? syncStatus,
    Expression<String>? serverId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (slug != null) 'slug': slug,
      if (toolName != null) 'tool_name': toolName,
      if (categorySlug != null) 'category_slug': categorySlug,
      if (categoryName != null) 'category_name': categoryName,
      if (shortDescription != null) 'short_description': shortDescription,
      if (iconName != null) 'icon_name': iconName,
      if (executionMode != null) 'execution_mode': executionMode,
      if (isPremium != null) 'is_premium': isPremium,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (serverId != null) 'server_id': serverId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteToolsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? slug,
    Value<String>? toolName,
    Value<String?>? categorySlug,
    Value<String?>? categoryName,
    Value<String>? shortDescription,
    Value<String>? iconName,
    Value<String>? executionMode,
    Value<bool>? isPremium,
    Value<String>? syncStatus,
    Value<String?>? serverId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoriteToolsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      slug: slug ?? this.slug,
      toolName: toolName ?? this.toolName,
      categorySlug: categorySlug ?? this.categorySlug,
      categoryName: categoryName ?? this.categoryName,
      shortDescription: shortDescription ?? this.shortDescription,
      iconName: iconName ?? this.iconName,
      executionMode: executionMode ?? this.executionMode,
      isPremium: isPremium ?? this.isPremium,
      syncStatus: syncStatus ?? this.syncStatus,
      serverId: serverId ?? this.serverId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (toolName.present) {
      map['tool_name'] = Variable<String>(toolName.value);
    }
    if (categorySlug.present) {
      map['category_slug'] = Variable<String>(categorySlug.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (shortDescription.present) {
      map['short_description'] = Variable<String>(shortDescription.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (executionMode.present) {
      map['execution_mode'] = Variable<String>(executionMode.value);
    }
    if (isPremium.present) {
      map['is_premium'] = Variable<bool>(isPremium.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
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
    return (StringBuffer('FavoriteToolsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('iconName: $iconName, ')
          ..write('executionMode: $executionMode, ')
          ..write('isPremium: $isPremium, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('serverId: $serverId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentToolsTable extends RecentTools
    with TableInfo<$RecentToolsTable, RecentTool> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentToolsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _toolNameMeta = const VerificationMeta(
    'toolName',
  );
  @override
  late final GeneratedColumn<String> toolName = GeneratedColumn<String>(
    'tool_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorySlugMeta = const VerificationMeta(
    'categorySlug',
  );
  @override
  late final GeneratedColumn<String> categorySlug = GeneratedColumn<String>(
    'category_slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSummaryMeta = const VerificationMeta(
    'lastSummary',
  );
  @override
  late final GeneratedColumn<String> lastSummary = GeneratedColumn<String>(
    'last_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _executionCountMeta = const VerificationMeta(
    'executionCount',
  );
  @override
  late final GeneratedColumn<int> executionCount = GeneratedColumn<int>(
    'execution_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    slug,
    toolName,
    categorySlug,
    categoryName,
    lastSummary,
    lastUsedAt,
    executionCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_tools';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentTool> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('tool_name')) {
      context.handle(
        _toolNameMeta,
        toolName.isAcceptableOrUnknown(data['tool_name']!, _toolNameMeta),
      );
    } else if (isInserting) {
      context.missing(_toolNameMeta);
    }
    if (data.containsKey('category_slug')) {
      context.handle(
        _categorySlugMeta,
        categorySlug.isAcceptableOrUnknown(
          data['category_slug']!,
          _categorySlugMeta,
        ),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('last_summary')) {
      context.handle(
        _lastSummaryMeta,
        lastSummary.isAcceptableOrUnknown(
          data['last_summary']!,
          _lastSummaryMeta,
        ),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUsedAtMeta);
    }
    if (data.containsKey('execution_count')) {
      context.handle(
        _executionCountMeta,
        executionCount.isAcceptableOrUnknown(
          data['execution_count']!,
          _executionCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, slug};
  @override
  RecentTool map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentTool(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      toolName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_name'],
      )!,
      categorySlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_slug'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      ),
      lastSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_summary'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      )!,
      executionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}execution_count'],
      )!,
    );
  }

  @override
  $RecentToolsTable createAlias(String alias) {
    return $RecentToolsTable(attachedDatabase, alias);
  }
}

class RecentTool extends DataClass implements Insertable<RecentTool> {
  final String ownerUserId;
  final String slug;
  final String toolName;
  final String? categorySlug;
  final String? categoryName;
  final String lastSummary;
  final DateTime lastUsedAt;
  final int executionCount;
  const RecentTool({
    required this.ownerUserId,
    required this.slug,
    required this.toolName,
    this.categorySlug,
    this.categoryName,
    required this.lastSummary,
    required this.lastUsedAt,
    required this.executionCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['slug'] = Variable<String>(slug);
    map['tool_name'] = Variable<String>(toolName);
    if (!nullToAbsent || categorySlug != null) {
      map['category_slug'] = Variable<String>(categorySlug);
    }
    if (!nullToAbsent || categoryName != null) {
      map['category_name'] = Variable<String>(categoryName);
    }
    map['last_summary'] = Variable<String>(lastSummary);
    map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    map['execution_count'] = Variable<int>(executionCount);
    return map;
  }

  RecentToolsCompanion toCompanion(bool nullToAbsent) {
    return RecentToolsCompanion(
      ownerUserId: Value(ownerUserId),
      slug: Value(slug),
      toolName: Value(toolName),
      categorySlug: categorySlug == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySlug),
      categoryName: categoryName == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryName),
      lastSummary: Value(lastSummary),
      lastUsedAt: Value(lastUsedAt),
      executionCount: Value(executionCount),
    );
  }

  factory RecentTool.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentTool(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      slug: serializer.fromJson<String>(json['slug']),
      toolName: serializer.fromJson<String>(json['toolName']),
      categorySlug: serializer.fromJson<String?>(json['categorySlug']),
      categoryName: serializer.fromJson<String?>(json['categoryName']),
      lastSummary: serializer.fromJson<String>(json['lastSummary']),
      lastUsedAt: serializer.fromJson<DateTime>(json['lastUsedAt']),
      executionCount: serializer.fromJson<int>(json['executionCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'slug': serializer.toJson<String>(slug),
      'toolName': serializer.toJson<String>(toolName),
      'categorySlug': serializer.toJson<String?>(categorySlug),
      'categoryName': serializer.toJson<String?>(categoryName),
      'lastSummary': serializer.toJson<String>(lastSummary),
      'lastUsedAt': serializer.toJson<DateTime>(lastUsedAt),
      'executionCount': serializer.toJson<int>(executionCount),
    };
  }

  RecentTool copyWith({
    String? ownerUserId,
    String? slug,
    String? toolName,
    Value<String?> categorySlug = const Value.absent(),
    Value<String?> categoryName = const Value.absent(),
    String? lastSummary,
    DateTime? lastUsedAt,
    int? executionCount,
  }) => RecentTool(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    slug: slug ?? this.slug,
    toolName: toolName ?? this.toolName,
    categorySlug: categorySlug.present ? categorySlug.value : this.categorySlug,
    categoryName: categoryName.present ? categoryName.value : this.categoryName,
    lastSummary: lastSummary ?? this.lastSummary,
    lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    executionCount: executionCount ?? this.executionCount,
  );
  RecentTool copyWithCompanion(RecentToolsCompanion data) {
    return RecentTool(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      slug: data.slug.present ? data.slug.value : this.slug,
      toolName: data.toolName.present ? data.toolName.value : this.toolName,
      categorySlug: data.categorySlug.present
          ? data.categorySlug.value
          : this.categorySlug,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      lastSummary: data.lastSummary.present
          ? data.lastSummary.value
          : this.lastSummary,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      executionCount: data.executionCount.present
          ? data.executionCount.value
          : this.executionCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentTool(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('lastSummary: $lastSummary, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('executionCount: $executionCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    slug,
    toolName,
    categorySlug,
    categoryName,
    lastSummary,
    lastUsedAt,
    executionCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentTool &&
          other.ownerUserId == this.ownerUserId &&
          other.slug == this.slug &&
          other.toolName == this.toolName &&
          other.categorySlug == this.categorySlug &&
          other.categoryName == this.categoryName &&
          other.lastSummary == this.lastSummary &&
          other.lastUsedAt == this.lastUsedAt &&
          other.executionCount == this.executionCount);
}

class RecentToolsCompanion extends UpdateCompanion<RecentTool> {
  final Value<String> ownerUserId;
  final Value<String> slug;
  final Value<String> toolName;
  final Value<String?> categorySlug;
  final Value<String?> categoryName;
  final Value<String> lastSummary;
  final Value<DateTime> lastUsedAt;
  final Value<int> executionCount;
  final Value<int> rowid;
  const RecentToolsCompanion({
    this.ownerUserId = const Value.absent(),
    this.slug = const Value.absent(),
    this.toolName = const Value.absent(),
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.lastSummary = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.executionCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentToolsCompanion.insert({
    this.ownerUserId = const Value.absent(),
    required String slug,
    required String toolName,
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.lastSummary = const Value.absent(),
    required DateTime lastUsedAt,
    this.executionCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       toolName = Value(toolName),
       lastUsedAt = Value(lastUsedAt);
  static Insertable<RecentTool> custom({
    Expression<String>? ownerUserId,
    Expression<String>? slug,
    Expression<String>? toolName,
    Expression<String>? categorySlug,
    Expression<String>? categoryName,
    Expression<String>? lastSummary,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? executionCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (slug != null) 'slug': slug,
      if (toolName != null) 'tool_name': toolName,
      if (categorySlug != null) 'category_slug': categorySlug,
      if (categoryName != null) 'category_name': categoryName,
      if (lastSummary != null) 'last_summary': lastSummary,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (executionCount != null) 'execution_count': executionCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentToolsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? slug,
    Value<String>? toolName,
    Value<String?>? categorySlug,
    Value<String?>? categoryName,
    Value<String>? lastSummary,
    Value<DateTime>? lastUsedAt,
    Value<int>? executionCount,
    Value<int>? rowid,
  }) {
    return RecentToolsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      slug: slug ?? this.slug,
      toolName: toolName ?? this.toolName,
      categorySlug: categorySlug ?? this.categorySlug,
      categoryName: categoryName ?? this.categoryName,
      lastSummary: lastSummary ?? this.lastSummary,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      executionCount: executionCount ?? this.executionCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (toolName.present) {
      map['tool_name'] = Variable<String>(toolName.value);
    }
    if (categorySlug.present) {
      map['category_slug'] = Variable<String>(categorySlug.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (lastSummary.present) {
      map['last_summary'] = Variable<String>(lastSummary.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (executionCount.present) {
      map['execution_count'] = Variable<int>(executionCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentToolsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('lastSummary: $lastSummary, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('executionCount: $executionCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ToolExecutionLogsTable extends ToolExecutionLogs
    with TableInfo<$ToolExecutionLogsTable, ToolExecutionLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ToolExecutionLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _toolNameMeta = const VerificationMeta(
    'toolName',
  );
  @override
  late final GeneratedColumn<String> toolName = GeneratedColumn<String>(
    'tool_name',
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
  static const VerificationMeta _safeSummaryMeta = const VerificationMeta(
    'safeSummary',
  );
  @override
  late final GeneratedColumn<String> safeSummary = GeneratedColumn<String>(
    'safe_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('localOnly'),
  );
  static const VerificationMeta _executedAtMeta = const VerificationMeta(
    'executedAt',
  );
  @override
  late final GeneratedColumn<DateTime> executedAt = GeneratedColumn<DateTime>(
    'executed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    slug,
    toolName,
    status,
    safeSummary,
    durationMs,
    syncStatus,
    executedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tool_execution_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ToolExecutionLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('tool_name')) {
      context.handle(
        _toolNameMeta,
        toolName.isAcceptableOrUnknown(data['tool_name']!, _toolNameMeta),
      );
    } else if (isInserting) {
      context.missing(_toolNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('safe_summary')) {
      context.handle(
        _safeSummaryMeta,
        safeSummary.isAcceptableOrUnknown(
          data['safe_summary']!,
          _safeSummaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_safeSummaryMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('executed_at')) {
      context.handle(
        _executedAtMeta,
        executedAt.isAcceptableOrUnknown(data['executed_at']!, _executedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_executedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ToolExecutionLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ToolExecutionLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      toolName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      safeSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}safe_summary'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      executedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}executed_at'],
      )!,
    );
  }

  @override
  $ToolExecutionLogsTable createAlias(String alias) {
    return $ToolExecutionLogsTable(attachedDatabase, alias);
  }
}

class ToolExecutionLog extends DataClass
    implements Insertable<ToolExecutionLog> {
  final int id;
  final String ownerUserId;
  final String slug;
  final String toolName;
  final String status;
  final String safeSummary;
  final int? durationMs;
  final String syncStatus;
  final DateTime executedAt;
  const ToolExecutionLog({
    required this.id,
    required this.ownerUserId,
    required this.slug,
    required this.toolName,
    required this.status,
    required this.safeSummary,
    this.durationMs,
    required this.syncStatus,
    required this.executedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['slug'] = Variable<String>(slug);
    map['tool_name'] = Variable<String>(toolName);
    map['status'] = Variable<String>(status);
    map['safe_summary'] = Variable<String>(safeSummary);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['executed_at'] = Variable<DateTime>(executedAt);
    return map;
  }

  ToolExecutionLogsCompanion toCompanion(bool nullToAbsent) {
    return ToolExecutionLogsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      slug: Value(slug),
      toolName: Value(toolName),
      status: Value(status),
      safeSummary: Value(safeSummary),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      syncStatus: Value(syncStatus),
      executedAt: Value(executedAt),
    );
  }

  factory ToolExecutionLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ToolExecutionLog(
      id: serializer.fromJson<int>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      slug: serializer.fromJson<String>(json['slug']),
      toolName: serializer.fromJson<String>(json['toolName']),
      status: serializer.fromJson<String>(json['status']),
      safeSummary: serializer.fromJson<String>(json['safeSummary']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      executedAt: serializer.fromJson<DateTime>(json['executedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'slug': serializer.toJson<String>(slug),
      'toolName': serializer.toJson<String>(toolName),
      'status': serializer.toJson<String>(status),
      'safeSummary': serializer.toJson<String>(safeSummary),
      'durationMs': serializer.toJson<int?>(durationMs),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'executedAt': serializer.toJson<DateTime>(executedAt),
    };
  }

  ToolExecutionLog copyWith({
    int? id,
    String? ownerUserId,
    String? slug,
    String? toolName,
    String? status,
    String? safeSummary,
    Value<int?> durationMs = const Value.absent(),
    String? syncStatus,
    DateTime? executedAt,
  }) => ToolExecutionLog(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    slug: slug ?? this.slug,
    toolName: toolName ?? this.toolName,
    status: status ?? this.status,
    safeSummary: safeSummary ?? this.safeSummary,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    syncStatus: syncStatus ?? this.syncStatus,
    executedAt: executedAt ?? this.executedAt,
  );
  ToolExecutionLog copyWithCompanion(ToolExecutionLogsCompanion data) {
    return ToolExecutionLog(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      slug: data.slug.present ? data.slug.value : this.slug,
      toolName: data.toolName.present ? data.toolName.value : this.toolName,
      status: data.status.present ? data.status.value : this.status,
      safeSummary: data.safeSummary.present
          ? data.safeSummary.value
          : this.safeSummary,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      executedAt: data.executedAt.present
          ? data.executedAt.value
          : this.executedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ToolExecutionLog(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('status: $status, ')
          ..write('safeSummary: $safeSummary, ')
          ..write('durationMs: $durationMs, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('executedAt: $executedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    slug,
    toolName,
    status,
    safeSummary,
    durationMs,
    syncStatus,
    executedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ToolExecutionLog &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.slug == this.slug &&
          other.toolName == this.toolName &&
          other.status == this.status &&
          other.safeSummary == this.safeSummary &&
          other.durationMs == this.durationMs &&
          other.syncStatus == this.syncStatus &&
          other.executedAt == this.executedAt);
}

class ToolExecutionLogsCompanion extends UpdateCompanion<ToolExecutionLog> {
  final Value<int> id;
  final Value<String> ownerUserId;
  final Value<String> slug;
  final Value<String> toolName;
  final Value<String> status;
  final Value<String> safeSummary;
  final Value<int?> durationMs;
  final Value<String> syncStatus;
  final Value<DateTime> executedAt;
  const ToolExecutionLogsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.slug = const Value.absent(),
    this.toolName = const Value.absent(),
    this.status = const Value.absent(),
    this.safeSummary = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.executedAt = const Value.absent(),
  });
  ToolExecutionLogsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    required String slug,
    required String toolName,
    required String status,
    required String safeSummary,
    this.durationMs = const Value.absent(),
    this.syncStatus = const Value.absent(),
    required DateTime executedAt,
  }) : slug = Value(slug),
       toolName = Value(toolName),
       status = Value(status),
       safeSummary = Value(safeSummary),
       executedAt = Value(executedAt);
  static Insertable<ToolExecutionLog> custom({
    Expression<int>? id,
    Expression<String>? ownerUserId,
    Expression<String>? slug,
    Expression<String>? toolName,
    Expression<String>? status,
    Expression<String>? safeSummary,
    Expression<int>? durationMs,
    Expression<String>? syncStatus,
    Expression<DateTime>? executedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (slug != null) 'slug': slug,
      if (toolName != null) 'tool_name': toolName,
      if (status != null) 'status': status,
      if (safeSummary != null) 'safe_summary': safeSummary,
      if (durationMs != null) 'duration_ms': durationMs,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (executedAt != null) 'executed_at': executedAt,
    });
  }

  ToolExecutionLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerUserId,
    Value<String>? slug,
    Value<String>? toolName,
    Value<String>? status,
    Value<String>? safeSummary,
    Value<int?>? durationMs,
    Value<String>? syncStatus,
    Value<DateTime>? executedAt,
  }) {
    return ToolExecutionLogsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      slug: slug ?? this.slug,
      toolName: toolName ?? this.toolName,
      status: status ?? this.status,
      safeSummary: safeSummary ?? this.safeSummary,
      durationMs: durationMs ?? this.durationMs,
      syncStatus: syncStatus ?? this.syncStatus,
      executedAt: executedAt ?? this.executedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (toolName.present) {
      map['tool_name'] = Variable<String>(toolName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (safeSummary.present) {
      map['safe_summary'] = Variable<String>(safeSummary.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (executedAt.present) {
      map['executed_at'] = Variable<DateTime>(executedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ToolExecutionLogsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('toolName: $toolName, ')
          ..write('status: $status, ')
          ..write('safeSummary: $safeSummary, ')
          ..write('durationMs: $durationMs, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('executedAt: $executedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalNotesTable extends LocalNotes
    with TableInfo<$LocalNotesTable, LocalNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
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
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('localOnly'),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _conflictServerTitleMeta =
      const VerificationMeta('conflictServerTitle');
  @override
  late final GeneratedColumn<String> conflictServerTitle =
      GeneratedColumn<String>(
        'conflict_server_title',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _conflictServerContentMeta =
      const VerificationMeta('conflictServerContent');
  @override
  late final GeneratedColumn<String> conflictServerContent =
      GeneratedColumn<String>(
        'conflict_server_content',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _conflictServerPinnedMeta =
      const VerificationMeta('conflictServerPinned');
  @override
  late final GeneratedColumn<bool> conflictServerPinned = GeneratedColumn<bool>(
    'conflict_server_pinned',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("conflict_server_pinned" IN (0, 1))',
    ),
  );
  static const VerificationMeta _conflictServerUpdatedAtMeta =
      const VerificationMeta('conflictServerUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> conflictServerUpdatedAt =
      GeneratedColumn<DateTime>(
        'conflict_server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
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
    ownerUserId,
    id,
    title,
    content,
    isPinned,
    syncStatus,
    isDeleted,
    serverId,
    serverVersion,
    serverUpdatedAt,
    conflictServerTitle,
    conflictServerContent,
    conflictServerPinned,
    conflictServerUpdatedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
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
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('conflict_server_title')) {
      context.handle(
        _conflictServerTitleMeta,
        conflictServerTitle.isAcceptableOrUnknown(
          data['conflict_server_title']!,
          _conflictServerTitleMeta,
        ),
      );
    }
    if (data.containsKey('conflict_server_content')) {
      context.handle(
        _conflictServerContentMeta,
        conflictServerContent.isAcceptableOrUnknown(
          data['conflict_server_content']!,
          _conflictServerContentMeta,
        ),
      );
    }
    if (data.containsKey('conflict_server_pinned')) {
      context.handle(
        _conflictServerPinnedMeta,
        conflictServerPinned.isAcceptableOrUnknown(
          data['conflict_server_pinned']!,
          _conflictServerPinnedMeta,
        ),
      );
    }
    if (data.containsKey('conflict_server_updated_at')) {
      context.handle(
        _conflictServerUpdatedAtMeta,
        conflictServerUpdatedAt.isAcceptableOrUnknown(
          data['conflict_server_updated_at']!,
          _conflictServerUpdatedAtMeta,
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, id};
  @override
  LocalNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNote(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      conflictServerTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_server_title'],
      ),
      conflictServerContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_server_content'],
      ),
      conflictServerPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}conflict_server_pinned'],
      ),
      conflictServerUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}conflict_server_updated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalNotesTable createAlias(String alias) {
    return $LocalNotesTable(attachedDatabase, alias);
  }
}

class LocalNote extends DataClass implements Insertable<LocalNote> {
  final String ownerUserId;
  final String id;
  final String title;
  final String content;
  final bool isPinned;
  final String syncStatus;
  final bool isDeleted;
  final String? serverId;
  final int? serverVersion;
  final DateTime? serverUpdatedAt;
  final String? conflictServerTitle;
  final String? conflictServerContent;
  final bool? conflictServerPinned;
  final DateTime? conflictServerUpdatedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalNote({
    required this.ownerUserId,
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.syncStatus,
    required this.isDeleted,
    this.serverId,
    this.serverVersion,
    this.serverUpdatedAt,
    this.conflictServerTitle,
    this.conflictServerContent,
    this.conflictServerPinned,
    this.conflictServerUpdatedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['sync_status'] = Variable<String>(syncStatus);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    if (!nullToAbsent || conflictServerTitle != null) {
      map['conflict_server_title'] = Variable<String>(conflictServerTitle);
    }
    if (!nullToAbsent || conflictServerContent != null) {
      map['conflict_server_content'] = Variable<String>(conflictServerContent);
    }
    if (!nullToAbsent || conflictServerPinned != null) {
      map['conflict_server_pinned'] = Variable<bool>(conflictServerPinned);
    }
    if (!nullToAbsent || conflictServerUpdatedAt != null) {
      map['conflict_server_updated_at'] = Variable<DateTime>(
        conflictServerUpdatedAt,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalNotesCompanion toCompanion(bool nullToAbsent) {
    return LocalNotesCompanion(
      ownerUserId: Value(ownerUserId),
      id: Value(id),
      title: Value(title),
      content: Value(content),
      isPinned: Value(isPinned),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      conflictServerTitle: conflictServerTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerTitle),
      conflictServerContent: conflictServerContent == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerContent),
      conflictServerPinned: conflictServerPinned == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerPinned),
      conflictServerUpdatedAt: conflictServerUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerUpdatedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNote(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      conflictServerTitle: serializer.fromJson<String?>(
        json['conflictServerTitle'],
      ),
      conflictServerContent: serializer.fromJson<String?>(
        json['conflictServerContent'],
      ),
      conflictServerPinned: serializer.fromJson<bool?>(
        json['conflictServerPinned'],
      ),
      conflictServerUpdatedAt: serializer.fromJson<DateTime?>(
        json['conflictServerUpdatedAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'isPinned': serializer.toJson<bool>(isPinned),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'serverId': serializer.toJson<String?>(serverId),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'conflictServerTitle': serializer.toJson<String?>(conflictServerTitle),
      'conflictServerContent': serializer.toJson<String?>(
        conflictServerContent,
      ),
      'conflictServerPinned': serializer.toJson<bool?>(conflictServerPinned),
      'conflictServerUpdatedAt': serializer.toJson<DateTime?>(
        conflictServerUpdatedAt,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalNote copyWith({
    String? ownerUserId,
    String? id,
    String? title,
    String? content,
    bool? isPinned,
    String? syncStatus,
    bool? isDeleted,
    Value<String?> serverId = const Value.absent(),
    Value<int?> serverVersion = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<String?> conflictServerTitle = const Value.absent(),
    Value<String?> conflictServerContent = const Value.absent(),
    Value<bool?> conflictServerPinned = const Value.absent(),
    Value<DateTime?> conflictServerUpdatedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LocalNote(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    isPinned: isPinned ?? this.isPinned,
    syncStatus: syncStatus ?? this.syncStatus,
    isDeleted: isDeleted ?? this.isDeleted,
    serverId: serverId.present ? serverId.value : this.serverId,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    conflictServerTitle: conflictServerTitle.present
        ? conflictServerTitle.value
        : this.conflictServerTitle,
    conflictServerContent: conflictServerContent.present
        ? conflictServerContent.value
        : this.conflictServerContent,
    conflictServerPinned: conflictServerPinned.present
        ? conflictServerPinned.value
        : this.conflictServerPinned,
    conflictServerUpdatedAt: conflictServerUpdatedAt.present
        ? conflictServerUpdatedAt.value
        : this.conflictServerUpdatedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalNote copyWithCompanion(LocalNotesCompanion data) {
    return LocalNote(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      conflictServerTitle: data.conflictServerTitle.present
          ? data.conflictServerTitle.value
          : this.conflictServerTitle,
      conflictServerContent: data.conflictServerContent.present
          ? data.conflictServerContent.value
          : this.conflictServerContent,
      conflictServerPinned: data.conflictServerPinned.present
          ? data.conflictServerPinned.value
          : this.conflictServerPinned,
      conflictServerUpdatedAt: data.conflictServerUpdatedAt.present
          ? data.conflictServerUpdatedAt.value
          : this.conflictServerUpdatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNote(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isPinned: $isPinned, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverId: $serverId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('conflictServerTitle: $conflictServerTitle, ')
          ..write('conflictServerContent: $conflictServerContent, ')
          ..write('conflictServerPinned: $conflictServerPinned, ')
          ..write('conflictServerUpdatedAt: $conflictServerUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    id,
    title,
    content,
    isPinned,
    syncStatus,
    isDeleted,
    serverId,
    serverVersion,
    serverUpdatedAt,
    conflictServerTitle,
    conflictServerContent,
    conflictServerPinned,
    conflictServerUpdatedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNote &&
          other.ownerUserId == this.ownerUserId &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.isPinned == this.isPinned &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.serverId == this.serverId &&
          other.serverVersion == this.serverVersion &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.conflictServerTitle == this.conflictServerTitle &&
          other.conflictServerContent == this.conflictServerContent &&
          other.conflictServerPinned == this.conflictServerPinned &&
          other.conflictServerUpdatedAt == this.conflictServerUpdatedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalNotesCompanion extends UpdateCompanion<LocalNote> {
  final Value<String> ownerUserId;
  final Value<String> id;
  final Value<String> title;
  final Value<String> content;
  final Value<bool> isPinned;
  final Value<String> syncStatus;
  final Value<bool> isDeleted;
  final Value<String?> serverId;
  final Value<int?> serverVersion;
  final Value<DateTime?> serverUpdatedAt;
  final Value<String?> conflictServerTitle;
  final Value<String?> conflictServerContent;
  final Value<bool?> conflictServerPinned;
  final Value<DateTime?> conflictServerUpdatedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalNotesCompanion({
    this.ownerUserId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverId = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.conflictServerTitle = const Value.absent(),
    this.conflictServerContent = const Value.absent(),
    this.conflictServerPinned = const Value.absent(),
    this.conflictServerUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalNotesCompanion.insert({
    this.ownerUserId = const Value.absent(),
    required String id,
    required String title,
    required String content,
    this.isPinned = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.serverId = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.conflictServerTitle = const Value.absent(),
    this.conflictServerContent = const Value.absent(),
    this.conflictServerPinned = const Value.absent(),
    this.conflictServerUpdatedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       content = Value(content),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalNote> custom({
    Expression<String>? ownerUserId,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<bool>? isPinned,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<String>? serverId,
    Expression<int>? serverVersion,
    Expression<DateTime>? serverUpdatedAt,
    Expression<String>? conflictServerTitle,
    Expression<String>? conflictServerContent,
    Expression<bool>? conflictServerPinned,
    Expression<DateTime>? conflictServerUpdatedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (isPinned != null) 'is_pinned': isPinned,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (serverId != null) 'server_id': serverId,
      if (serverVersion != null) 'server_version': serverVersion,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (conflictServerTitle != null)
        'conflict_server_title': conflictServerTitle,
      if (conflictServerContent != null)
        'conflict_server_content': conflictServerContent,
      if (conflictServerPinned != null)
        'conflict_server_pinned': conflictServerPinned,
      if (conflictServerUpdatedAt != null)
        'conflict_server_updated_at': conflictServerUpdatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalNotesCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? id,
    Value<String>? title,
    Value<String>? content,
    Value<bool>? isPinned,
    Value<String>? syncStatus,
    Value<bool>? isDeleted,
    Value<String?>? serverId,
    Value<int?>? serverVersion,
    Value<DateTime?>? serverUpdatedAt,
    Value<String?>? conflictServerTitle,
    Value<String?>? conflictServerContent,
    Value<bool?>? conflictServerPinned,
    Value<DateTime?>? conflictServerUpdatedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalNotesCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      serverId: serverId ?? this.serverId,
      serverVersion: serverVersion ?? this.serverVersion,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      conflictServerTitle: conflictServerTitle ?? this.conflictServerTitle,
      conflictServerContent:
          conflictServerContent ?? this.conflictServerContent,
      conflictServerPinned: conflictServerPinned ?? this.conflictServerPinned,
      conflictServerUpdatedAt:
          conflictServerUpdatedAt ?? this.conflictServerUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (conflictServerTitle.present) {
      map['conflict_server_title'] = Variable<String>(
        conflictServerTitle.value,
      );
    }
    if (conflictServerContent.present) {
      map['conflict_server_content'] = Variable<String>(
        conflictServerContent.value,
      );
    }
    if (conflictServerPinned.present) {
      map['conflict_server_pinned'] = Variable<bool>(
        conflictServerPinned.value,
      );
    }
    if (conflictServerUpdatedAt.present) {
      map['conflict_server_updated_at'] = Variable<DateTime>(
        conflictServerUpdatedAt.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('LocalNotesCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isPinned: $isPinned, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('serverId: $serverId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('conflictServerTitle: $conflictServerTitle, ')
          ..write('conflictServerContent: $conflictServerContent, ')
          ..write('conflictServerPinned: $conflictServerPinned, ')
          ..write('conflictServerUpdatedAt: $conflictServerUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOperationsTable extends SyncOperations
    with TableInfo<$SyncOperationsTable, SyncOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationTypeMeta = const VerificationMeta(
    'operationType',
  );
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
    'operation_type',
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
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
    'next_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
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
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    ownerUserId,
    entityType,
    entityId,
    operationType,
    payloadJson,
    createdAt,
    lastAttemptAt,
    retryCount,
    nextRetryAt,
    lastErrorCode,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation_type')) {
      context.handle(
        _operationTypeMeta,
        operationType.isAcceptableOrUnknown(
          data['operation_type']!,
          _operationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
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
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  SyncOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOperation(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $SyncOperationsTable createAlias(String alias) {
    return $SyncOperationsTable(attachedDatabase, alias);
  }
}

class SyncOperation extends DataClass implements Insertable<SyncOperation> {
  final String operationId;
  final String ownerUserId;
  final String entityType;
  final String entityId;
  final String operationType;
  final String payloadJson;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastErrorCode;
  final String status;
  const SyncOperation({
    required this.operationId,
    required this.ownerUserId,
    required this.entityType,
    required this.entityId,
    required this.operationType,
    required this.payloadJson,
    required this.createdAt,
    this.lastAttemptAt,
    required this.retryCount,
    this.nextRetryAt,
    this.lastErrorCode,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation_type'] = Variable<String>(operationType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  SyncOperationsCompanion toCompanion(bool nullToAbsent) {
    return SyncOperationsCompanion(
      operationId: Value(operationId),
      ownerUserId: Value(ownerUserId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operationType: Value(operationType),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      status: Value(status),
    );
  }

  factory SyncOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOperation(
      operationId: serializer.fromJson<String>(json['operationId']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operationType: serializer.fromJson<String>(json['operationType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operationType': serializer.toJson<String>(operationType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'status': serializer.toJson<String>(status),
    };
  }

  SyncOperation copyWith({
    String? operationId,
    String? ownerUserId,
    String? entityType,
    String? entityId,
    String? operationType,
    String? payloadJson,
    DateTime? createdAt,
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    int? retryCount,
    Value<DateTime?> nextRetryAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    String? status,
  }) => SyncOperation(
    operationId: operationId ?? this.operationId,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operationType: operationType ?? this.operationType,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    status: status ?? this.status,
  );
  SyncOperation copyWithCompanion(SyncOperationsCompanion data) {
    return SyncOperation(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      nextRetryAt: data.nextRetryAt.present
          ? data.nextRetryAt.value
          : this.nextRetryAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperation(')
          ..write('operationId: $operationId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    operationId,
    ownerUserId,
    entityType,
    entityId,
    operationType,
    payloadJson,
    createdAt,
    lastAttemptAt,
    retryCount,
    nextRetryAt,
    lastErrorCode,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOperation &&
          other.operationId == this.operationId &&
          other.ownerUserId == this.ownerUserId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operationType == this.operationType &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.status == this.status);
}

class SyncOperationsCompanion extends UpdateCompanion<SyncOperation> {
  final Value<String> operationId;
  final Value<String> ownerUserId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operationType;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAt;
  final Value<String?> lastErrorCode;
  final Value<String> status;
  final Value<int> rowid;
  const SyncOperationsCompanion({
    this.operationId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operationType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOperationsCompanion.insert({
    required String operationId,
    required String ownerUserId,
    required String entityType,
    required String entityId,
    required String operationType,
    required String payloadJson,
    required DateTime createdAt,
    this.lastAttemptAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       ownerUserId = Value(ownerUserId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operationType = Value(operationType),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncOperation> custom({
    Expression<String>? operationId,
    Expression<String>? ownerUserId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operationType,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastErrorCode,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operationType != null) 'operation_type': operationType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOperationsCompanion copyWith({
    Value<String>? operationId,
    Value<String>? ownerUserId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operationType,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastAttemptAt,
    Value<int>? retryCount,
    Value<DateTime?>? nextRetryAt,
    Value<String?>? lastErrorCode,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return SyncOperationsCompanion(
      operationId: operationId ?? this.operationId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operationType: operationType ?? this.operationType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperationsCompanion(')
          ..write('operationId: $operationId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncCursorMeta = const VerificationMeta(
    'lastSyncCursor',
  );
  @override
  late final GeneratedColumn<String> lastSyncCursor = GeneratedColumn<String>(
    'last_sync_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    lastSyncedAt,
    lastSyncCursor,
    lastErrorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_cursor')) {
      context.handle(
        _lastSyncCursorMeta,
        lastSyncCursor.isAcceptableOrUnknown(
          data['last_sync_cursor']!,
          _lastSyncCursorMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      lastSyncCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_sync_cursor'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String ownerUserId;
  final DateTime? lastSyncedAt;
  final String? lastSyncCursor;
  final String? lastErrorCode;
  const SyncMetadataData({
    required this.ownerUserId,
    this.lastSyncedAt,
    this.lastSyncCursor,
    this.lastErrorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || lastSyncCursor != null) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      ownerUserId: Value(ownerUserId),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastSyncCursor: lastSyncCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncCursor),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
    );
  }

  factory SyncMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      lastSyncCursor: serializer.fromJson<String?>(json['lastSyncCursor']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'lastSyncCursor': serializer.toJson<String?>(lastSyncCursor),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
    };
  }

  SyncMetadataData copyWith({
    String? ownerUserId,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<String?> lastSyncCursor = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
  }) => SyncMetadataData(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    lastSyncCursor: lastSyncCursor.present
        ? lastSyncCursor.value
        : this.lastSyncCursor,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
  );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastSyncCursor: data.lastSyncCursor.present
          ? data.lastSyncCursor.value
          : this.lastSyncCursor,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('lastErrorCode: $lastErrorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(ownerUserId, lastSyncedAt, lastSyncCursor, lastErrorCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.ownerUserId == this.ownerUserId &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastSyncCursor == this.lastSyncCursor &&
          other.lastErrorCode == this.lastErrorCode);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> ownerUserId;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> lastSyncCursor;
  final Value<String?> lastErrorCode;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.ownerUserId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String ownerUserId,
    this.lastSyncedAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId);
  static Insertable<SyncMetadataData> custom({
    Expression<String>? ownerUserId,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? lastSyncCursor,
    Expression<String>? lastErrorCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastSyncCursor != null) 'last_sync_cursor': lastSyncCursor,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith({
    Value<String>? ownerUserId,
    Value<DateTime?>? lastSyncedAt,
    Value<String?>? lastSyncCursor,
    Value<String?>? lastErrorCode,
    Value<int>? rowid,
  }) {
    return SyncMetadataCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastSyncCursor: lastSyncCursor ?? this.lastSyncCursor,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (lastSyncCursor.present) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedGuidesTable extends CachedGuides
    with TableInfo<$CachedGuidesTable, CachedGuide> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedGuidesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorySlugMeta = const VerificationMeta(
    'categorySlug',
  );
  @override
  late final GeneratedColumn<String> categorySlug = GeneratedColumn<String>(
    'category_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('android-data-recovery'),
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Android Data Recovery'),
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
  static const VerificationMeta _disclaimerMeta = const VerificationMeta(
    'disclaimer',
  );
  @override
  late final GeneratedColumn<String> disclaimer = GeneratedColumn<String>(
    'disclaimer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('beginner'),
  );
  static const VerificationMeta _estimatedReadMinutesMeta =
      const VerificationMeta('estimatedReadMinutes');
  @override
  late final GeneratedColumn<int> estimatedReadMinutes = GeneratedColumn<int>(
    'estimated_read_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _isFeaturedMeta = const VerificationMeta(
    'isFeatured',
  );
  @override
  late final GeneratedColumn<bool> isFeatured = GeneratedColumn<bool>(
    'is_featured',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_featured" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _coverImageRefMeta = const VerificationMeta(
    'coverImageRef',
  );
  @override
  late final GeneratedColumn<String> coverImageRef = GeneratedColumn<String>(
    'cover_image_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsJsonMeta = const VerificationMeta(
    'stepsJson',
  );
  @override
  late final GeneratedColumn<String> stepsJson = GeneratedColumn<String>(
    'steps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warningsJsonMeta = const VerificationMeta(
    'warningsJson',
  );
  @override
  late final GeneratedColumn<String> warningsJson = GeneratedColumn<String>(
    'warnings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _prerequisitesJsonMeta = const VerificationMeta(
    'prerequisitesJson',
  );
  @override
  late final GeneratedColumn<String> prerequisitesJson =
      GeneratedColumn<String>(
        'prerequisites_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _relatedSlugsJsonMeta = const VerificationMeta(
    'relatedSlugsJson',
  );
  @override
  late final GeneratedColumn<String> relatedSlugsJson = GeneratedColumn<String>(
    'related_slugs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _androidMinSdkMeta = const VerificationMeta(
    'androidMinSdk',
  );
  @override
  late final GeneratedColumn<int> androidMinSdk = GeneratedColumn<int>(
    'android_min_sdk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(26),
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
  static const VerificationMeta _requestedLanguageMeta = const VerificationMeta(
    'requestedLanguage',
  );
  @override
  late final GeneratedColumn<String> requestedLanguage =
      GeneratedColumn<String>(
        'requested_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('en'),
      );
  static const VerificationMeta _actualLanguageMeta = const VerificationMeta(
    'actualLanguage',
  );
  @override
  late final GeneratedColumn<String> actualLanguage = GeneratedColumn<String>(
    'actual_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _isFallbackLanguageMeta =
      const VerificationMeta('isFallbackLanguage');
  @override
  late final GeneratedColumn<bool> isFallbackLanguage = GeneratedColumn<bool>(
    'is_fallback_language',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fallback_language" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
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
    slug,
    serverId,
    platform,
    categorySlug,
    categoryName,
    title,
    summary,
    disclaimer,
    difficulty,
    estimatedReadMinutes,
    isFeatured,
    coverImageRef,
    stepsJson,
    warningsJson,
    prerequisitesJson,
    relatedSlugsJson,
    androidMinSdk,
    sortOrder,
    requestedLanguage,
    actualLanguage,
    isFallbackLanguage,
    serverUpdatedAt,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_guides';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedGuide> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('category_slug')) {
      context.handle(
        _categorySlugMeta,
        categorySlug.isAcceptableOrUnknown(
          data['category_slug']!,
          _categorySlugMeta,
        ),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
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
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('disclaimer')) {
      context.handle(
        _disclaimerMeta,
        disclaimer.isAcceptableOrUnknown(data['disclaimer']!, _disclaimerMeta),
      );
    } else if (isInserting) {
      context.missing(_disclaimerMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('estimated_read_minutes')) {
      context.handle(
        _estimatedReadMinutesMeta,
        estimatedReadMinutes.isAcceptableOrUnknown(
          data['estimated_read_minutes']!,
          _estimatedReadMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_featured')) {
      context.handle(
        _isFeaturedMeta,
        isFeatured.isAcceptableOrUnknown(data['is_featured']!, _isFeaturedMeta),
      );
    }
    if (data.containsKey('cover_image_ref')) {
      context.handle(
        _coverImageRefMeta,
        coverImageRef.isAcceptableOrUnknown(
          data['cover_image_ref']!,
          _coverImageRefMeta,
        ),
      );
    }
    if (data.containsKey('steps_json')) {
      context.handle(
        _stepsJsonMeta,
        stepsJson.isAcceptableOrUnknown(data['steps_json']!, _stepsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsJsonMeta);
    }
    if (data.containsKey('warnings_json')) {
      context.handle(
        _warningsJsonMeta,
        warningsJson.isAcceptableOrUnknown(
          data['warnings_json']!,
          _warningsJsonMeta,
        ),
      );
    }
    if (data.containsKey('prerequisites_json')) {
      context.handle(
        _prerequisitesJsonMeta,
        prerequisitesJson.isAcceptableOrUnknown(
          data['prerequisites_json']!,
          _prerequisitesJsonMeta,
        ),
      );
    }
    if (data.containsKey('related_slugs_json')) {
      context.handle(
        _relatedSlugsJsonMeta,
        relatedSlugsJson.isAcceptableOrUnknown(
          data['related_slugs_json']!,
          _relatedSlugsJsonMeta,
        ),
      );
    }
    if (data.containsKey('android_min_sdk')) {
      context.handle(
        _androidMinSdkMeta,
        androidMinSdk.isAcceptableOrUnknown(
          data['android_min_sdk']!,
          _androidMinSdkMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('requested_language')) {
      context.handle(
        _requestedLanguageMeta,
        requestedLanguage.isAcceptableOrUnknown(
          data['requested_language']!,
          _requestedLanguageMeta,
        ),
      );
    }
    if (data.containsKey('actual_language')) {
      context.handle(
        _actualLanguageMeta,
        actualLanguage.isAcceptableOrUnknown(
          data['actual_language']!,
          _actualLanguageMeta,
        ),
      );
    }
    if (data.containsKey('is_fallback_language')) {
      context.handle(
        _isFallbackLanguageMeta,
        isFallbackLanguage.isAcceptableOrUnknown(
          data['is_fallback_language']!,
          _isFallbackLanguageMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serverUpdatedAtMeta);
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
  Set<GeneratedColumn> get $primaryKey => {slug, actualLanguage};
  @override
  CachedGuide map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedGuide(
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      categorySlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_slug'],
      )!,
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      disclaimer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disclaimer'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      estimatedReadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_read_minutes'],
      )!,
      isFeatured: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_featured'],
      )!,
      coverImageRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_ref'],
      ),
      stepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps_json'],
      )!,
      warningsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warnings_json'],
      )!,
      prerequisitesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prerequisites_json'],
      )!,
      relatedSlugsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_slugs_json'],
      )!,
      androidMinSdk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}android_min_sdk'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      requestedLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_language'],
      )!,
      actualLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actual_language'],
      )!,
      isFallbackLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fallback_language'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedGuidesTable createAlias(String alias) {
    return $CachedGuidesTable(attachedDatabase, alias);
  }
}

class CachedGuide extends DataClass implements Insertable<CachedGuide> {
  final String slug;
  final String serverId;
  final String platform;
  final String categorySlug;
  final String categoryName;
  final String title;
  final String summary;
  final String disclaimer;
  final String difficulty;
  final int estimatedReadMinutes;
  final bool isFeatured;
  final String? coverImageRef;
  final String stepsJson;
  final String warningsJson;
  final String prerequisitesJson;
  final String relatedSlugsJson;
  final int androidMinSdk;
  final int sortOrder;
  final String requestedLanguage;
  final String actualLanguage;
  final bool isFallbackLanguage;
  final DateTime serverUpdatedAt;
  final DateTime cachedAt;
  const CachedGuide({
    required this.slug,
    required this.serverId,
    required this.platform,
    required this.categorySlug,
    required this.categoryName,
    required this.title,
    required this.summary,
    required this.disclaimer,
    required this.difficulty,
    required this.estimatedReadMinutes,
    required this.isFeatured,
    this.coverImageRef,
    required this.stepsJson,
    required this.warningsJson,
    required this.prerequisitesJson,
    required this.relatedSlugsJson,
    required this.androidMinSdk,
    required this.sortOrder,
    required this.requestedLanguage,
    required this.actualLanguage,
    required this.isFallbackLanguage,
    required this.serverUpdatedAt,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slug'] = Variable<String>(slug);
    map['server_id'] = Variable<String>(serverId);
    map['platform'] = Variable<String>(platform);
    map['category_slug'] = Variable<String>(categorySlug);
    map['category_name'] = Variable<String>(categoryName);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['disclaimer'] = Variable<String>(disclaimer);
    map['difficulty'] = Variable<String>(difficulty);
    map['estimated_read_minutes'] = Variable<int>(estimatedReadMinutes);
    map['is_featured'] = Variable<bool>(isFeatured);
    if (!nullToAbsent || coverImageRef != null) {
      map['cover_image_ref'] = Variable<String>(coverImageRef);
    }
    map['steps_json'] = Variable<String>(stepsJson);
    map['warnings_json'] = Variable<String>(warningsJson);
    map['prerequisites_json'] = Variable<String>(prerequisitesJson);
    map['related_slugs_json'] = Variable<String>(relatedSlugsJson);
    map['android_min_sdk'] = Variable<int>(androidMinSdk);
    map['sort_order'] = Variable<int>(sortOrder);
    map['requested_language'] = Variable<String>(requestedLanguage);
    map['actual_language'] = Variable<String>(actualLanguage);
    map['is_fallback_language'] = Variable<bool>(isFallbackLanguage);
    map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedGuidesCompanion toCompanion(bool nullToAbsent) {
    return CachedGuidesCompanion(
      slug: Value(slug),
      serverId: Value(serverId),
      platform: Value(platform),
      categorySlug: Value(categorySlug),
      categoryName: Value(categoryName),
      title: Value(title),
      summary: Value(summary),
      disclaimer: Value(disclaimer),
      difficulty: Value(difficulty),
      estimatedReadMinutes: Value(estimatedReadMinutes),
      isFeatured: Value(isFeatured),
      coverImageRef: coverImageRef == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImageRef),
      stepsJson: Value(stepsJson),
      warningsJson: Value(warningsJson),
      prerequisitesJson: Value(prerequisitesJson),
      relatedSlugsJson: Value(relatedSlugsJson),
      androidMinSdk: Value(androidMinSdk),
      sortOrder: Value(sortOrder),
      requestedLanguage: Value(requestedLanguage),
      actualLanguage: Value(actualLanguage),
      isFallbackLanguage: Value(isFallbackLanguage),
      serverUpdatedAt: Value(serverUpdatedAt),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedGuide.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedGuide(
      slug: serializer.fromJson<String>(json['slug']),
      serverId: serializer.fromJson<String>(json['serverId']),
      platform: serializer.fromJson<String>(json['platform']),
      categorySlug: serializer.fromJson<String>(json['categorySlug']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      disclaimer: serializer.fromJson<String>(json['disclaimer']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      estimatedReadMinutes: serializer.fromJson<int>(
        json['estimatedReadMinutes'],
      ),
      isFeatured: serializer.fromJson<bool>(json['isFeatured']),
      coverImageRef: serializer.fromJson<String?>(json['coverImageRef']),
      stepsJson: serializer.fromJson<String>(json['stepsJson']),
      warningsJson: serializer.fromJson<String>(json['warningsJson']),
      prerequisitesJson: serializer.fromJson<String>(json['prerequisitesJson']),
      relatedSlugsJson: serializer.fromJson<String>(json['relatedSlugsJson']),
      androidMinSdk: serializer.fromJson<int>(json['androidMinSdk']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      requestedLanguage: serializer.fromJson<String>(json['requestedLanguage']),
      actualLanguage: serializer.fromJson<String>(json['actualLanguage']),
      isFallbackLanguage: serializer.fromJson<bool>(json['isFallbackLanguage']),
      serverUpdatedAt: serializer.fromJson<DateTime>(json['serverUpdatedAt']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slug': serializer.toJson<String>(slug),
      'serverId': serializer.toJson<String>(serverId),
      'platform': serializer.toJson<String>(platform),
      'categorySlug': serializer.toJson<String>(categorySlug),
      'categoryName': serializer.toJson<String>(categoryName),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'disclaimer': serializer.toJson<String>(disclaimer),
      'difficulty': serializer.toJson<String>(difficulty),
      'estimatedReadMinutes': serializer.toJson<int>(estimatedReadMinutes),
      'isFeatured': serializer.toJson<bool>(isFeatured),
      'coverImageRef': serializer.toJson<String?>(coverImageRef),
      'stepsJson': serializer.toJson<String>(stepsJson),
      'warningsJson': serializer.toJson<String>(warningsJson),
      'prerequisitesJson': serializer.toJson<String>(prerequisitesJson),
      'relatedSlugsJson': serializer.toJson<String>(relatedSlugsJson),
      'androidMinSdk': serializer.toJson<int>(androidMinSdk),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'requestedLanguage': serializer.toJson<String>(requestedLanguage),
      'actualLanguage': serializer.toJson<String>(actualLanguage),
      'isFallbackLanguage': serializer.toJson<bool>(isFallbackLanguage),
      'serverUpdatedAt': serializer.toJson<DateTime>(serverUpdatedAt),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedGuide copyWith({
    String? slug,
    String? serverId,
    String? platform,
    String? categorySlug,
    String? categoryName,
    String? title,
    String? summary,
    String? disclaimer,
    String? difficulty,
    int? estimatedReadMinutes,
    bool? isFeatured,
    Value<String?> coverImageRef = const Value.absent(),
    String? stepsJson,
    String? warningsJson,
    String? prerequisitesJson,
    String? relatedSlugsJson,
    int? androidMinSdk,
    int? sortOrder,
    String? requestedLanguage,
    String? actualLanguage,
    bool? isFallbackLanguage,
    DateTime? serverUpdatedAt,
    DateTime? cachedAt,
  }) => CachedGuide(
    slug: slug ?? this.slug,
    serverId: serverId ?? this.serverId,
    platform: platform ?? this.platform,
    categorySlug: categorySlug ?? this.categorySlug,
    categoryName: categoryName ?? this.categoryName,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    disclaimer: disclaimer ?? this.disclaimer,
    difficulty: difficulty ?? this.difficulty,
    estimatedReadMinutes: estimatedReadMinutes ?? this.estimatedReadMinutes,
    isFeatured: isFeatured ?? this.isFeatured,
    coverImageRef: coverImageRef.present
        ? coverImageRef.value
        : this.coverImageRef,
    stepsJson: stepsJson ?? this.stepsJson,
    warningsJson: warningsJson ?? this.warningsJson,
    prerequisitesJson: prerequisitesJson ?? this.prerequisitesJson,
    relatedSlugsJson: relatedSlugsJson ?? this.relatedSlugsJson,
    androidMinSdk: androidMinSdk ?? this.androidMinSdk,
    sortOrder: sortOrder ?? this.sortOrder,
    requestedLanguage: requestedLanguage ?? this.requestedLanguage,
    actualLanguage: actualLanguage ?? this.actualLanguage,
    isFallbackLanguage: isFallbackLanguage ?? this.isFallbackLanguage,
    serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedGuide copyWithCompanion(CachedGuidesCompanion data) {
    return CachedGuide(
      slug: data.slug.present ? data.slug.value : this.slug,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      platform: data.platform.present ? data.platform.value : this.platform,
      categorySlug: data.categorySlug.present
          ? data.categorySlug.value
          : this.categorySlug,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      disclaimer: data.disclaimer.present
          ? data.disclaimer.value
          : this.disclaimer,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      estimatedReadMinutes: data.estimatedReadMinutes.present
          ? data.estimatedReadMinutes.value
          : this.estimatedReadMinutes,
      isFeatured: data.isFeatured.present
          ? data.isFeatured.value
          : this.isFeatured,
      coverImageRef: data.coverImageRef.present
          ? data.coverImageRef.value
          : this.coverImageRef,
      stepsJson: data.stepsJson.present ? data.stepsJson.value : this.stepsJson,
      warningsJson: data.warningsJson.present
          ? data.warningsJson.value
          : this.warningsJson,
      prerequisitesJson: data.prerequisitesJson.present
          ? data.prerequisitesJson.value
          : this.prerequisitesJson,
      relatedSlugsJson: data.relatedSlugsJson.present
          ? data.relatedSlugsJson.value
          : this.relatedSlugsJson,
      androidMinSdk: data.androidMinSdk.present
          ? data.androidMinSdk.value
          : this.androidMinSdk,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      requestedLanguage: data.requestedLanguage.present
          ? data.requestedLanguage.value
          : this.requestedLanguage,
      actualLanguage: data.actualLanguage.present
          ? data.actualLanguage.value
          : this.actualLanguage,
      isFallbackLanguage: data.isFallbackLanguage.present
          ? data.isFallbackLanguage.value
          : this.isFallbackLanguage,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedGuide(')
          ..write('slug: $slug, ')
          ..write('serverId: $serverId, ')
          ..write('platform: $platform, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('disclaimer: $disclaimer, ')
          ..write('difficulty: $difficulty, ')
          ..write('estimatedReadMinutes: $estimatedReadMinutes, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('coverImageRef: $coverImageRef, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('warningsJson: $warningsJson, ')
          ..write('prerequisitesJson: $prerequisitesJson, ')
          ..write('relatedSlugsJson: $relatedSlugsJson, ')
          ..write('androidMinSdk: $androidMinSdk, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('actualLanguage: $actualLanguage, ')
          ..write('isFallbackLanguage: $isFallbackLanguage, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    slug,
    serverId,
    platform,
    categorySlug,
    categoryName,
    title,
    summary,
    disclaimer,
    difficulty,
    estimatedReadMinutes,
    isFeatured,
    coverImageRef,
    stepsJson,
    warningsJson,
    prerequisitesJson,
    relatedSlugsJson,
    androidMinSdk,
    sortOrder,
    requestedLanguage,
    actualLanguage,
    isFallbackLanguage,
    serverUpdatedAt,
    cachedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedGuide &&
          other.slug == this.slug &&
          other.serverId == this.serverId &&
          other.platform == this.platform &&
          other.categorySlug == this.categorySlug &&
          other.categoryName == this.categoryName &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.disclaimer == this.disclaimer &&
          other.difficulty == this.difficulty &&
          other.estimatedReadMinutes == this.estimatedReadMinutes &&
          other.isFeatured == this.isFeatured &&
          other.coverImageRef == this.coverImageRef &&
          other.stepsJson == this.stepsJson &&
          other.warningsJson == this.warningsJson &&
          other.prerequisitesJson == this.prerequisitesJson &&
          other.relatedSlugsJson == this.relatedSlugsJson &&
          other.androidMinSdk == this.androidMinSdk &&
          other.sortOrder == this.sortOrder &&
          other.requestedLanguage == this.requestedLanguage &&
          other.actualLanguage == this.actualLanguage &&
          other.isFallbackLanguage == this.isFallbackLanguage &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.cachedAt == this.cachedAt);
}

class CachedGuidesCompanion extends UpdateCompanion<CachedGuide> {
  final Value<String> slug;
  final Value<String> serverId;
  final Value<String> platform;
  final Value<String> categorySlug;
  final Value<String> categoryName;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> disclaimer;
  final Value<String> difficulty;
  final Value<int> estimatedReadMinutes;
  final Value<bool> isFeatured;
  final Value<String?> coverImageRef;
  final Value<String> stepsJson;
  final Value<String> warningsJson;
  final Value<String> prerequisitesJson;
  final Value<String> relatedSlugsJson;
  final Value<int> androidMinSdk;
  final Value<int> sortOrder;
  final Value<String> requestedLanguage;
  final Value<String> actualLanguage;
  final Value<bool> isFallbackLanguage;
  final Value<DateTime> serverUpdatedAt;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedGuidesCompanion({
    this.slug = const Value.absent(),
    this.serverId = const Value.absent(),
    this.platform = const Value.absent(),
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.disclaimer = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.estimatedReadMinutes = const Value.absent(),
    this.isFeatured = const Value.absent(),
    this.coverImageRef = const Value.absent(),
    this.stepsJson = const Value.absent(),
    this.warningsJson = const Value.absent(),
    this.prerequisitesJson = const Value.absent(),
    this.relatedSlugsJson = const Value.absent(),
    this.androidMinSdk = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.requestedLanguage = const Value.absent(),
    this.actualLanguage = const Value.absent(),
    this.isFallbackLanguage = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedGuidesCompanion.insert({
    required String slug,
    required String serverId,
    required String platform,
    this.categorySlug = const Value.absent(),
    this.categoryName = const Value.absent(),
    required String title,
    required String summary,
    required String disclaimer,
    this.difficulty = const Value.absent(),
    this.estimatedReadMinutes = const Value.absent(),
    this.isFeatured = const Value.absent(),
    this.coverImageRef = const Value.absent(),
    required String stepsJson,
    this.warningsJson = const Value.absent(),
    this.prerequisitesJson = const Value.absent(),
    this.relatedSlugsJson = const Value.absent(),
    this.androidMinSdk = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.requestedLanguage = const Value.absent(),
    this.actualLanguage = const Value.absent(),
    this.isFallbackLanguage = const Value.absent(),
    required DateTime serverUpdatedAt,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       serverId = Value(serverId),
       platform = Value(platform),
       title = Value(title),
       summary = Value(summary),
       disclaimer = Value(disclaimer),
       stepsJson = Value(stepsJson),
       serverUpdatedAt = Value(serverUpdatedAt),
       cachedAt = Value(cachedAt);
  static Insertable<CachedGuide> custom({
    Expression<String>? slug,
    Expression<String>? serverId,
    Expression<String>? platform,
    Expression<String>? categorySlug,
    Expression<String>? categoryName,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? disclaimer,
    Expression<String>? difficulty,
    Expression<int>? estimatedReadMinutes,
    Expression<bool>? isFeatured,
    Expression<String>? coverImageRef,
    Expression<String>? stepsJson,
    Expression<String>? warningsJson,
    Expression<String>? prerequisitesJson,
    Expression<String>? relatedSlugsJson,
    Expression<int>? androidMinSdk,
    Expression<int>? sortOrder,
    Expression<String>? requestedLanguage,
    Expression<String>? actualLanguage,
    Expression<bool>? isFallbackLanguage,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slug != null) 'slug': slug,
      if (serverId != null) 'server_id': serverId,
      if (platform != null) 'platform': platform,
      if (categorySlug != null) 'category_slug': categorySlug,
      if (categoryName != null) 'category_name': categoryName,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (disclaimer != null) 'disclaimer': disclaimer,
      if (difficulty != null) 'difficulty': difficulty,
      if (estimatedReadMinutes != null)
        'estimated_read_minutes': estimatedReadMinutes,
      if (isFeatured != null) 'is_featured': isFeatured,
      if (coverImageRef != null) 'cover_image_ref': coverImageRef,
      if (stepsJson != null) 'steps_json': stepsJson,
      if (warningsJson != null) 'warnings_json': warningsJson,
      if (prerequisitesJson != null) 'prerequisites_json': prerequisitesJson,
      if (relatedSlugsJson != null) 'related_slugs_json': relatedSlugsJson,
      if (androidMinSdk != null) 'android_min_sdk': androidMinSdk,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (requestedLanguage != null) 'requested_language': requestedLanguage,
      if (actualLanguage != null) 'actual_language': actualLanguage,
      if (isFallbackLanguage != null)
        'is_fallback_language': isFallbackLanguage,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedGuidesCompanion copyWith({
    Value<String>? slug,
    Value<String>? serverId,
    Value<String>? platform,
    Value<String>? categorySlug,
    Value<String>? categoryName,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? disclaimer,
    Value<String>? difficulty,
    Value<int>? estimatedReadMinutes,
    Value<bool>? isFeatured,
    Value<String?>? coverImageRef,
    Value<String>? stepsJson,
    Value<String>? warningsJson,
    Value<String>? prerequisitesJson,
    Value<String>? relatedSlugsJson,
    Value<int>? androidMinSdk,
    Value<int>? sortOrder,
    Value<String>? requestedLanguage,
    Value<String>? actualLanguage,
    Value<bool>? isFallbackLanguage,
    Value<DateTime>? serverUpdatedAt,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedGuidesCompanion(
      slug: slug ?? this.slug,
      serverId: serverId ?? this.serverId,
      platform: platform ?? this.platform,
      categorySlug: categorySlug ?? this.categorySlug,
      categoryName: categoryName ?? this.categoryName,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      disclaimer: disclaimer ?? this.disclaimer,
      difficulty: difficulty ?? this.difficulty,
      estimatedReadMinutes: estimatedReadMinutes ?? this.estimatedReadMinutes,
      isFeatured: isFeatured ?? this.isFeatured,
      coverImageRef: coverImageRef ?? this.coverImageRef,
      stepsJson: stepsJson ?? this.stepsJson,
      warningsJson: warningsJson ?? this.warningsJson,
      prerequisitesJson: prerequisitesJson ?? this.prerequisitesJson,
      relatedSlugsJson: relatedSlugsJson ?? this.relatedSlugsJson,
      androidMinSdk: androidMinSdk ?? this.androidMinSdk,
      sortOrder: sortOrder ?? this.sortOrder,
      requestedLanguage: requestedLanguage ?? this.requestedLanguage,
      actualLanguage: actualLanguage ?? this.actualLanguage,
      isFallbackLanguage: isFallbackLanguage ?? this.isFallbackLanguage,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (categorySlug.present) {
      map['category_slug'] = Variable<String>(categorySlug.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (disclaimer.present) {
      map['disclaimer'] = Variable<String>(disclaimer.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (estimatedReadMinutes.present) {
      map['estimated_read_minutes'] = Variable<int>(estimatedReadMinutes.value);
    }
    if (isFeatured.present) {
      map['is_featured'] = Variable<bool>(isFeatured.value);
    }
    if (coverImageRef.present) {
      map['cover_image_ref'] = Variable<String>(coverImageRef.value);
    }
    if (stepsJson.present) {
      map['steps_json'] = Variable<String>(stepsJson.value);
    }
    if (warningsJson.present) {
      map['warnings_json'] = Variable<String>(warningsJson.value);
    }
    if (prerequisitesJson.present) {
      map['prerequisites_json'] = Variable<String>(prerequisitesJson.value);
    }
    if (relatedSlugsJson.present) {
      map['related_slugs_json'] = Variable<String>(relatedSlugsJson.value);
    }
    if (androidMinSdk.present) {
      map['android_min_sdk'] = Variable<int>(androidMinSdk.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (requestedLanguage.present) {
      map['requested_language'] = Variable<String>(requestedLanguage.value);
    }
    if (actualLanguage.present) {
      map['actual_language'] = Variable<String>(actualLanguage.value);
    }
    if (isFallbackLanguage.present) {
      map['is_fallback_language'] = Variable<bool>(isFallbackLanguage.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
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
    return (StringBuffer('CachedGuidesCompanion(')
          ..write('slug: $slug, ')
          ..write('serverId: $serverId, ')
          ..write('platform: $platform, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('categoryName: $categoryName, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('disclaimer: $disclaimer, ')
          ..write('difficulty: $difficulty, ')
          ..write('estimatedReadMinutes: $estimatedReadMinutes, ')
          ..write('isFeatured: $isFeatured, ')
          ..write('coverImageRef: $coverImageRef, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('warningsJson: $warningsJson, ')
          ..write('prerequisitesJson: $prerequisitesJson, ')
          ..write('relatedSlugsJson: $relatedSlugsJson, ')
          ..write('androidMinSdk: $androidMinSdk, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('requestedLanguage: $requestedLanguage, ')
          ..write('actualLanguage: $actualLanguage, ')
          ..write('isFallbackLanguage: $isFallbackLanguage, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideBookmarksTable extends GuideBookmarks
    with TableInfo<$GuideBookmarksTable, GuideBookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideBookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _titleSnapshotMeta = const VerificationMeta(
    'titleSnapshot',
  );
  @override
  late final GeneratedColumn<String> titleSnapshot = GeneratedColumn<String>(
    'title_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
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
    ownerUserId,
    slug,
    titleSnapshot,
    platform,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideBookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title_snapshot')) {
      context.handle(
        _titleSnapshotMeta,
        titleSnapshot.isAcceptableOrUnknown(
          data['title_snapshot']!,
          _titleSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleSnapshotMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, slug};
  @override
  GuideBookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideBookmark(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      titleSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_snapshot'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GuideBookmarksTable createAlias(String alias) {
    return $GuideBookmarksTable(attachedDatabase, alias);
  }
}

class GuideBookmark extends DataClass implements Insertable<GuideBookmark> {
  final String ownerUserId;
  final String slug;
  final String titleSnapshot;
  final String platform;
  final DateTime createdAt;
  const GuideBookmark({
    required this.ownerUserId,
    required this.slug,
    required this.titleSnapshot,
    required this.platform,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['slug'] = Variable<String>(slug);
    map['title_snapshot'] = Variable<String>(titleSnapshot);
    map['platform'] = Variable<String>(platform);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GuideBookmarksCompanion toCompanion(bool nullToAbsent) {
    return GuideBookmarksCompanion(
      ownerUserId: Value(ownerUserId),
      slug: Value(slug),
      titleSnapshot: Value(titleSnapshot),
      platform: Value(platform),
      createdAt: Value(createdAt),
    );
  }

  factory GuideBookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideBookmark(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      slug: serializer.fromJson<String>(json['slug']),
      titleSnapshot: serializer.fromJson<String>(json['titleSnapshot']),
      platform: serializer.fromJson<String>(json['platform']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'slug': serializer.toJson<String>(slug),
      'titleSnapshot': serializer.toJson<String>(titleSnapshot),
      'platform': serializer.toJson<String>(platform),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GuideBookmark copyWith({
    String? ownerUserId,
    String? slug,
    String? titleSnapshot,
    String? platform,
    DateTime? createdAt,
  }) => GuideBookmark(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    slug: slug ?? this.slug,
    titleSnapshot: titleSnapshot ?? this.titleSnapshot,
    platform: platform ?? this.platform,
    createdAt: createdAt ?? this.createdAt,
  );
  GuideBookmark copyWithCompanion(GuideBookmarksCompanion data) {
    return GuideBookmark(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      slug: data.slug.present ? data.slug.value : this.slug,
      titleSnapshot: data.titleSnapshot.present
          ? data.titleSnapshot.value
          : this.titleSnapshot,
      platform: data.platform.present ? data.platform.value : this.platform,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideBookmark(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('platform: $platform, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(ownerUserId, slug, titleSnapshot, platform, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideBookmark &&
          other.ownerUserId == this.ownerUserId &&
          other.slug == this.slug &&
          other.titleSnapshot == this.titleSnapshot &&
          other.platform == this.platform &&
          other.createdAt == this.createdAt);
}

class GuideBookmarksCompanion extends UpdateCompanion<GuideBookmark> {
  final Value<String> ownerUserId;
  final Value<String> slug;
  final Value<String> titleSnapshot;
  final Value<String> platform;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const GuideBookmarksCompanion({
    this.ownerUserId = const Value.absent(),
    this.slug = const Value.absent(),
    this.titleSnapshot = const Value.absent(),
    this.platform = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideBookmarksCompanion.insert({
    this.ownerUserId = const Value.absent(),
    required String slug,
    required String titleSnapshot,
    required String platform,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       titleSnapshot = Value(titleSnapshot),
       platform = Value(platform),
       createdAt = Value(createdAt);
  static Insertable<GuideBookmark> custom({
    Expression<String>? ownerUserId,
    Expression<String>? slug,
    Expression<String>? titleSnapshot,
    Expression<String>? platform,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (slug != null) 'slug': slug,
      if (titleSnapshot != null) 'title_snapshot': titleSnapshot,
      if (platform != null) 'platform': platform,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideBookmarksCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? slug,
    Value<String>? titleSnapshot,
    Value<String>? platform,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return GuideBookmarksCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      slug: slug ?? this.slug,
      titleSnapshot: titleSnapshot ?? this.titleSnapshot,
      platform: platform ?? this.platform,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (titleSnapshot.present) {
      map['title_snapshot'] = Variable<String>(titleSnapshot.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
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
    return (StringBuffer('GuideBookmarksCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('platform: $platform, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideReadingStatesTable extends GuideReadingStates
    with TableInfo<$GuideReadingStatesTable, GuideReadingState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideReadingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(guestOwnerUserId),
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
  static const VerificationMeta _completedStepsJsonMeta =
      const VerificationMeta('completedStepsJson');
  @override
  late final GeneratedColumn<String> completedStepsJson =
      GeneratedColumn<String>(
        'completed_steps_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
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
    ownerUserId,
    slug,
    completedStepsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_reading_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideReadingState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('completed_steps_json')) {
      context.handle(
        _completedStepsJsonMeta,
        completedStepsJson.isAcceptableOrUnknown(
          data['completed_steps_json']!,
          _completedStepsJsonMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, slug};
  @override
  GuideReadingState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideReadingState(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      completedStepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_steps_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GuideReadingStatesTable createAlias(String alias) {
    return $GuideReadingStatesTable(attachedDatabase, alias);
  }
}

class GuideReadingState extends DataClass
    implements Insertable<GuideReadingState> {
  final String ownerUserId;
  final String slug;
  final String completedStepsJson;
  final DateTime updatedAt;
  const GuideReadingState({
    required this.ownerUserId,
    required this.slug,
    required this.completedStepsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['slug'] = Variable<String>(slug);
    map['completed_steps_json'] = Variable<String>(completedStepsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GuideReadingStatesCompanion toCompanion(bool nullToAbsent) {
    return GuideReadingStatesCompanion(
      ownerUserId: Value(ownerUserId),
      slug: Value(slug),
      completedStepsJson: Value(completedStepsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory GuideReadingState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideReadingState(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      slug: serializer.fromJson<String>(json['slug']),
      completedStepsJson: serializer.fromJson<String>(
        json['completedStepsJson'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'slug': serializer.toJson<String>(slug),
      'completedStepsJson': serializer.toJson<String>(completedStepsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GuideReadingState copyWith({
    String? ownerUserId,
    String? slug,
    String? completedStepsJson,
    DateTime? updatedAt,
  }) => GuideReadingState(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    slug: slug ?? this.slug,
    completedStepsJson: completedStepsJson ?? this.completedStepsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GuideReadingState copyWithCompanion(GuideReadingStatesCompanion data) {
    return GuideReadingState(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      slug: data.slug.present ? data.slug.value : this.slug,
      completedStepsJson: data.completedStepsJson.present
          ? data.completedStepsJson.value
          : this.completedStepsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideReadingState(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('completedStepsJson: $completedStepsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(ownerUserId, slug, completedStepsJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideReadingState &&
          other.ownerUserId == this.ownerUserId &&
          other.slug == this.slug &&
          other.completedStepsJson == this.completedStepsJson &&
          other.updatedAt == this.updatedAt);
}

class GuideReadingStatesCompanion extends UpdateCompanion<GuideReadingState> {
  final Value<String> ownerUserId;
  final Value<String> slug;
  final Value<String> completedStepsJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const GuideReadingStatesCompanion({
    this.ownerUserId = const Value.absent(),
    this.slug = const Value.absent(),
    this.completedStepsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideReadingStatesCompanion.insert({
    this.ownerUserId = const Value.absent(),
    required String slug,
    this.completedStepsJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       updatedAt = Value(updatedAt);
  static Insertable<GuideReadingState> custom({
    Expression<String>? ownerUserId,
    Expression<String>? slug,
    Expression<String>? completedStepsJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (slug != null) 'slug': slug,
      if (completedStepsJson != null)
        'completed_steps_json': completedStepsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideReadingStatesCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? slug,
    Value<String>? completedStepsJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return GuideReadingStatesCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      slug: slug ?? this.slug,
      completedStepsJson: completedStepsJson ?? this.completedStepsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (completedStepsJson.present) {
      map['completed_steps_json'] = Variable<String>(completedStepsJson.value);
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
    return (StringBuffer('GuideReadingStatesCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('slug: $slug, ')
          ..write('completedStepsJson: $completedStepsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WritingRecordsTable writingRecords = $WritingRecordsTable(this);
  late final $FavoriteToolsTable favoriteTools = $FavoriteToolsTable(this);
  late final $RecentToolsTable recentTools = $RecentToolsTable(this);
  late final $ToolExecutionLogsTable toolExecutionLogs =
      $ToolExecutionLogsTable(this);
  late final $LocalNotesTable localNotes = $LocalNotesTable(this);
  late final $SyncOperationsTable syncOperations = $SyncOperationsTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  late final $CachedGuidesTable cachedGuides = $CachedGuidesTable(this);
  late final $GuideBookmarksTable guideBookmarks = $GuideBookmarksTable(this);
  late final $GuideReadingStatesTable guideReadingStates =
      $GuideReadingStatesTable(this);
  late final Index idxWritingOwnerUpdated = Index(
    'idx_writing_owner_updated',
    'CREATE INDEX idx_writing_owner_updated ON writing_records (owner_user_id, updated_at)',
  );
  late final Index idxFavoritesOwnerCreated = Index(
    'idx_favorites_owner_created',
    'CREATE INDEX idx_favorites_owner_created ON favorite_tools (owner_user_id, created_at)',
  );
  late final Index idxRecentToolsOwnerLastUsed = Index(
    'idx_recent_tools_owner_last_used',
    'CREATE INDEX idx_recent_tools_owner_last_used ON recent_tools (owner_user_id, last_used_at)',
  );
  late final Index idxExecLogsOwnerExecuted = Index(
    'idx_exec_logs_owner_executed',
    'CREATE INDEX idx_exec_logs_owner_executed ON tool_execution_logs (owner_user_id, executed_at)',
  );
  late final Index idxExecLogsSlug = Index(
    'idx_exec_logs_slug',
    'CREATE INDEX idx_exec_logs_slug ON tool_execution_logs (slug)',
  );
  late final Index idxLocalNotesOwnerPinUpdated = Index(
    'idx_local_notes_owner_pin_updated',
    'CREATE INDEX idx_local_notes_owner_pin_updated ON local_notes (owner_user_id, is_pinned, updated_at)',
  );
  late final Index idxSyncOpsOwnerStatusNext = Index(
    'idx_sync_ops_owner_status_next',
    'CREATE INDEX idx_sync_ops_owner_status_next ON sync_operations (owner_user_id, status, next_retry_at)',
  );
  late final Index idxSyncOpsEntity = Index(
    'idx_sync_ops_entity',
    'CREATE INDEX idx_sync_ops_entity ON sync_operations (owner_user_id, entity_type, entity_id)',
  );
  late final Index idxCachedGuidesPlatformSort = Index(
    'idx_cached_guides_platform_sort',
    'CREATE INDEX idx_cached_guides_platform_sort ON cached_guides (platform, sort_order, title)',
  );
  late final Index idxCachedGuidesLangCatSort = Index(
    'idx_cached_guides_lang_cat_sort',
    'CREATE INDEX idx_cached_guides_lang_cat_sort ON cached_guides (actual_language, category_slug, sort_order, title)',
  );
  late final Index idxGuideBookmarksOwnerCreated = Index(
    'idx_guide_bookmarks_owner_created',
    'CREATE INDEX idx_guide_bookmarks_owner_created ON guide_bookmarks (owner_user_id, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    writingRecords,
    favoriteTools,
    recentTools,
    toolExecutionLogs,
    localNotes,
    syncOperations,
    syncMetadata,
    cachedGuides,
    guideBookmarks,
    guideReadingStates,
    idxWritingOwnerUpdated,
    idxFavoritesOwnerCreated,
    idxRecentToolsOwnerLastUsed,
    idxExecLogsOwnerExecuted,
    idxExecLogsSlug,
    idxLocalNotesOwnerPinUpdated,
    idxSyncOpsOwnerStatusNext,
    idxSyncOpsEntity,
    idxCachedGuidesPlatformSort,
    idxCachedGuidesLangCatSort,
    idxGuideBookmarksOwnerCreated,
  ];
}

typedef $$WritingRecordsTableCreateCompanionBuilder =
    WritingRecordsCompanion Function({
      required String ownerUserId,
      required String id,
      required String toolId,
      required String title,
      required String inputText,
      Value<String?> outputText,
      required String language,
      required String tone,
      required String lengthSetting,
      required String optionsJson,
      Value<bool> favorite,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WritingRecordsTableUpdateCompanionBuilder =
    WritingRecordsCompanion Function({
      Value<String> ownerUserId,
      Value<String> id,
      Value<String> toolId,
      Value<String> title,
      Value<String> inputText,
      Value<String?> outputText,
      Value<String> language,
      Value<String> tone,
      Value<String> lengthSetting,
      Value<String> optionsJson,
      Value<bool> favorite,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WritingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WritingRecordsTable> {
  $$WritingRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputText => $composableBuilder(
    column: $table.inputText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputText => $composableBuilder(
    column: $table.outputText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lengthSetting => $composableBuilder(
    column: $table.lengthSetting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WritingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WritingRecordsTable> {
  $$WritingRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputText => $composableBuilder(
    column: $table.inputText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputText => $composableBuilder(
    column: $table.outputText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lengthSetting => $composableBuilder(
    column: $table.lengthSetting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WritingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WritingRecordsTable> {
  $$WritingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get toolId =>
      $composableBuilder(column: $table.toolId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get inputText =>
      $composableBuilder(column: $table.inputText, builder: (column) => column);

  GeneratedColumn<String> get outputText => $composableBuilder(
    column: $table.outputText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get tone =>
      $composableBuilder(column: $table.tone, builder: (column) => column);

  GeneratedColumn<String> get lengthSetting => $composableBuilder(
    column: $table.lengthSetting,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WritingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WritingRecordsTable,
          WritingRecord,
          $$WritingRecordsTableFilterComposer,
          $$WritingRecordsTableOrderingComposer,
          $$WritingRecordsTableAnnotationComposer,
          $$WritingRecordsTableCreateCompanionBuilder,
          $$WritingRecordsTableUpdateCompanionBuilder,
          (
            WritingRecord,
            BaseReferences<_$AppDatabase, $WritingRecordsTable, WritingRecord>,
          ),
          WritingRecord,
          PrefetchHooks Function()
        > {
  $$WritingRecordsTableTableManager(
    _$AppDatabase db,
    $WritingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WritingRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WritingRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WritingRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> toolId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> inputText = const Value.absent(),
                Value<String?> outputText = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> tone = const Value.absent(),
                Value<String> lengthSetting = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WritingRecordsCompanion(
                ownerUserId: ownerUserId,
                id: id,
                toolId: toolId,
                title: title,
                inputText: inputText,
                outputText: outputText,
                language: language,
                tone: tone,
                lengthSetting: lengthSetting,
                optionsJson: optionsJson,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String id,
                required String toolId,
                required String title,
                required String inputText,
                Value<String?> outputText = const Value.absent(),
                required String language,
                required String tone,
                required String lengthSetting,
                required String optionsJson,
                Value<bool> favorite = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WritingRecordsCompanion.insert(
                ownerUserId: ownerUserId,
                id: id,
                toolId: toolId,
                title: title,
                inputText: inputText,
                outputText: outputText,
                language: language,
                tone: tone,
                lengthSetting: lengthSetting,
                optionsJson: optionsJson,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WritingRecordsTable, WritingRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WritingRecordsTable,
                    WritingRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WritingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WritingRecordsTable,
      WritingRecord,
      $$WritingRecordsTableFilterComposer,
      $$WritingRecordsTableOrderingComposer,
      $$WritingRecordsTableAnnotationComposer,
      $$WritingRecordsTableCreateCompanionBuilder,
      $$WritingRecordsTableUpdateCompanionBuilder,
      (
        WritingRecord,
        BaseReferences<_$AppDatabase, $WritingRecordsTable, WritingRecord>,
      ),
      WritingRecord,
      PrefetchHooks Function()
    >;
typedef $$FavoriteToolsTableCreateCompanionBuilder =
    FavoriteToolsCompanion Function({
      Value<String> ownerUserId,
      required String slug,
      required String toolName,
      Value<String?> categorySlug,
      Value<String?> categoryName,
      Value<String> shortDescription,
      Value<String> iconName,
      Value<String> executionMode,
      Value<bool> isPremium,
      Value<String> syncStatus,
      Value<String?> serverId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$FavoriteToolsTableUpdateCompanionBuilder =
    FavoriteToolsCompanion Function({
      Value<String> ownerUserId,
      Value<String> slug,
      Value<String> toolName,
      Value<String?> categorySlug,
      Value<String?> categoryName,
      Value<String> shortDescription,
      Value<String> iconName,
      Value<String> executionMode,
      Value<bool> isPremium,
      Value<String> syncStatus,
      Value<String?> serverId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$FavoriteToolsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteToolsTable> {
  $$FavoriteToolsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executionMode => $composableBuilder(
    column: $table.executionMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPremium => $composableBuilder(
    column: $table.isPremium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteToolsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteToolsTable> {
  $$FavoriteToolsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executionMode => $composableBuilder(
    column: $table.executionMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPremium => $composableBuilder(
    column: $table.isPremium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteToolsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteToolsTable> {
  $$FavoriteToolsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get toolName =>
      $composableBuilder(column: $table.toolName, builder: (column) => column);

  GeneratedColumn<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<String> get executionMode => $composableBuilder(
    column: $table.executionMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPremium =>
      $composableBuilder(column: $table.isPremium, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoriteToolsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteToolsTable,
          FavoriteTool,
          $$FavoriteToolsTableFilterComposer,
          $$FavoriteToolsTableOrderingComposer,
          $$FavoriteToolsTableAnnotationComposer,
          $$FavoriteToolsTableCreateCompanionBuilder,
          $$FavoriteToolsTableUpdateCompanionBuilder,
          (
            FavoriteTool,
            BaseReferences<_$AppDatabase, $FavoriteToolsTable, FavoriteTool>,
          ),
          FavoriteTool,
          PrefetchHooks Function()
        > {
  $$FavoriteToolsTableTableManager(_$AppDatabase db, $FavoriteToolsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteToolsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteToolsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteToolsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> toolName = const Value.absent(),
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<String> shortDescription = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<String> executionMode = const Value.absent(),
                Value<bool> isPremium = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteToolsCompanion(
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                categorySlug: categorySlug,
                categoryName: categoryName,
                shortDescription: shortDescription,
                iconName: iconName,
                executionMode: executionMode,
                isPremium: isPremium,
                syncStatus: syncStatus,
                serverId: serverId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                required String slug,
                required String toolName,
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<String> shortDescription = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<String> executionMode = const Value.absent(),
                Value<bool> isPremium = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FavoriteToolsCompanion.insert(
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                categorySlug: categorySlug,
                categoryName: categoryName,
                shortDescription: shortDescription,
                iconName: iconName,
                executionMode: executionMode,
                isPremium: isPremium,
                syncStatus: syncStatus,
                serverId: serverId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteToolsTable, FavoriteTool>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteToolsTable,
                    FavoriteTool
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteToolsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteToolsTable,
      FavoriteTool,
      $$FavoriteToolsTableFilterComposer,
      $$FavoriteToolsTableOrderingComposer,
      $$FavoriteToolsTableAnnotationComposer,
      $$FavoriteToolsTableCreateCompanionBuilder,
      $$FavoriteToolsTableUpdateCompanionBuilder,
      (
        FavoriteTool,
        BaseReferences<_$AppDatabase, $FavoriteToolsTable, FavoriteTool>,
      ),
      FavoriteTool,
      PrefetchHooks Function()
    >;
typedef $$RecentToolsTableCreateCompanionBuilder =
    RecentToolsCompanion Function({
      Value<String> ownerUserId,
      required String slug,
      required String toolName,
      Value<String?> categorySlug,
      Value<String?> categoryName,
      Value<String> lastSummary,
      required DateTime lastUsedAt,
      Value<int> executionCount,
      Value<int> rowid,
    });
typedef $$RecentToolsTableUpdateCompanionBuilder =
    RecentToolsCompanion Function({
      Value<String> ownerUserId,
      Value<String> slug,
      Value<String> toolName,
      Value<String?> categorySlug,
      Value<String?> categoryName,
      Value<String> lastSummary,
      Value<DateTime> lastUsedAt,
      Value<int> executionCount,
      Value<int> rowid,
    });

class $$RecentToolsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentToolsTable> {
  $$RecentToolsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSummary => $composableBuilder(
    column: $table.lastSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentToolsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentToolsTable> {
  $$RecentToolsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSummary => $composableBuilder(
    column: $table.lastSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentToolsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentToolsTable> {
  $$RecentToolsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get toolName =>
      $composableBuilder(column: $table.toolName, builder: (column) => column);

  GeneratedColumn<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSummary => $composableBuilder(
    column: $table.lastSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => column,
  );
}

class $$RecentToolsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentToolsTable,
          RecentTool,
          $$RecentToolsTableFilterComposer,
          $$RecentToolsTableOrderingComposer,
          $$RecentToolsTableAnnotationComposer,
          $$RecentToolsTableCreateCompanionBuilder,
          $$RecentToolsTableUpdateCompanionBuilder,
          (
            RecentTool,
            BaseReferences<_$AppDatabase, $RecentToolsTable, RecentTool>,
          ),
          RecentTool,
          PrefetchHooks Function()
        > {
  $$RecentToolsTableTableManager(_$AppDatabase db, $RecentToolsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentToolsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentToolsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentToolsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> toolName = const Value.absent(),
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<String> lastSummary = const Value.absent(),
                Value<DateTime> lastUsedAt = const Value.absent(),
                Value<int> executionCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentToolsCompanion(
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                categorySlug: categorySlug,
                categoryName: categoryName,
                lastSummary: lastSummary,
                lastUsedAt: lastUsedAt,
                executionCount: executionCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                required String slug,
                required String toolName,
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<String> lastSummary = const Value.absent(),
                required DateTime lastUsedAt,
                Value<int> executionCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentToolsCompanion.insert(
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                categorySlug: categorySlug,
                categoryName: categoryName,
                lastSummary: lastSummary,
                lastUsedAt: lastUsedAt,
                executionCount: executionCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentToolsTable, RecentTool>(table),
                  BaseReferences<_$AppDatabase, $RecentToolsTable, RecentTool>(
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

typedef $$RecentToolsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentToolsTable,
      RecentTool,
      $$RecentToolsTableFilterComposer,
      $$RecentToolsTableOrderingComposer,
      $$RecentToolsTableAnnotationComposer,
      $$RecentToolsTableCreateCompanionBuilder,
      $$RecentToolsTableUpdateCompanionBuilder,
      (
        RecentTool,
        BaseReferences<_$AppDatabase, $RecentToolsTable, RecentTool>,
      ),
      RecentTool,
      PrefetchHooks Function()
    >;
typedef $$ToolExecutionLogsTableCreateCompanionBuilder =
    ToolExecutionLogsCompanion Function({
      Value<int> id,
      Value<String> ownerUserId,
      required String slug,
      required String toolName,
      required String status,
      required String safeSummary,
      Value<int?> durationMs,
      Value<String> syncStatus,
      required DateTime executedAt,
    });
typedef $$ToolExecutionLogsTableUpdateCompanionBuilder =
    ToolExecutionLogsCompanion Function({
      Value<int> id,
      Value<String> ownerUserId,
      Value<String> slug,
      Value<String> toolName,
      Value<String> status,
      Value<String> safeSummary,
      Value<int?> durationMs,
      Value<String> syncStatus,
      Value<DateTime> executedAt,
    });

class $$ToolExecutionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ToolExecutionLogsTable> {
  $$ToolExecutionLogsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get safeSummary => $composableBuilder(
    column: $table.safeSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ToolExecutionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ToolExecutionLogsTable> {
  $$ToolExecutionLogsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get safeSummary => $composableBuilder(
    column: $table.safeSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ToolExecutionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ToolExecutionLogsTable> {
  $$ToolExecutionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get toolName =>
      $composableBuilder(column: $table.toolName, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get safeSummary => $composableBuilder(
    column: $table.safeSummary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => column,
  );
}

class $$ToolExecutionLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ToolExecutionLogsTable,
          ToolExecutionLog,
          $$ToolExecutionLogsTableFilterComposer,
          $$ToolExecutionLogsTableOrderingComposer,
          $$ToolExecutionLogsTableAnnotationComposer,
          $$ToolExecutionLogsTableCreateCompanionBuilder,
          $$ToolExecutionLogsTableUpdateCompanionBuilder,
          (
            ToolExecutionLog,
            BaseReferences<
              _$AppDatabase,
              $ToolExecutionLogsTable,
              ToolExecutionLog
            >,
          ),
          ToolExecutionLog,
          PrefetchHooks Function()
        > {
  $$ToolExecutionLogsTableTableManager(
    _$AppDatabase db,
    $ToolExecutionLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ToolExecutionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ToolExecutionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ToolExecutionLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> toolName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> safeSummary = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime> executedAt = const Value.absent(),
              }) => ToolExecutionLogsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                status: status,
                safeSummary: safeSummary,
                durationMs: durationMs,
                syncStatus: syncStatus,
                executedAt: executedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                required String slug,
                required String toolName,
                required String status,
                required String safeSummary,
                Value<int?> durationMs = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                required DateTime executedAt,
              }) => ToolExecutionLogsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                slug: slug,
                toolName: toolName,
                status: status,
                safeSummary: safeSummary,
                durationMs: durationMs,
                syncStatus: syncStatus,
                executedAt: executedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ToolExecutionLogsTable, ToolExecutionLog>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ToolExecutionLogsTable,
                    ToolExecutionLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ToolExecutionLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ToolExecutionLogsTable,
      ToolExecutionLog,
      $$ToolExecutionLogsTableFilterComposer,
      $$ToolExecutionLogsTableOrderingComposer,
      $$ToolExecutionLogsTableAnnotationComposer,
      $$ToolExecutionLogsTableCreateCompanionBuilder,
      $$ToolExecutionLogsTableUpdateCompanionBuilder,
      (
        ToolExecutionLog,
        BaseReferences<
          _$AppDatabase,
          $ToolExecutionLogsTable,
          ToolExecutionLog
        >,
      ),
      ToolExecutionLog,
      PrefetchHooks Function()
    >;
typedef $$LocalNotesTableCreateCompanionBuilder =
    LocalNotesCompanion Function({
      Value<String> ownerUserId,
      required String id,
      required String title,
      required String content,
      Value<bool> isPinned,
      Value<String> syncStatus,
      Value<bool> isDeleted,
      Value<String?> serverId,
      Value<int?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<String?> conflictServerTitle,
      Value<String?> conflictServerContent,
      Value<bool?> conflictServerPinned,
      Value<DateTime?> conflictServerUpdatedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LocalNotesTableUpdateCompanionBuilder =
    LocalNotesCompanion Function({
      Value<String> ownerUserId,
      Value<String> id,
      Value<String> title,
      Value<String> content,
      Value<bool> isPinned,
      Value<String> syncStatus,
      Value<bool> isDeleted,
      Value<String?> serverId,
      Value<int?> serverVersion,
      Value<DateTime?> serverUpdatedAt,
      Value<String?> conflictServerTitle,
      Value<String?> conflictServerContent,
      Value<bool?> conflictServerPinned,
      Value<DateTime?> conflictServerUpdatedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalNotesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalNotesTable> {
  $$LocalNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictServerTitle => $composableBuilder(
    column: $table.conflictServerTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictServerContent => $composableBuilder(
    column: $table.conflictServerContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get conflictServerPinned => $composableBuilder(
    column: $table.conflictServerPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get conflictServerUpdatedAt => $composableBuilder(
    column: $table.conflictServerUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalNotesTable> {
  $$LocalNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictServerTitle => $composableBuilder(
    column: $table.conflictServerTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictServerContent => $composableBuilder(
    column: $table.conflictServerContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get conflictServerPinned => $composableBuilder(
    column: $table.conflictServerPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get conflictServerUpdatedAt => $composableBuilder(
    column: $table.conflictServerUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalNotesTable> {
  $$LocalNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conflictServerTitle => $composableBuilder(
    column: $table.conflictServerTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conflictServerContent => $composableBuilder(
    column: $table.conflictServerContent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get conflictServerPinned => $composableBuilder(
    column: $table.conflictServerPinned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get conflictServerUpdatedAt => $composableBuilder(
    column: $table.conflictServerUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalNotesTable,
          LocalNote,
          $$LocalNotesTableFilterComposer,
          $$LocalNotesTableOrderingComposer,
          $$LocalNotesTableAnnotationComposer,
          $$LocalNotesTableCreateCompanionBuilder,
          $$LocalNotesTableUpdateCompanionBuilder,
          (
            LocalNote,
            BaseReferences<_$AppDatabase, $LocalNotesTable, LocalNote>,
          ),
          LocalNote,
          PrefetchHooks Function()
        > {
  $$LocalNotesTableTableManager(_$AppDatabase db, $LocalNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> conflictServerTitle = const Value.absent(),
                Value<String?> conflictServerContent = const Value.absent(),
                Value<bool?> conflictServerPinned = const Value.absent(),
                Value<DateTime?> conflictServerUpdatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNotesCompanion(
                ownerUserId: ownerUserId,
                id: id,
                title: title,
                content: content,
                isPinned: isPinned,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverId: serverId,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                conflictServerTitle: conflictServerTitle,
                conflictServerContent: conflictServerContent,
                conflictServerPinned: conflictServerPinned,
                conflictServerUpdatedAt: conflictServerUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                required String id,
                required String title,
                required String content,
                Value<bool> isPinned = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String?> conflictServerTitle = const Value.absent(),
                Value<String?> conflictServerContent = const Value.absent(),
                Value<bool?> conflictServerPinned = const Value.absent(),
                Value<DateTime?> conflictServerUpdatedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalNotesCompanion.insert(
                ownerUserId: ownerUserId,
                id: id,
                title: title,
                content: content,
                isPinned: isPinned,
                syncStatus: syncStatus,
                isDeleted: isDeleted,
                serverId: serverId,
                serverVersion: serverVersion,
                serverUpdatedAt: serverUpdatedAt,
                conflictServerTitle: conflictServerTitle,
                conflictServerContent: conflictServerContent,
                conflictServerPinned: conflictServerPinned,
                conflictServerUpdatedAt: conflictServerUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalNotesTable, LocalNote>(table),
                  BaseReferences<_$AppDatabase, $LocalNotesTable, LocalNote>(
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

typedef $$LocalNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalNotesTable,
      LocalNote,
      $$LocalNotesTableFilterComposer,
      $$LocalNotesTableOrderingComposer,
      $$LocalNotesTableAnnotationComposer,
      $$LocalNotesTableCreateCompanionBuilder,
      $$LocalNotesTableUpdateCompanionBuilder,
      (LocalNote, BaseReferences<_$AppDatabase, $LocalNotesTable, LocalNote>),
      LocalNote,
      PrefetchHooks Function()
    >;
typedef $$SyncOperationsTableCreateCompanionBuilder =
    SyncOperationsCompanion Function({
      required String operationId,
      required String ownerUserId,
      required String entityType,
      required String entityId,
      required String operationType,
      required String payloadJson,
      required DateTime createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<int> retryCount,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastErrorCode,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$SyncOperationsTableUpdateCompanionBuilder =
    SyncOperationsCompanion Function({
      Value<String> operationId,
      Value<String> ownerUserId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operationType,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<DateTime?> lastAttemptAt,
      Value<int> retryCount,
      Value<DateTime?> nextRetryAt,
      Value<String?> lastErrorCode,
      Value<String> status,
      Value<int> rowid,
    });

class $$SyncOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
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

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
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

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$SyncOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOperationsTable,
          SyncOperation,
          $$SyncOperationsTableFilterComposer,
          $$SyncOperationsTableOrderingComposer,
          $$SyncOperationsTableAnnotationComposer,
          $$SyncOperationsTableCreateCompanionBuilder,
          $$SyncOperationsTableUpdateCompanionBuilder,
          (
            SyncOperation,
            BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
          ),
          SyncOperation,
          PrefetchHooks Function()
        > {
  $$SyncOperationsTableTableManager(
    _$AppDatabase db,
    $SyncOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operationType = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion(
                operationId: operationId,
                ownerUserId: ownerUserId,
                entityType: entityType,
                entityId: entityId,
                operationType: operationType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastErrorCode: lastErrorCode,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String ownerUserId,
                required String entityType,
                required String entityId,
                required String operationType,
                required String payloadJson,
                required DateTime createdAt,
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion.insert(
                operationId: operationId,
                ownerUserId: ownerUserId,
                entityType: entityType,
                entityId: entityId,
                operationType: operationType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                lastAttemptAt: lastAttemptAt,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastErrorCode: lastErrorCode,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOperationsTable, SyncOperation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOperationsTable,
                    SyncOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOperationsTable,
      SyncOperation,
      $$SyncOperationsTableFilterComposer,
      $$SyncOperationsTableOrderingComposer,
      $$SyncOperationsTableAnnotationComposer,
      $$SyncOperationsTableCreateCompanionBuilder,
      $$SyncOperationsTableUpdateCompanionBuilder,
      (
        SyncOperation,
        BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
      ),
      SyncOperation,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableCreateCompanionBuilder =
    SyncMetadataCompanion Function({
      required String ownerUserId,
      Value<DateTime?> lastSyncedAt,
      Value<String?> lastSyncCursor,
      Value<String?> lastErrorCode,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableUpdateCompanionBuilder =
    SyncMetadataCompanion Function({
      Value<String> ownerUserId,
      Value<DateTime?> lastSyncedAt,
      Value<String?> lastSyncCursor,
      Value<String?> lastErrorCode,
      Value<int> rowid,
    });

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncCursor => $composableBuilder(
    column: $table.lastSyncCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncCursor => $composableBuilder(
    column: $table.lastSyncCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSyncCursor => $composableBuilder(
    column: $table.lastSyncCursor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );
}

class $$SyncMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTable,
          SyncMetadataData,
          $$SyncMetadataTableFilterComposer,
          $$SyncMetadataTableOrderingComposer,
          $$SyncMetadataTableAnnotationComposer,
          $$SyncMetadataTableCreateCompanionBuilder,
          $$SyncMetadataTableUpdateCompanionBuilder,
          (
            SyncMetadataData,
            BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
          ),
          SyncMetadataData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastSyncCursor = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion(
                ownerUserId: ownerUserId,
                lastSyncedAt: lastSyncedAt,
                lastSyncCursor: lastSyncCursor,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastSyncCursor = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion.insert(
                ownerUserId: ownerUserId,
                lastSyncedAt: lastSyncedAt,
                lastSyncCursor: lastSyncCursor,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTable, SyncMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataTable,
                    SyncMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTable,
      SyncMetadataData,
      $$SyncMetadataTableFilterComposer,
      $$SyncMetadataTableOrderingComposer,
      $$SyncMetadataTableAnnotationComposer,
      $$SyncMetadataTableCreateCompanionBuilder,
      $$SyncMetadataTableUpdateCompanionBuilder,
      (
        SyncMetadataData,
        BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
      ),
      SyncMetadataData,
      PrefetchHooks Function()
    >;
typedef $$CachedGuidesTableCreateCompanionBuilder =
    CachedGuidesCompanion Function({
      required String slug,
      required String serverId,
      required String platform,
      Value<String> categorySlug,
      Value<String> categoryName,
      required String title,
      required String summary,
      required String disclaimer,
      Value<String> difficulty,
      Value<int> estimatedReadMinutes,
      Value<bool> isFeatured,
      Value<String?> coverImageRef,
      required String stepsJson,
      Value<String> warningsJson,
      Value<String> prerequisitesJson,
      Value<String> relatedSlugsJson,
      Value<int> androidMinSdk,
      Value<int> sortOrder,
      Value<String> requestedLanguage,
      Value<String> actualLanguage,
      Value<bool> isFallbackLanguage,
      required DateTime serverUpdatedAt,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedGuidesTableUpdateCompanionBuilder =
    CachedGuidesCompanion Function({
      Value<String> slug,
      Value<String> serverId,
      Value<String> platform,
      Value<String> categorySlug,
      Value<String> categoryName,
      Value<String> title,
      Value<String> summary,
      Value<String> disclaimer,
      Value<String> difficulty,
      Value<int> estimatedReadMinutes,
      Value<bool> isFeatured,
      Value<String?> coverImageRef,
      Value<String> stepsJson,
      Value<String> warningsJson,
      Value<String> prerequisitesJson,
      Value<String> relatedSlugsJson,
      Value<int> androidMinSdk,
      Value<int> sortOrder,
      Value<String> requestedLanguage,
      Value<String> actualLanguage,
      Value<bool> isFallbackLanguage,
      Value<DateTime> serverUpdatedAt,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedGuidesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedGuidesTable> {
  $$CachedGuidesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disclaimer => $composableBuilder(
    column: $table.disclaimer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedReadMinutes => $composableBuilder(
    column: $table.estimatedReadMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prerequisitesJson => $composableBuilder(
    column: $table.prerequisitesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedSlugsJson => $composableBuilder(
    column: $table.relatedSlugsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get androidMinSdk => $composableBuilder(
    column: $table.androidMinSdk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualLanguage => $composableBuilder(
    column: $table.actualLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFallbackLanguage => $composableBuilder(
    column: $table.isFallbackLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedGuidesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedGuidesTable> {
  $$CachedGuidesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disclaimer => $composableBuilder(
    column: $table.disclaimer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedReadMinutes => $composableBuilder(
    column: $table.estimatedReadMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prerequisitesJson => $composableBuilder(
    column: $table.prerequisitesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedSlugsJson => $composableBuilder(
    column: $table.relatedSlugsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get androidMinSdk => $composableBuilder(
    column: $table.androidMinSdk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualLanguage => $composableBuilder(
    column: $table.actualLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFallbackLanguage => $composableBuilder(
    column: $table.isFallbackLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedGuidesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedGuidesTable> {
  $$CachedGuidesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get disclaimer => $composableBuilder(
    column: $table.disclaimer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedReadMinutes => $composableBuilder(
    column: $table.estimatedReadMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFeatured => $composableBuilder(
    column: $table.isFeatured,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImageRef => $composableBuilder(
    column: $table.coverImageRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stepsJson =>
      $composableBuilder(column: $table.stepsJson, builder: (column) => column);

  GeneratedColumn<String> get warningsJson => $composableBuilder(
    column: $table.warningsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prerequisitesJson => $composableBuilder(
    column: $table.prerequisitesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relatedSlugsJson => $composableBuilder(
    column: $table.relatedSlugsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get androidMinSdk => $composableBuilder(
    column: $table.androidMinSdk,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get requestedLanguage => $composableBuilder(
    column: $table.requestedLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actualLanguage => $composableBuilder(
    column: $table.actualLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFallbackLanguage => $composableBuilder(
    column: $table.isFallbackLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedGuidesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedGuidesTable,
          CachedGuide,
          $$CachedGuidesTableFilterComposer,
          $$CachedGuidesTableOrderingComposer,
          $$CachedGuidesTableAnnotationComposer,
          $$CachedGuidesTableCreateCompanionBuilder,
          $$CachedGuidesTableUpdateCompanionBuilder,
          (
            CachedGuide,
            BaseReferences<_$AppDatabase, $CachedGuidesTable, CachedGuide>,
          ),
          CachedGuide,
          PrefetchHooks Function()
        > {
  $$CachedGuidesTableTableManager(_$AppDatabase db, $CachedGuidesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedGuidesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedGuidesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedGuidesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> slug = const Value.absent(),
                Value<String> serverId = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> categorySlug = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> disclaimer = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<int> estimatedReadMinutes = const Value.absent(),
                Value<bool> isFeatured = const Value.absent(),
                Value<String?> coverImageRef = const Value.absent(),
                Value<String> stepsJson = const Value.absent(),
                Value<String> warningsJson = const Value.absent(),
                Value<String> prerequisitesJson = const Value.absent(),
                Value<String> relatedSlugsJson = const Value.absent(),
                Value<int> androidMinSdk = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> requestedLanguage = const Value.absent(),
                Value<String> actualLanguage = const Value.absent(),
                Value<bool> isFallbackLanguage = const Value.absent(),
                Value<DateTime> serverUpdatedAt = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedGuidesCompanion(
                slug: slug,
                serverId: serverId,
                platform: platform,
                categorySlug: categorySlug,
                categoryName: categoryName,
                title: title,
                summary: summary,
                disclaimer: disclaimer,
                difficulty: difficulty,
                estimatedReadMinutes: estimatedReadMinutes,
                isFeatured: isFeatured,
                coverImageRef: coverImageRef,
                stepsJson: stepsJson,
                warningsJson: warningsJson,
                prerequisitesJson: prerequisitesJson,
                relatedSlugsJson: relatedSlugsJson,
                androidMinSdk: androidMinSdk,
                sortOrder: sortOrder,
                requestedLanguage: requestedLanguage,
                actualLanguage: actualLanguage,
                isFallbackLanguage: isFallbackLanguage,
                serverUpdatedAt: serverUpdatedAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String slug,
                required String serverId,
                required String platform,
                Value<String> categorySlug = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                required String title,
                required String summary,
                required String disclaimer,
                Value<String> difficulty = const Value.absent(),
                Value<int> estimatedReadMinutes = const Value.absent(),
                Value<bool> isFeatured = const Value.absent(),
                Value<String?> coverImageRef = const Value.absent(),
                required String stepsJson,
                Value<String> warningsJson = const Value.absent(),
                Value<String> prerequisitesJson = const Value.absent(),
                Value<String> relatedSlugsJson = const Value.absent(),
                Value<int> androidMinSdk = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> requestedLanguage = const Value.absent(),
                Value<String> actualLanguage = const Value.absent(),
                Value<bool> isFallbackLanguage = const Value.absent(),
                required DateTime serverUpdatedAt,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedGuidesCompanion.insert(
                slug: slug,
                serverId: serverId,
                platform: platform,
                categorySlug: categorySlug,
                categoryName: categoryName,
                title: title,
                summary: summary,
                disclaimer: disclaimer,
                difficulty: difficulty,
                estimatedReadMinutes: estimatedReadMinutes,
                isFeatured: isFeatured,
                coverImageRef: coverImageRef,
                stepsJson: stepsJson,
                warningsJson: warningsJson,
                prerequisitesJson: prerequisitesJson,
                relatedSlugsJson: relatedSlugsJson,
                androidMinSdk: androidMinSdk,
                sortOrder: sortOrder,
                requestedLanguage: requestedLanguage,
                actualLanguage: actualLanguage,
                isFallbackLanguage: isFallbackLanguage,
                serverUpdatedAt: serverUpdatedAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedGuidesTable, CachedGuide>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedGuidesTable,
                    CachedGuide
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedGuidesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedGuidesTable,
      CachedGuide,
      $$CachedGuidesTableFilterComposer,
      $$CachedGuidesTableOrderingComposer,
      $$CachedGuidesTableAnnotationComposer,
      $$CachedGuidesTableCreateCompanionBuilder,
      $$CachedGuidesTableUpdateCompanionBuilder,
      (
        CachedGuide,
        BaseReferences<_$AppDatabase, $CachedGuidesTable, CachedGuide>,
      ),
      CachedGuide,
      PrefetchHooks Function()
    >;
typedef $$GuideBookmarksTableCreateCompanionBuilder =
    GuideBookmarksCompanion Function({
      Value<String> ownerUserId,
      required String slug,
      required String titleSnapshot,
      required String platform,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$GuideBookmarksTableUpdateCompanionBuilder =
    GuideBookmarksCompanion Function({
      Value<String> ownerUserId,
      Value<String> slug,
      Value<String> titleSnapshot,
      Value<String> platform,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$GuideBookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $GuideBookmarksTable> {
  $$GuideBookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideBookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $GuideBookmarksTable> {
  $$GuideBookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideBookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuideBookmarksTable> {
  $$GuideBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GuideBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuideBookmarksTable,
          GuideBookmark,
          $$GuideBookmarksTableFilterComposer,
          $$GuideBookmarksTableOrderingComposer,
          $$GuideBookmarksTableAnnotationComposer,
          $$GuideBookmarksTableCreateCompanionBuilder,
          $$GuideBookmarksTableUpdateCompanionBuilder,
          (
            GuideBookmark,
            BaseReferences<_$AppDatabase, $GuideBookmarksTable, GuideBookmark>,
          ),
          GuideBookmark,
          PrefetchHooks Function()
        > {
  $$GuideBookmarksTableTableManager(
    _$AppDatabase db,
    $GuideBookmarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> titleSnapshot = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideBookmarksCompanion(
                ownerUserId: ownerUserId,
                slug: slug,
                titleSnapshot: titleSnapshot,
                platform: platform,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                required String slug,
                required String titleSnapshot,
                required String platform,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => GuideBookmarksCompanion.insert(
                ownerUserId: ownerUserId,
                slug: slug,
                titleSnapshot: titleSnapshot,
                platform: platform,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideBookmarksTable, GuideBookmark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GuideBookmarksTable,
                    GuideBookmark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuideBookmarksTable,
      GuideBookmark,
      $$GuideBookmarksTableFilterComposer,
      $$GuideBookmarksTableOrderingComposer,
      $$GuideBookmarksTableAnnotationComposer,
      $$GuideBookmarksTableCreateCompanionBuilder,
      $$GuideBookmarksTableUpdateCompanionBuilder,
      (
        GuideBookmark,
        BaseReferences<_$AppDatabase, $GuideBookmarksTable, GuideBookmark>,
      ),
      GuideBookmark,
      PrefetchHooks Function()
    >;
typedef $$GuideReadingStatesTableCreateCompanionBuilder =
    GuideReadingStatesCompanion Function({
      Value<String> ownerUserId,
      required String slug,
      Value<String> completedStepsJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$GuideReadingStatesTableUpdateCompanionBuilder =
    GuideReadingStatesCompanion Function({
      Value<String> ownerUserId,
      Value<String> slug,
      Value<String> completedStepsJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$GuideReadingStatesTableFilterComposer
    extends Composer<_$AppDatabase, $GuideReadingStatesTable> {
  $$GuideReadingStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedStepsJson => $composableBuilder(
    column: $table.completedStepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideReadingStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $GuideReadingStatesTable> {
  $$GuideReadingStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedStepsJson => $composableBuilder(
    column: $table.completedStepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideReadingStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuideReadingStatesTable> {
  $$GuideReadingStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get completedStepsJson => $composableBuilder(
    column: $table.completedStepsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GuideReadingStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuideReadingStatesTable,
          GuideReadingState,
          $$GuideReadingStatesTableFilterComposer,
          $$GuideReadingStatesTableOrderingComposer,
          $$GuideReadingStatesTableAnnotationComposer,
          $$GuideReadingStatesTableCreateCompanionBuilder,
          $$GuideReadingStatesTableUpdateCompanionBuilder,
          (
            GuideReadingState,
            BaseReferences<
              _$AppDatabase,
              $GuideReadingStatesTable,
              GuideReadingState
            >,
          ),
          GuideReadingState,
          PrefetchHooks Function()
        > {
  $$GuideReadingStatesTableTableManager(
    _$AppDatabase db,
    $GuideReadingStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideReadingStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideReadingStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideReadingStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> completedStepsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideReadingStatesCompanion(
                ownerUserId: ownerUserId,
                slug: slug,
                completedStepsJson: completedStepsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                required String slug,
                Value<String> completedStepsJson = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => GuideReadingStatesCompanion.insert(
                ownerUserId: ownerUserId,
                slug: slug,
                completedStepsJson: completedStepsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideReadingStatesTable, GuideReadingState>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $GuideReadingStatesTable,
                    GuideReadingState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideReadingStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuideReadingStatesTable,
      GuideReadingState,
      $$GuideReadingStatesTableFilterComposer,
      $$GuideReadingStatesTableOrderingComposer,
      $$GuideReadingStatesTableAnnotationComposer,
      $$GuideReadingStatesTableCreateCompanionBuilder,
      $$GuideReadingStatesTableUpdateCompanionBuilder,
      (
        GuideReadingState,
        BaseReferences<
          _$AppDatabase,
          $GuideReadingStatesTable,
          GuideReadingState
        >,
      ),
      GuideReadingState,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WritingRecordsTableTableManager get writingRecords =>
      $$WritingRecordsTableTableManager(_db, _db.writingRecords);
  $$FavoriteToolsTableTableManager get favoriteTools =>
      $$FavoriteToolsTableTableManager(_db, _db.favoriteTools);
  $$RecentToolsTableTableManager get recentTools =>
      $$RecentToolsTableTableManager(_db, _db.recentTools);
  $$ToolExecutionLogsTableTableManager get toolExecutionLogs =>
      $$ToolExecutionLogsTableTableManager(_db, _db.toolExecutionLogs);
  $$LocalNotesTableTableManager get localNotes =>
      $$LocalNotesTableTableManager(_db, _db.localNotes);
  $$SyncOperationsTableTableManager get syncOperations =>
      $$SyncOperationsTableTableManager(_db, _db.syncOperations);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
  $$CachedGuidesTableTableManager get cachedGuides =>
      $$CachedGuidesTableTableManager(_db, _db.cachedGuides);
  $$GuideBookmarksTableTableManager get guideBookmarks =>
      $$GuideBookmarksTableTableManager(_db, _db.guideBookmarks);
  $$GuideReadingStatesTableTableManager get guideReadingStates =>
      $$GuideReadingStatesTableTableManager(_db, _db.guideReadingStates);
}
