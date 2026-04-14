// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ConsultationsTableTable extends ConsultationsTable
    with TableInfo<$ConsultationsTableTable, ConsultationsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsultationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _patientNameMeta =
      const VerificationMeta('patientName');
  @override
  late final GeneratedColumn<String> patientName = GeneratedColumn<String>(
      'patient_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _patientAgeMeta =
      const VerificationMeta('patientAge');
  @override
  late final GeneratedColumn<int> patientAge = GeneratedColumn<int>(
      'patient_age', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _patientSexMeta =
      const VerificationMeta('patientSex');
  @override
  late final GeneratedColumn<String> patientSex = GeneratedColumn<String>(
      'patient_sex', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _patientWeightMeta =
      const VerificationMeta('patientWeight');
  @override
  late final GeneratedColumn<double> patientWeight = GeneratedColumn<double>(
      'patient_weight', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _patientHeightMeta =
      const VerificationMeta('patientHeight');
  @override
  late final GeneratedColumn<double> patientHeight = GeneratedColumn<double>(
      'patient_height', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _symptomsTextMeta =
      const VerificationMeta('symptomsText');
  @override
  late final GeneratedColumn<String> symptomsText = GeneratedColumn<String>(
      'symptoms_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _symptomsChipsJsonMeta =
      const VerificationMeta('symptomsChipsJson');
  @override
  late final GeneratedColumn<String> symptomsChipsJson =
      GeneratedColumn<String>('symptoms_chips_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _durationMeta =
      const VerificationMeta('duration');
  @override
  late final GeneratedColumn<String> duration = GeneratedColumn<String>(
      'duration', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _intensityMeta =
      const VerificationMeta('intensity');
  @override
  late final GeneratedColumn<int> intensity = GeneratedColumn<int>(
      'intensity', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _medicationsMeta =
      const VerificationMeta('medications');
  @override
  late final GeneratedColumn<String> medications = GeneratedColumn<String>(
      'medications', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _allergiesMeta =
      const VerificationMeta('allergies');
  @override
  late final GeneratedColumn<String> allergies = GeneratedColumn<String>(
      'allergies', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _chronicConditionsMeta =
      const VerificationMeta('chronicConditions');
  @override
  late final GeneratedColumn<String> chronicConditions =
      GeneratedColumn<String>('chronic_conditions', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _resultJsonMeta =
      const VerificationMeta('resultJson');
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
      'result_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _urgencyLevelMeta =
      const VerificationMeta('urgencyLevel');
  @override
  late final GeneratedColumn<String> urgencyLevel = GeneratedColumn<String>(
      'urgency_level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        createdAt,
        patientName,
        patientAge,
        patientSex,
        patientWeight,
        patientHeight,
        symptomsText,
        symptomsChipsJson,
        duration,
        intensity,
        medications,
        allergies,
        chronicConditions,
        resultJson,
        urgencyLevel
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consultations_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<ConsultationsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('patient_name')) {
      context.handle(
          _patientNameMeta,
          patientName.isAcceptableOrUnknown(
              data['patient_name']!, _patientNameMeta));
    } else if (isInserting) {
      context.missing(_patientNameMeta);
    }
    if (data.containsKey('patient_age')) {
      context.handle(
          _patientAgeMeta,
          patientAge.isAcceptableOrUnknown(
              data['patient_age']!, _patientAgeMeta));
    } else if (isInserting) {
      context.missing(_patientAgeMeta);
    }
    if (data.containsKey('patient_sex')) {
      context.handle(
          _patientSexMeta,
          patientSex.isAcceptableOrUnknown(
              data['patient_sex']!, _patientSexMeta));
    } else if (isInserting) {
      context.missing(_patientSexMeta);
    }
    if (data.containsKey('patient_weight')) {
      context.handle(
          _patientWeightMeta,
          patientWeight.isAcceptableOrUnknown(
              data['patient_weight']!, _patientWeightMeta));
    }
    if (data.containsKey('patient_height')) {
      context.handle(
          _patientHeightMeta,
          patientHeight.isAcceptableOrUnknown(
              data['patient_height']!, _patientHeightMeta));
    }
    if (data.containsKey('symptoms_text')) {
      context.handle(
          _symptomsTextMeta,
          symptomsText.isAcceptableOrUnknown(
              data['symptoms_text']!, _symptomsTextMeta));
    } else if (isInserting) {
      context.missing(_symptomsTextMeta);
    }
    if (data.containsKey('symptoms_chips_json')) {
      context.handle(
          _symptomsChipsJsonMeta,
          symptomsChipsJson.isAcceptableOrUnknown(
              data['symptoms_chips_json']!, _symptomsChipsJsonMeta));
    } else if (isInserting) {
      context.missing(_symptomsChipsJsonMeta);
    }
    if (data.containsKey('duration')) {
      context.handle(_durationMeta,
          duration.isAcceptableOrUnknown(data['duration']!, _durationMeta));
    }
    if (data.containsKey('intensity')) {
      context.handle(_intensityMeta,
          intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta));
    }
    if (data.containsKey('medications')) {
      context.handle(
          _medicationsMeta,
          medications.isAcceptableOrUnknown(
              data['medications']!, _medicationsMeta));
    }
    if (data.containsKey('allergies')) {
      context.handle(_allergiesMeta,
          allergies.isAcceptableOrUnknown(data['allergies']!, _allergiesMeta));
    }
    if (data.containsKey('chronic_conditions')) {
      context.handle(
          _chronicConditionsMeta,
          chronicConditions.isAcceptableOrUnknown(
              data['chronic_conditions']!, _chronicConditionsMeta));
    }
    if (data.containsKey('result_json')) {
      context.handle(
          _resultJsonMeta,
          resultJson.isAcceptableOrUnknown(
              data['result_json']!, _resultJsonMeta));
    } else if (isInserting) {
      context.missing(_resultJsonMeta);
    }
    if (data.containsKey('urgency_level')) {
      context.handle(
          _urgencyLevelMeta,
          urgencyLevel.isAcceptableOrUnknown(
              data['urgency_level']!, _urgencyLevelMeta));
    } else if (isInserting) {
      context.missing(_urgencyLevelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsultationsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsultationsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      patientName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}patient_name'])!,
      patientAge: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}patient_age'])!,
      patientSex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}patient_sex'])!,
      patientWeight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}patient_weight']),
      patientHeight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}patient_height']),
      symptomsText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symptoms_text'])!,
      symptomsChipsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}symptoms_chips_json'])!,
      duration: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}duration']),
      intensity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}intensity']),
      medications: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}medications']),
      allergies: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}allergies']),
      chronicConditions: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}chronic_conditions']),
      resultJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result_json'])!,
      urgencyLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}urgency_level'])!,
    );
  }

  @override
  $ConsultationsTableTable createAlias(String alias) {
    return $ConsultationsTableTable(attachedDatabase, alias);
  }
}

