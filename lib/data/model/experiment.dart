import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/calculations/germination_calculator.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/date_utils.dart';

class Experiment {
  const Experiment({
    required this.id,
    required this.batchId,
    required this.species,
    this.variety = '',
    required this.storageCondition,
    required this.acquiredType,
    required this.acquiredDate,
    required this.sampleSize,
    required this.medium,
    required this.temperatureC,
    required this.startDate,
    this.status = ExperimentStatus.running,
    this.totalGerminated = 0,
    this.totalFailed = 0,
    this.germinationPercent = 0.0,
    this.meanGerminationDays,
    this.lastObservationDate,
    this.endDate,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String batchId;
  final String species;
  final String variety;
  final StorageCondition storageCondition;
  final AcquiredType acquiredType;
  final DateTime acquiredDate;
  final int sampleSize;
  final Medium medium;
  final double temperatureC;
  final DateTime startDate;
  final ExperimentStatus status;
  final int totalGerminated;
  final int totalFailed;
  final double germinationPercent;
  final double? meanGerminationDays;
  final DateTime? lastObservationDate;
  final DateTime? endDate;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayName => variety.isEmpty ? species : '$species · $variety';

  bool get isRunning => status == ExperimentStatus.running;

  bool get setupLocked => lastObservationDate != null;

  int get seedsLeft => GerminationCalculator.seedsLeft(
    sampleSize: sampleSize,
    totalGerminated: totalGerminated,
    totalFailed: totalFailed,
  );

  int daysPassed({DateTime? asOf}) {
    final end = endDate ?? asOf ?? DateTime.now();
    final days = GerminationCalculator.dayNumber(startDate, end);
    return days < 0 ? 0 : days;
  }

  factory Experiment.fromMap(String id, Map<String, dynamic> map) {
    final now = DateTime.now();
    return Experiment(
      id: id,
      batchId: (map['batchId'] as String?) ?? '',
      species: (map['species'] as String?) ?? '',
      variety: (map['variety'] as String?) ?? '',
      storageCondition:
      StorageCondition.tryParse(map['storageCondition'] as String?) ??
          StorageCondition.other,
      acquiredType: AcquiredType.fromName(map['acquiredType'] as String?),
      acquiredDate:
      AppDateUtils.fromKey(map['acquiredDate'] as String?) ?? now,
      sampleSize: (map['sampleSize'] as num?)?.toInt() ?? 0,
      medium: Medium.fromName(map['medium'] as String?),
      temperatureC: (map['temperatureC'] as num?)?.toDouble() ?? 0,
      startDate: AppDateUtils.fromKey(map['startDate'] as String?) ?? now,
      status: ExperimentStatus.fromName(map['status'] as String?),
      totalGerminated: (map['totalGerminated'] as num?)?.toInt() ?? 0,
      totalFailed: (map['totalFailed'] as num?)?.toInt() ?? 0,
      germinationPercent:
      (map['germinationPercent'] as num?)?.toDouble() ?? 0.0,
      meanGerminationDays: (map['meanGerminationDays'] as num?)?.toDouble(),
      lastObservationDate:
      AppDateUtils.fromKey(map['lastObservationDate'] as String?),
      endDate: AppDateUtils.fromKey(map['endDate'] as String?),
      notes: (map['notes'] as String?) ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? now,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? now,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'batchId': batchId,
      'species': species,
      'variety': variety,
      'storageCondition': storageCondition.name,
      'acquiredType': acquiredType.name,
      'acquiredDate': AppDateUtils.toKey(acquiredDate),
      'sampleSize': sampleSize,
      'medium': medium.name,
      'temperatureC': temperatureC,
      'startDate': AppDateUtils.toKey(startDate),
      'status': status.name,
      'totalGerminated': totalGerminated,
      'totalFailed': totalFailed,
      'germinationPercent': germinationPercent,
      'meanGerminationDays': meanGerminationDays,
      'lastObservationDate': lastObservationDate == null
          ? null
          : AppDateUtils.toKey(lastObservationDate!),
      'endDate': endDate == null ? null : AppDateUtils.toKey(endDate!),
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Experiment &&
              other.id == id &&
              other.batchId == batchId &&
              other.species == species &&
              other.variety == variety &&
              other.storageCondition == storageCondition &&
              other.acquiredType == acquiredType &&
              other.acquiredDate == acquiredDate &&
              other.sampleSize == sampleSize &&
              other.medium == medium &&
              other.temperatureC == temperatureC &&
              other.startDate == startDate &&
              other.status == status &&
              other.totalGerminated == totalGerminated &&
              other.totalFailed == totalFailed &&
              other.germinationPercent == germinationPercent &&
              other.meanGerminationDays == meanGerminationDays &&
              other.lastObservationDate == lastObservationDate &&
              other.endDate == endDate &&
              other.notes == notes &&
              other.createdAt == createdAt &&
              other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hashAll([
    id,
    batchId,
    species,
    variety,
    storageCondition,
    acquiredType,
    acquiredDate,
    sampleSize,
    medium,
    temperatureC,
    startDate,
    status,
    totalGerminated,
    totalFailed,
    germinationPercent,
    meanGerminationDays,
    lastObservationDate,
    endDate,
    notes,
    createdAt,
    updatedAt,
  ]);
}