class ConsultationsTableData extends DataClass
    implements Insertable<ConsultationsTableData> {
  final int id;
  final String userId;
  final String createdAt;
  final String patientName;
  final int patientAge;
  final String patientSex;
  final double? patientWeight;
  final double? patientHeight;
  final String symptomsText;
  final String symptomsChipsJson;
  final String? duration;
  final int? intensity;
  final String? medications;
  final String? allergies;
  final String? chronicConditions;
  final String resultJson;
  final String urgencyLevel;
  const ConsultationsTableData(
      {required this.id,
      required this.userId,
      required this.createdAt,
      required this.patientName,
      required this.patientAge,
      required this.patientSex,
      this.patientWeight,
      this.patientHeight,
      required this.symptomsText,
      required this.symptomsChipsJson,
      this.duration,
      this.intensity,
      this.medications,
      this.allergies,
      this.chronicConditions,
      required this.resultJson,
      required this.urgencyLevel});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['created_at'] = Variable<String>(createdAt);
    map['patient_name'] = Variable<String>(patientName);
    map['patient_age'] = Variable<int>(patientAge);
    map['patient_sex'] = Variable<String>(patientSex);
    if (!nullToAbsent || patientWeight != null) {
      map['patient_weight'] = Variable<double>(patientWeight);
    }
    if (!nullToAbsent || patientHeight != null) {
      map['patient_height'] = Variable<double>(patientHeight);
    }
    map['symptoms_text'] = Variable<String>(symptomsText);
    map['symptoms_chips_json'] = Variable<String>(symptomsChipsJson);
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<String>(duration);
    }
    if (!nullToAbsent || intensity != null) {
      map['intensity'] = Variable<int>(intensity);
    }
    if (!nullToAbsent || medications != null) {
      map['medications'] = Variable<String>(medications);
    }
    if (!nullToAbsent || allergies != null) {
      map['allergies'] = Variable<String>(allergies);
    }
    if (!nullToAbsent || chronicConditions != null) {
      map['chronic_conditions'] = Variable<String>(chronicConditions);
    }
    map['result_json'] = Variable<String>(resultJson);
    map['urgency_level'] = Variable<String>(urgencyLevel);
    return map;
  }

  ConsultationsTableCompanion toCompanion(bool nullToAbsent) {
    return ConsultationsTableCompanion(
      id: Value(id),
      userId: Value(userId),
      createdAt: Value(createdAt),
      patientName: Value(patientName),
      patientAge: Value(patientAge),
      patientSex: Value(patientSex),
      patientWeight: patientWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(patientWeight),
      patientHeight: patientHeight == null && nullToAbsent
          ? const Value.absent()
          : Value(patientHeight),
      symptomsText: Value(symptomsText),
      symptomsChipsJson: Value(symptomsChipsJson),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      intensity: intensity == null && nullToAbsent
          ? const Value.absent()
          : Value(intensity),
      medications: medications == null && nullToAbsent
          ? const Value.absent()
          : Value(medications),
      allergies: allergies == null && nullToAbsent
          ? const Value.absent()
          : Value(allergies),
      chronicConditions: chronicConditions == null && nullToAbsent
          ? const Value.absent()
          : Value(chronicConditions),
      resultJson: Value(resultJson),
      urgencyLevel: Value(urgencyLevel),
    );
  }

  factory ConsultationsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsultationsTableData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      patientName: serializer.fromJson<String>(json['patientName']),
      patientAge: serializer.fromJson<int>(json['patientAge']),
      patientSex: serializer.fromJson<String>(json['patientSex']),
      patientWeight: serializer.fromJson<double?>(json['patientWeight']),
      patientHeight: serializer.fromJson<double?>(json['patientHeight']),
      symptomsText: serializer.fromJson<String>(json['symptomsText']),
      symptomsChipsJson: serializer.fromJson<String>(json['symptomsChipsJson']),
      duration: serializer.fromJson<String?>(json['duration']),
      intensity: serializer.fromJson<int?>(json['intensity']),
      medications: serializer.fromJson<String?>(json['medications']),
      allergies: serializer.fromJson<String?>(json['allergies']),
      chronicConditions:
          serializer.fromJson<String?>(json['chronicConditions']),
      resultJson: serializer.fromJson<String>(json['resultJson']),
      urgencyLevel: serializer.fromJson<String>(json['urgencyLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'createdAt': serializer.toJson<String>(createdAt),
      'patientName': serializer.toJson<String>(patientName),
      'patientAge': serializer.toJson<int>(patientAge),
      'patientSex': serializer.toJson<String>(patientSex),
      'patientWeight': serializer.toJson<double?>(patientWeight),
      'patientHeight': serializer.toJson<double?>(patientHeight),
      'symptomsText': serializer.toJson<String>(symptomsText),
      'symptomsChipsJson': serializer.toJson<String>(symptomsChipsJson),
      'duration': serializer.toJson<String?>(duration),
      'intensity': serializer.toJson<int?>(intensity),
      'medications': serializer.toJson<String?>(medications),
      'allergies': serializer.toJson<String?>(allergies),
      'chronicConditions': serializer.toJson<String?>(chronicConditions),
      'resultJson': serializer.toJson<String>(resultJson),
      'urgencyLevel': serializer.toJson<String>(urgencyLevel),
    };
  }

  ConsultationsTableData copyWith(
          {int? id,
          String? userId,
          String? createdAt,
          String? patientName,
          int? patientAge,
          String? patientSex,
          Value<double?> patientWeight = const Value.absent(),
          Value<double?> patientHeight = const Value.absent(),
          String? symptomsText,
          String? symptomsChipsJson,
          Value<String?> duration = const Value.absent(),
          Value<int?> intensity = const Value.absent(),
          Value<String?> medications = const Value.absent(),
          Value<String?> allergies = const Value.absent(),
          Value<String?> chronicConditions = const Value.absent(),
          String? resultJson,
          String? urgencyLevel}) =>
      ConsultationsTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        createdAt: createdAt ?? this.createdAt,
        patientName: patientName ?? this.patientName,
        patientAge: patientAge ?? this.patientAge,
        patientSex: patientSex ?? this.patientSex,
        patientWeight:
            patientWeight.present ? patientWeight.value : this.patientWeight,
        patientHeight:
            patientHeight.present ? patientHeight.value : this.patientHeight,
        symptomsText: symptomsText ?? this.symptomsText,
        symptomsChipsJson: symptomsChipsJson ?? this.symptomsChipsJson,
        duration: duration.present ? duration.value : this.duration,
        intensity: intensity.present ? intensity.value : this.intensity,
        medications: medications.present ? medications.value : this.medications,
        allergies: allergies.present ? allergies.value : this.allergies,
        chronicConditions: chronicConditions.present
            ? chronicConditions.value
            : this.chronicConditions,
        resultJson: resultJson ?? this.resultJson,
        urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      );
  ConsultationsTableData copyWithCompanion(ConsultationsTableCompanion data) {
    return ConsultationsTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      patientName:
          data.patientName.present ? data.patientName.value : this.patientName,
      patientAge:
          data.patientAge.present ? data.patientAge.value : this.patientAge,
      patientSex:
          data.patientSex.present ? data.patientSex.value : this.patientSex,
      patientWeight: data.patientWeight.present
          ? data.patientWeight.value
          : this.patientWeight,
      patientHeight: data.patientHeight.present
          ? data.patientHeight.value
          : this.patientHeight,
      symptomsText: data.symptomsText.present
          ? data.symptomsText.value
          : this.symptomsText,
      symptomsChipsJson: data.symptomsChipsJson.present
          ? data.symptomsChipsJson.value
          : this.symptomsChipsJson,
      duration: data.duration.present ? data.duration.value : this.duration,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      medications:
          data.medications.present ? data.medications.value : this.medications,
      allergies: data.allergies.present ? data.allergies.value : this.allergies,
      chronicConditions: data.chronicConditions.present
          ? data.chronicConditions.value
          : this.chronicConditions,
      resultJson:
          data.resultJson.present ? data.resultJson.value : this.resultJson,
      urgencyLevel: data.urgencyLevel.present
          ? data.urgencyLevel.value
          : this.urgencyLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsultationsTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('patientName: $patientName, ')
          ..write('patientAge: $patientAge, ')
          ..write('patientSex: $patientSex, ')
          ..write('patientWeight: $patientWeight, ')
          ..write('patientHeight: $patientHeight, ')
          ..write('symptomsText: $symptomsText, ')
          ..write('symptomsChipsJson: $symptomsChipsJson, ')
          ..write('duration: $duration, ')
          ..write('intensity: $intensity, ')
          ..write('medications: $medications, ')
          ..write('allergies: $allergies, ')
          ..write('chronicConditions: $chronicConditions, ')
          ..write('resultJson: $resultJson, ')
          ..write('urgencyLevel: $urgencyLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      createdAt,
      patientName,
      patientAge,
      patientSex,
      patientWeight,
      patientHeight,
      symptomsText,
      symptomsChipsJson,
      duration,
      intensity,
      medications,
      allergies,
      chronicConditions,
      resultJson,
      urgencyLevel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsultationsTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.createdAt == this.createdAt &&
          other.patientName == this.patientName &&
          other.patientAge == this.patientAge &&
          other.patientSex == this.patientSex &&
          other.patientWeight == this.patientWeight &&
          other.patientHeight == this.patientHeight &&
          other.symptomsText == this.symptomsText &&
          other.symptomsChipsJson == this.symptomsChipsJson &&
          other.duration == this.duration &&
          other.intensity == this.intensity &&
          other.medications == this.medications &&
          other.allergies == this.allergies &&
          other.chronicConditions == this.chronicConditions &&
          other.resultJson == this.resultJson &&
          other.urgencyLevel == this.urgencyLevel);
}

class ConsultationsTableCompanion
    extends UpdateCompanion<ConsultationsTableData> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> createdAt;
  final Value<String> patientName;
  final Value<int> patientAge;
  final Value<String> patientSex;
  final Value<double?> patientWeight;
  final Value<double?> patientHeight;
  final Value<String> symptomsText;
  final Value<String> symptomsChipsJson;
  final Value<String?> duration;
  final Value<int?> intensity;
  final Value<String?> medications;
  final Value<String?> allergies;
  final Value<String?> chronicConditions;
  final Value<String> resultJson;
  final Value<String> urgencyLevel;
  const ConsultationsTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.patientName = const Value.absent(),
    this.patientAge = const Value.absent(),
    this.patientSex = const Value.absent(),
    this.patientWeight = const Value.absent(),
    this.patientHeight = const Value.absent(),
    this.symptomsText = const Value.absent(),
    this.symptomsChipsJson = const Value.absent(),
    this.duration = const Value.absent(),
    this.intensity = const Value.absent(),
    this.medications = const Value.absent(),
    this.allergies = const Value.absent(),
    this.chronicConditions = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.urgencyLevel = const Value.absent(),
  });
  ConsultationsTableCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String createdAt,
    required String patientName,
    required int patientAge,
    required String patientSex,
    this.patientWeight = const Value.absent(),
    this.patientHeight = const Value.absent(),
    required String symptomsText,
    required String symptomsChipsJson,
    this.duration = const Value.absent(),
    this.intensity = const Value.absent(),
    this.medications = const Value.absent(),
    this.allergies = const Value.absent(),
    this.chronicConditions = const Value.absent(),
    required String resultJson,
    required String urgencyLevel,
  })  : userId = Value(userId),
        createdAt = Value(createdAt),
        patientName = Value(patientName),
        patientAge = Value(patientAge),
        patientSex = Value(patientSex),
        symptomsText = Value(symptomsText),
        symptomsChipsJson = Value(symptomsChipsJson),
        resultJson = Value(resultJson),
        urgencyLevel = Value(urgencyLevel);
  static Insertable<ConsultationsTableData> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? createdAt,
    Expression<String>? patientName,
    Expression<int>? patientAge,
    Expression<String>? patientSex,
    Expression<double>? patientWeight,
    Expression<double>? patientHeight,
    Expression<String>? symptomsText,
    Expression<String>? symptomsChipsJson,
    Expression<String>? duration,
    Expression<int>? intensity,
    Expression<String>? medications,
    Expression<String>? allergies,
    Expression<String>? chronicConditions,
    Expression<String>? resultJson,
    Expression<String>? urgencyLevel,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (createdAt != null) 'created_at': createdAt,
      if (patientName != null) 'patient_name': patientName,
      if (patientAge != null) 'patient_age': patientAge,
      if (patientSex != null) 'patient_sex': patientSex,
      if (patientWeight != null) 'patient_weight': patientWeight,
      if (patientHeight != null) 'patient_height': patientHeight,
      if (symptomsText != null) 'symptoms_text': symptomsText,
      if (symptomsChipsJson != null) 'symptoms_chips_json': symptomsChipsJson,
      if (duration != null) 'duration': duration,
      if (intensity != null) 'intensity': intensity,
      if (medications != null) 'medications': medications,
      if (allergies != null) 'allergies': allergies,
      if (chronicConditions != null) 'chronic_conditions': chronicConditions,
      if (resultJson != null) 'result_json': resultJson,
      if (urgencyLevel != null) 'urgency_level': urgencyLevel,
    });
  }

  ConsultationsTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<String>? createdAt,
      Value<String>? patientName,
      Value<int>? patientAge,
      Value<String>? patientSex,
      Value<double?>? patientWeight,
      Value<double?>? patientHeight,
      Value<String>? symptomsText,
      Value<String>? symptomsChipsJson,
      Value<String?>? duration,
      Value<int?>? intensity,
      Value<String?>? medications,
      Value<String?>? allergies,
      Value<String?>? chronicConditions,
      Value<String>? resultJson,
      Value<String>? urgencyLevel}) {
    return ConsultationsTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      patientName: patientName ?? this.patientName,
      patientAge: patientAge ?? this.patientAge,
      patientSex: patientSex ?? this.patientSex,
      patientWeight: patientWeight ?? this.patientWeight,
      patientHeight: patientHeight ?? this.patientHeight,
      symptomsText: symptomsText ?? this.symptomsText,
      symptomsChipsJson: symptomsChipsJson ?? this.symptomsChipsJson,
      duration: duration ?? this.duration,
      intensity: intensity ?? this.intensity,
      medications: medications ?? this.medications,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      resultJson: resultJson ?? this.resultJson,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (patientName.present) {
      map['patient_name'] = Variable<String>(patientName.value);
    }
    if (patientAge.present) {
      map['patient_age'] = Variable<int>(patientAge.value);
    }
    if (patientSex.present) {
      map['patient_sex'] = Variable<String>(patientSex.value);
    }
    if (patientWeight.present) {
      map['patient_weight'] = Variable<double>(patientWeight.value);
    }
    if (patientHeight.present) {
      map['patient_height'] = Variable<double>(patientHeight.value);
    }
    if (symptomsText.present) {
      map['symptoms_text'] = Variable<String>(symptomsText.value);
    }
    if (symptomsChipsJson.present) {
      map['symptoms_chips_json'] = Variable<String>(symptomsChipsJson.value);
    }
    if (duration.present) {
      map['duration'] = Variable<String>(duration.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<int>(intensity.value);
    }
    if (medications.present) {
      map['medications'] = Variable<String>(medications.value);
    }
    if (allergies.present) {
      map['allergies'] = Variable<String>(allergies.value);
    }
    if (chronicConditions.present) {
      map['chronic_conditions'] = Variable<String>(chronicConditions.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (urgencyLevel.present) {
      map['urgency_level'] = Variable<String>(urgencyLevel.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsultationsTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('patientName: $patientName, ')
          ..write('patientAge: $patientAge, ')
          ..write('patientSex: $patientSex, ')
          ..write('patientWeight: $patientWeight, ')
          ..write('patientHeight: $patientHeight, ')
          ..write('symptomsText: $symptomsText, ')
          ..write('symptomsChipsJson: $symptomsChipsJson, ')
          ..write('duration: $duration, ')
          ..write('intensity: $intensity, ')
          ..write('medications: $medications, ')
          ..write('allergies: $allergies, ')
          ..write('chronicConditions: $chronicConditions, ')
          ..write('resultJson: $resultJson, ')
          ..write('urgencyLevel: $urgencyLevel')
          ..write(')'))
        .toString();
  }
}

class $HealthTrackerTableTable extends HealthTrackerTable
    with TableInfo<$HealthTrackerTableTable, HealthTrackerTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthTrackerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _moodScoreMeta =
      const VerificationMeta('moodScore');
  @override
  late final GeneratedColumn<int> moodScore = GeneratedColumn<int>(
      'mood_score', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _waterGlassesMeta =
      const VerificationMeta('waterGlasses');
  @override
  late final GeneratedColumn<int> waterGlasses = GeneratedColumn<int>(
      'water_glasses', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sleepHoursMeta =
      const VerificationMeta('sleepHours');
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
      'sleep_hours', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _stressLevelMeta =
      const VerificationMeta('stressLevel');
  @override
  late final GeneratedColumn<int> stressLevel = GeneratedColumn<int>(
      'stress_level', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _activityMinutesMeta =
      const VerificationMeta('activityMinutes');
  @override
  late final GeneratedColumn<int> activityMinutes = GeneratedColumn<int>(
      'activity_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        date,
        moodScore,
        waterGlasses,
        sleepHours,
        stressLevel,
        activityMinutes,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_tracker_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<HealthTrackerTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mood_score')) {
      context.handle(_moodScoreMeta,
          moodScore.isAcceptableOrUnknown(data['mood_score']!, _moodScoreMeta));
    } else if (isInserting) {
      context.missing(_moodScoreMeta);
    }
    if (data.containsKey('water_glasses')) {
      context.handle(
          _waterGlassesMeta,
          waterGlasses.isAcceptableOrUnknown(
              data['water_glasses']!, _waterGlassesMeta));
    } else if (isInserting) {
      context.missing(_waterGlassesMeta);
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
          _sleepHoursMeta,
          sleepHours.isAcceptableOrUnknown(
              data['sleep_hours']!, _sleepHoursMeta));
    } else if (isInserting) {
      context.missing(_sleepHoursMeta);
    }
    if (data.containsKey('stress_level')) {
      context.handle(
          _stressLevelMeta,
          stressLevel.isAcceptableOrUnknown(
              data['stress_level']!, _stressLevelMeta));
    } else if (isInserting) {
      context.missing(_stressLevelMeta);
    }
    if (data.containsKey('activity_minutes')) {
      context.handle(
          _activityMinutesMeta,
          activityMinutes.isAcceptableOrUnknown(
              data['activity_minutes']!, _activityMinutesMeta));
    } else if (isInserting) {
      context.missing(_activityMinutesMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthTrackerTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthTrackerTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      moodScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mood_score'])!,
      waterGlasses: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}water_glasses'])!,
      sleepHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sleep_hours'])!,
      stressLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stress_level'])!,
      activityMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}activity_minutes'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $HealthTrackerTableTable createAlias(String alias) {
    return $HealthTrackerTableTable(attachedDatabase, alias);
  }
}

class HealthTrackerTableData extends DataClass
    implements Insertable<HealthTrackerTableData> {
  final int id;
  final String userId;
  final String date;
  final int moodScore;
  final int waterGlasses;
  final double sleepHours;
  final int stressLevel;
  final int activityMinutes;
  final String? notes;
  const HealthTrackerTableData(
      {required this.id,
      required this.userId,
      required this.date,
      required this.moodScore,
      required this.waterGlasses,
      required this.sleepHours,
      required this.stressLevel,
      required this.activityMinutes,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['date'] = Variable<String>(date);
    map['mood_score'] = Variable<int>(moodScore);
    map['water_glasses'] = Variable<int>(waterGlasses);
    map['sleep_hours'] = Variable<double>(sleepHours);
    map['stress_level'] = Variable<int>(stressLevel);
    map['activity_minutes'] = Variable<int>(activityMinutes);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  HealthTrackerTableCompanion toCompanion(bool nullToAbsent) {
    return HealthTrackerTableCompanion(
      id: Value(id),
      userId: Value(userId),
      date: Value(date),
      moodScore: Value(moodScore),
      waterGlasses: Value(waterGlasses),
      sleepHours: Value(sleepHours),
      stressLevel: Value(stressLevel),
      activityMinutes: Value(activityMinutes),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory HealthTrackerTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthTrackerTableData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      date: serializer.fromJson<String>(json['date']),
      moodScore: serializer.fromJson<int>(json['moodScore']),
      waterGlasses: serializer.fromJson<int>(json['waterGlasses']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      stressLevel: serializer.fromJson<int>(json['stressLevel']),
      activityMinutes: serializer.fromJson<int>(json['activityMinutes']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'date': serializer.toJson<String>(date),
      'moodScore': serializer.toJson<int>(moodScore),
      'waterGlasses': serializer.toJson<int>(waterGlasses),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'stressLevel': serializer.toJson<int>(stressLevel),
      'activityMinutes': serializer.toJson<int>(activityMinutes),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  HealthTrackerTableData copyWith(
          {int? id,
          String? userId,
          String? date,
          int? moodScore,
          int? waterGlasses,
          double? sleepHours,
          int? stressLevel,
          int? activityMinutes,
          Value<String?> notes = const Value.absent()}) =>
      HealthTrackerTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        date: date ?? this.date,
        moodScore: moodScore ?? this.moodScore,
        waterGlasses: waterGlasses ?? this.waterGlasses,
        sleepHours: sleepHours ?? this.sleepHours,
        stressLevel: stressLevel ?? this.stressLevel,
        activityMinutes: activityMinutes ?? this.activityMinutes,
        notes: notes.present ? notes.value : this.notes,
      );
  HealthTrackerTableData copyWithCompanion(HealthTrackerTableCompanion data) {
    return HealthTrackerTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      date: data.date.present ? data.date.value : this.date,
      moodScore: data.moodScore.present ? data.moodScore.value : this.moodScore,
      waterGlasses: data.waterGlasses.present
          ? data.waterGlasses.value
          : this.waterGlasses,
      sleepHours:
          data.sleepHours.present ? data.sleepHours.value : this.sleepHours,
      stressLevel:
          data.stressLevel.present ? data.stressLevel.value : this.stressLevel,
      activityMinutes: data.activityMinutes.present
          ? data.activityMinutes.value
          : this.activityMinutes,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthTrackerTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('moodScore: $moodScore, ')
          ..write('waterGlasses: $waterGlasses, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('stressLevel: $stressLevel, ')
          ..write('activityMinutes: $activityMinutes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, date, moodScore, waterGlasses,
      sleepHours, stressLevel, activityMinutes, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthTrackerTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.date == this.date &&
          other.moodScore == this.moodScore &&
          other.waterGlasses == this.waterGlasses &&
          other.sleepHours == this.sleepHours &&
          other.stressLevel == this.stressLevel &&
          other.activityMinutes == this.activityMinutes &&
          other.notes == this.notes);
}

class HealthTrackerTableCompanion
    extends UpdateCompanion<HealthTrackerTableData> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> date;
  final Value<int> moodScore;
  final Value<int> waterGlasses;
  final Value<double> sleepHours;
  final Value<int> stressLevel;
  final Value<int> activityMinutes;
  final Value<String?> notes;
  const HealthTrackerTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.moodScore = const Value.absent(),
    this.waterGlasses = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.stressLevel = const Value.absent(),
    this.activityMinutes = const Value.absent(),
    this.notes = const Value.absent(),
  });
  HealthTrackerTableCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String date,
    required int moodScore,
    required int waterGlasses,
    required double sleepHours,
    required int stressLevel,
    required int activityMinutes,
    this.notes = const Value.absent(),
  })  : userId = Value(userId),
        date = Value(date),
        moodScore = Value(moodScore),
        waterGlasses = Value(waterGlasses),
        sleepHours = Value(sleepHours),
        stressLevel = Value(stressLevel),
        activityMinutes = Value(activityMinutes);
  static Insertable<HealthTrackerTableData> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? date,
    Expression<int>? moodScore,
    Expression<int>? waterGlasses,
    Expression<double>? sleepHours,
    Expression<int>? stressLevel,
    Expression<int>? activityMinutes,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (moodScore != null) 'mood_score': moodScore,
      if (waterGlasses != null) 'water_glasses': waterGlasses,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (stressLevel != null) 'stress_level': stressLevel,
      if (activityMinutes != null) 'activity_minutes': activityMinutes,
      if (notes != null) 'notes': notes,
    });
  }

  HealthTrackerTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<String>? date,
      Value<int>? moodScore,
      Value<int>? waterGlasses,
      Value<double>? sleepHours,
      Value<int>? stressLevel,
      Value<int>? activityMinutes,
      Value<String?>? notes}) {
    return HealthTrackerTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      moodScore: moodScore ?? this.moodScore,
      waterGlasses: waterGlasses ?? this.waterGlasses,
      sleepHours: sleepHours ?? this.sleepHours,
      stressLevel: stressLevel ?? this.stressLevel,
      activityMinutes: activityMinutes ?? this.activityMinutes,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (moodScore.present) {
      map['mood_score'] = Variable<int>(moodScore.value);
    }
    if (waterGlasses.present) {
      map['water_glasses'] = Variable<int>(waterGlasses.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (stressLevel.present) {
      map['stress_level'] = Variable<int>(stressLevel.value);
    }
    if (activityMinutes.present) {
      map['activity_minutes'] = Variable<int>(activityMinutes.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthTrackerTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('moodScore: $moodScore, ')
          ..write('waterGlasses: $waterGlasses, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('stressLevel: $stressLevel, ')
          ..write('activityMinutes: $activityMinutes, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTableTable extends ChatMessagesTable
    with TableInfo<$ChatMessagesTableTable, ChatMessagesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageTextMeta =
      const VerificationMeta('messageText');
  @override
  late final GeneratedColumn<String> messageText = GeneratedColumn<String>(
      'message_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, role, messageText, timestamp];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<ChatMessagesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('message_text')) {
      context.handle(
          _messageTextMeta,
          messageText.isAcceptableOrUnknown(
              data['message_text']!, _messageTextMeta));
    } else if (isInserting) {
      context.missing(_messageTextMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessagesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessagesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      messageText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_text'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
    );
  }

  @override
  $ChatMessagesTableTable createAlias(String alias) {
    return $ChatMessagesTableTable(attachedDatabase, alias);
  }
}

class ChatMessagesTableData extends DataClass
    implements Insertable<ChatMessagesTableData> {
  final int id;
  final String userId;
  final String role;
  final String messageText;
  final DateTime timestamp;
  const ChatMessagesTableData(
      {required this.id,
      required this.userId,
      required this.role,
      required this.messageText,
      required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['message_text'] = Variable<String>(messageText);
    map['timestamp'] = Variable<DateTime>(timestamp);
    return map;
  }

  ChatMessagesTableCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesTableCompanion(
      id: Value(id),
      userId: Value(userId),
      role: Value(role),
      messageText: Value(messageText),
      timestamp: Value(timestamp),
    );
  }

  factory ChatMessagesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessagesTableData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      messageText: serializer.fromJson<String>(json['messageText']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'messageText': serializer.toJson<String>(messageText),
      'timestamp': serializer.toJson<DateTime>(timestamp),
    };
  }

  ChatMessagesTableData copyWith(
          {int? id,
          String? userId,
          String? role,
          String? messageText,
          DateTime? timestamp}) =>
      ChatMessagesTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        messageText: messageText ?? this.messageText,
        timestamp: timestamp ?? this.timestamp,
      );
  ChatMessagesTableData copyWithCompanion(ChatMessagesTableCompanion data) {
    return ChatMessagesTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      messageText:
          data.messageText.present ? data.messageText.value : this.messageText,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('messageText: $messageText, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, role, messageText, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessagesTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.messageText == this.messageText &&
          other.timestamp == this.timestamp);
}

class ChatMessagesTableCompanion
    extends UpdateCompanion<ChatMessagesTableData> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> role;
  final Value<String> messageText;
  final Value<DateTime> timestamp;
  const ChatMessagesTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.messageText = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  ChatMessagesTableCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String role,
    required String messageText,
    required DateTime timestamp,
  })  : userId = Value(userId),
        role = Value(role),
        messageText = Value(messageText),
        timestamp = Value(timestamp);
  static Insertable<ChatMessagesTableData> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<String>? messageText,
    Expression<DateTime>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (messageText != null) 'message_text': messageText,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  ChatMessagesTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<String>? role,
      Value<String>? messageText,
      Value<DateTime>? timestamp}) {
    return ChatMessagesTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      messageText: messageText ?? this.messageText,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (messageText.present) {
      map['message_text'] = Variable<String>(messageText.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('messageText: $messageText, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ConsultationsTableTable consultationsTable =
      $ConsultationsTableTable(this);
  late final $HealthTrackerTableTable healthTrackerTable =
      $HealthTrackerTableTable(this);
  late final $ChatMessagesTableTable chatMessagesTable =
      $ChatMessagesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [consultationsTable, healthTrackerTable, chatMessagesTable];
}

typedef $$ConsultationsTableTableCreateCompanionBuilder
    = ConsultationsTableCompanion Function({
  Value<int> id,
  required String userId,
  required String createdAt,
  required String patientName,
  required int patientAge,
  required String patientSex,
  Value<double?> patientWeight,
  Value<double?> patientHeight,
  required String symptomsText,
  required String symptomsChipsJson,
  Value<String?> duration,
  Value<int?> intensity,
  Value<String?> medications,
  Value<String?> allergies,
  Value<String?> chronicConditions,
  required String resultJson,
  required String urgencyLevel,
});
typedef $$ConsultationsTableTableUpdateCompanionBuilder
    = ConsultationsTableCompanion Function({
  Value<int> id,
  Value<String> userId,
  Value<String> createdAt,
  Value<String> patientName,
  Value<int> patientAge,
  Value<String> patientSex,
  Value<double?> patientWeight,
  Value<double?> patientHeight,
  Value<String> symptomsText,
  Value<String> symptomsChipsJson,
  Value<String?> duration,
  Value<int?> intensity,
  Value<String?> medications,
  Value<String?> allergies,
  Value<String?> chronicConditions,
  Value<String> resultJson,
  Value<String> urgencyLevel,
});

class $$ConsultationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ConsultationsTableTable> {
  $$ConsultationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get patientName => $composableBuilder(
      column: $table.patientName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get patientAge => $composableBuilder(
      column: $table.patientAge, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get patientSex => $composableBuilder(
      column: $table.patientSex, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get patientWeight => $composableBuilder(
      column: $table.patientWeight, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get patientHeight => $composableBuilder(
      column: $table.patientHeight, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symptomsText => $composableBuilder(
      column: $table.symptomsText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symptomsChipsJson => $composableBuilder(
      column: $table.symptomsChipsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intensity => $composableBuilder(
      column: $table.intensity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get medications => $composableBuilder(
      column: $table.medications, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get allergies => $composableBuilder(
      column: $table.allergies, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chronicConditions => $composableBuilder(
      column: $table.chronicConditions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get urgencyLevel => $composableBuilder(
      column: $table.urgencyLevel, builder: (column) => ColumnFilters(column));
}

class $$ConsultationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsultationsTableTable> {
  $$ConsultationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get patientName => $composableBuilder(
      column: $table.patientName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get patientAge => $composableBuilder(
      column: $table.patientAge, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get patientSex => $composableBuilder(
      column: $table.patientSex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get patientWeight => $composableBuilder(
      column: $table.patientWeight,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get patientHeight => $composableBuilder(
      column: $table.patientHeight,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symptomsText => $composableBuilder(
      column: $table.symptomsText,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symptomsChipsJson => $composableBuilder(
      column: $table.symptomsChipsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intensity => $composableBuilder(
      column: $table.intensity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get medications => $composableBuilder(
      column: $table.medications, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get allergies => $composableBuilder(
      column: $table.allergies, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chronicConditions => $composableBuilder(
      column: $table.chronicConditions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get urgencyLevel => $composableBuilder(
      column: $table.urgencyLevel,
      builder: (column) => ColumnOrderings(column));
}

class $$ConsultationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsultationsTableTable> {
  $$ConsultationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get patientName => $composableBuilder(
      column: $table.patientName, builder: (column) => column);

  GeneratedColumn<int> get patientAge => $composableBuilder(
      column: $table.patientAge, builder: (column) => column);

  GeneratedColumn<String> get patientSex => $composableBuilder(
      column: $table.patientSex, builder: (column) => column);

  GeneratedColumn<double> get patientWeight => $composableBuilder(
      column: $table.patientWeight, builder: (column) => column);

  GeneratedColumn<double> get patientHeight => $composableBuilder(
      column: $table.patientHeight, builder: (column) => column);

  GeneratedColumn<String> get symptomsText => $composableBuilder(
      column: $table.symptomsText, builder: (column) => column);

  GeneratedColumn<String> get symptomsChipsJson => $composableBuilder(
      column: $table.symptomsChipsJson, builder: (column) => column);

  GeneratedColumn<String> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<int> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<String> get medications => $composableBuilder(
      column: $table.medications, builder: (column) => column);

  GeneratedColumn<String> get allergies =>
      $composableBuilder(column: $table.allergies, builder: (column) => column);

  GeneratedColumn<String> get chronicConditions => $composableBuilder(
      column: $table.chronicConditions, builder: (column) => column);

  GeneratedColumn<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => column);

  GeneratedColumn<String> get urgencyLevel => $composableBuilder(
      column: $table.urgencyLevel, builder: (column) => column);
}

class $$ConsultationsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ConsultationsTableTable,
    ConsultationsTableData,
    $$ConsultationsTableTableFilterComposer,
    $$ConsultationsTableTableOrderingComposer,
    $$ConsultationsTableTableAnnotationComposer,
    $$ConsultationsTableTableCreateCompanionBuilder,
    $$ConsultationsTableTableUpdateCompanionBuilder,
    (
      ConsultationsTableData,
      BaseReferences<_$AppDatabase, $ConsultationsTableTable,
          ConsultationsTableData>
    ),
    ConsultationsTableData,
    PrefetchHooks Function()> {
  $$ConsultationsTableTableTableManager(
      _$AppDatabase db, $ConsultationsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsultationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsultationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsultationsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> patientName = const Value.absent(),
            Value<int> patientAge = const Value.absent(),
            Value<String> patientSex = const Value.absent(),
            Value<double?> patientWeight = const Value.absent(),
            Value<double?> patientHeight = const Value.absent(),
            Value<String> symptomsText = const Value.absent(),
            Value<String> symptomsChipsJson = const Value.absent(),
            Value<String?> duration = const Value.absent(),
            Value<int?> intensity = const Value.absent(),
            Value<String?> medications = const Value.absent(),
            Value<String?> allergies = const Value.absent(),
            Value<String?> chronicConditions = const Value.absent(),
            Value<String> resultJson = const Value.absent(),
            Value<String> urgencyLevel = const Value.absent(),
          }) =>
              ConsultationsTableCompanion(
            id: id,
            userId: userId,
            createdAt: createdAt,
            patientName: patientName,
            patientAge: patientAge,
            patientSex: patientSex,
            patientWeight: patientWeight,
            patientHeight: patientHeight,
            symptomsText: symptomsText,
            symptomsChipsJson: symptomsChipsJson,
            duration: duration,
            intensity: intensity,
            medications: medications,
            allergies: allergies,
            chronicConditions: chronicConditions,
            resultJson: resultJson,
            urgencyLevel: urgencyLevel,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required String createdAt,
            required String patientName,
            required int patientAge,
            required String patientSex,
            Value<double?> patientWeight = const Value.absent(),
            Value<double?> patientHeight = const Value.absent(),
            required String symptomsText,
            required String symptomsChipsJson,
            Value<String?> duration = const Value.absent(),
            Value<int?> intensity = const Value.absent(),
            Value<String?> medications = const Value.absent(),
            Value<String?> allergies = const Value.absent(),
            Value<String?> chronicConditions = const Value.absent(),
            required String resultJson,
            required String urgencyLevel,
          }) =>
              ConsultationsTableCompanion.insert(
            id: id,
            userId: userId,
            createdAt: createdAt,
            patientName: patientName,
            patientAge: patientAge,
            patientSex: patientSex,
            patientWeight: patientWeight,
            patientHeight: patientHeight,
            symptomsText: symptomsText,
            symptomsChipsJson: symptomsChipsJson,
            duration: duration,
            intensity: intensity,
            medications: medications,
            allergies: allergies,
            chronicConditions: chronicConditions,
            resultJson: resultJson,
            urgencyLevel: urgencyLevel,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ConsultationsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ConsultationsTableTable,
    ConsultationsTableData,
    $$ConsultationsTableTableFilterComposer,
    $$ConsultationsTableTableOrderingComposer,
    $$ConsultationsTableTableAnnotationComposer,
    $$ConsultationsTableTableCreateCompanionBuilder,
    $$ConsultationsTableTableUpdateCompanionBuilder,
    (
      ConsultationsTableData,
      BaseReferences<_$AppDatabase, $ConsultationsTableTable,
          ConsultationsTableData>
    ),
    ConsultationsTableData,
    PrefetchHooks Function()>;
typedef $$HealthTrackerTableTableCreateCompanionBuilder
    = HealthTrackerTableCompanion Function({
  Value<int> id,
  required String userId,
  required String date,
  required int moodScore,
  required int waterGlasses,
  required double sleepHours,
  required int stressLevel,
  required int activityMinutes,
  Value<String?> notes,
});
typedef $$HealthTrackerTableTableUpdateCompanionBuilder
    = HealthTrackerTableCompanion Function({
  Value<int> id,
  Value<String> userId,
  Value<String> date,
  Value<int> moodScore,
  Value<int> waterGlasses,
  Value<double> sleepHours,
  Value<int> stressLevel,
  Value<int> activityMinutes,
  Value<String?> notes,
});

class $$HealthTrackerTableTableFilterComposer
    extends Composer<_$AppDatabase, $HealthTrackerTableTable> {
  $$HealthTrackerTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get moodScore => $composableBuilder(
      column: $table.moodScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get waterGlasses => $composableBuilder(
      column: $table.waterGlasses, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stressLevel => $composableBuilder(
      column: $table.stressLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activityMinutes => $composableBuilder(
      column: $table.activityMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$HealthTrackerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthTrackerTableTable> {
  $$HealthTrackerTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get moodScore => $composableBuilder(
      column: $table.moodScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get waterGlasses => $composableBuilder(
      column: $table.waterGlasses,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stressLevel => $composableBuilder(
      column: $table.stressLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activityMinutes => $composableBuilder(
      column: $table.activityMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$HealthTrackerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthTrackerTableTable> {
  $$HealthTrackerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get moodScore =>
      $composableBuilder(column: $table.moodScore, builder: (column) => column);

  GeneratedColumn<int> get waterGlasses => $composableBuilder(
      column: $table.waterGlasses, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => column);

  GeneratedColumn<int> get stressLevel => $composableBuilder(
      column: $table.stressLevel, builder: (column) => column);

  GeneratedColumn<int> get activityMinutes => $composableBuilder(
      column: $table.activityMinutes, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$HealthTrackerTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HealthTrackerTableTable,
    HealthTrackerTableData,
    $$HealthTrackerTableTableFilterComposer,
    $$HealthTrackerTableTableOrderingComposer,
    $$HealthTrackerTableTableAnnotationComposer,
    $$HealthTrackerTableTableCreateCompanionBuilder,
    $$HealthTrackerTableTableUpdateCompanionBuilder,
    (
      HealthTrackerTableData,
      BaseReferences<_$AppDatabase, $HealthTrackerTableTable,
          HealthTrackerTableData>
    ),
    HealthTrackerTableData,
    PrefetchHooks Function()> {
  $$HealthTrackerTableTableTableManager(
      _$AppDatabase db, $HealthTrackerTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthTrackerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthTrackerTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthTrackerTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> moodScore = const Value.absent(),
            Value<int> waterGlasses = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int> stressLevel = const Value.absent(),
            Value<int> activityMinutes = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              HealthTrackerTableCompanion(
            id: id,
            userId: userId,
            date: date,
            moodScore: moodScore,
            waterGlasses: waterGlasses,
            sleepHours: sleepHours,
            stressLevel: stressLevel,
            activityMinutes: activityMinutes,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required String date,
            required int moodScore,
            required int waterGlasses,
            required double sleepHours,
            required int stressLevel,
            required int activityMinutes,
            Value<String?> notes = const Value.absent(),
          }) =>
              HealthTrackerTableCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            moodScore: moodScore,
            waterGlasses: waterGlasses,
            sleepHours: sleepHours,
            stressLevel: stressLevel,
            activityMinutes: activityMinutes,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HealthTrackerTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HealthTrackerTableTable,
    HealthTrackerTableData,
    $$HealthTrackerTableTableFilterComposer,
    $$HealthTrackerTableTableOrderingComposer,
    $$HealthTrackerTableTableAnnotationComposer,
    $$HealthTrackerTableTableCreateCompanionBuilder,
    $$HealthTrackerTableTableUpdateCompanionBuilder,
    (
      HealthTrackerTableData,
      BaseReferences<_$AppDatabase, $HealthTrackerTableTable,
          HealthTrackerTableData>
    ),
    HealthTrackerTableData,
    PrefetchHooks Function()>;
typedef $$ChatMessagesTableTableCreateCompanionBuilder
    = ChatMessagesTableCompanion Function({
  Value<int> id,
  required String userId,
  required String role,
  required String messageText,
  required DateTime timestamp,
});
typedef $$ChatMessagesTableTableUpdateCompanionBuilder
    = ChatMessagesTableCompanion Function({
  Value<int> id,
  Value<String> userId,
  Value<String> role,
  Value<String> messageText,
  Value<DateTime> timestamp,
});

class $$ChatMessagesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));
}

class $$ChatMessagesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));
}

class $$ChatMessagesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTableTable> {
  $$ChatMessagesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$ChatMessagesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChatMessagesTableTable,
    ChatMessagesTableData,
    $$ChatMessagesTableTableFilterComposer,
    $$ChatMessagesTableTableOrderingComposer,
    $$ChatMessagesTableTableAnnotationComposer,
    $$ChatMessagesTableTableCreateCompanionBuilder,
    $$ChatMessagesTableTableUpdateCompanionBuilder,
    (
      ChatMessagesTableData,
      BaseReferences<_$AppDatabase, $ChatMessagesTableTable,
          ChatMessagesTableData>
    ),
    ChatMessagesTableData,
    PrefetchHooks Function()> {
  $$ChatMessagesTableTableTableManager(
      _$AppDatabase db, $ChatMessagesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> messageText = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
          }) =>
              ChatMessagesTableCompanion(
            id: id,
            userId: userId,
            role: role,
            messageText: messageText,
            timestamp: timestamp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required String role,
            required String messageText,
            required DateTime timestamp,
          }) =>
              ChatMessagesTableCompanion.insert(
            id: id,
            userId: userId,
            role: role,
            messageText: messageText,
            timestamp: timestamp,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChatMessagesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChatMessagesTableTable,
    ChatMessagesTableData,
    $$ChatMessagesTableTableFilterComposer,
    $$ChatMessagesTableTableOrderingComposer,
    $$ChatMessagesTableTableAnnotationComposer,
    $$ChatMessagesTableTableCreateCompanionBuilder,
    $$ChatMessagesTableTableUpdateCompanionBuilder,
    (
      ChatMessagesTableData,
      BaseReferences<_$AppDatabase, $ChatMessagesTableTable,
          ChatMessagesTableData>
    ),
    ChatMessagesTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ConsultationsTableTableTableManager get consultationsTable =>
      $$ConsultationsTableTableTableManager(_db, _db.consultationsTable);
  $$HealthTrackerTableTableTableManager get healthTrackerTable =>
      $$HealthTrackerTableTableTableManager(_db, _db.healthTrackerTable);
  $$ChatMessagesTableTableTableManager get chatMessagesTable =>
      $$ChatMessagesTableTableTableManager(_db, _db.chatMessagesTable);
}
