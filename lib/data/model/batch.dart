import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/date_utils.dart';

class Batch {
  const Batch({
    required this.id,
    required this.species,
    this.speciesKey,
    this.verified = false,
    this.variety = '',
    this.source = '',
    required this.acquiredType,
    required this.acquiredDate,
    required this.storageCondition,
    this.storageNotes = '',
    this.quantityOnHand,
    this.experimentCount = 0,
    this.archived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String species;
  final int? speciesKey;
  final bool verified;
  final String variety;
  final String source;
  final AcquiredType acquiredType;
  final DateTime acquiredDate;
  final StorageCondition storageCondition;
  final String storageNotes;
  final int? quantityOnHand;
  final int experimentCount;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayName => variety.isEmpty ? species : '$species · $variety';

  bool get hasStock => quantityOnHand != null;

  factory Batch.fromMap(String id, Map<String, dynamic> map) {
    final now = DateTime.now();
    return Batch(
      id: id,
      species: (map['species'] as String?) ?? '',
      speciesKey: (map['speciesKey'] as num?)?.toInt(),
      verified: (map['verified'] as bool?) ?? false,
      variety: (map['variety'] as String?) ?? '',
      source: (map['source'] as String?) ?? '',
      acquiredType: AcquiredType.fromName(map['acquiredType'] as String?),
      acquiredDate:
      AppDateUtils.fromKey(map['acquiredDate'] as String?) ?? now,
      storageCondition:
      StorageCondition.tryParse(map['storageCondition'] as String?) ??
          StorageCondition.other,
      storageNotes: (map['storageNotes'] as String?) ?? '',
      quantityOnHand: (map['quantityOnHand'] as num?)?.toInt(),
      experimentCount: (map['experimentCount'] as num?)?.toInt() ?? 0,
      archived: (map['archived'] as bool?) ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? now,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? now,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ...toUpdateMap(),
      'experimentCount': experimentCount,
      'archived': archived,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'species': species,
      'speciesKey': speciesKey,
      'verified': verified,
      'variety': variety,
      'source': source,
      'acquiredType': acquiredType.name,
      'acquiredDate': AppDateUtils.toKey(acquiredDate),
      'storageCondition': storageCondition.name,
      'storageNotes': storageNotes,
      'quantityOnHand': quantityOnHand,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Batch copyWith({
    String? id,
    String? species,
    int? speciesKey,
    bool clearSpeciesKey = false,
    bool? verified,
    String? variety,
    String? source,
    AcquiredType? acquiredType,
    DateTime? acquiredDate,
    StorageCondition? storageCondition,
    String? storageNotes,
    int? quantityOnHand,
    bool clearQuantity = false,
    int? experimentCount,
    bool? archived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Batch(
      id: id ?? this.id,
      species: species ?? this.species,
      speciesKey: clearSpeciesKey ? null : (speciesKey ?? this.speciesKey),
      verified: verified ?? this.verified,
      variety: variety ?? this.variety,
      source: source ?? this.source,
      acquiredType: acquiredType ?? this.acquiredType,
      acquiredDate: acquiredDate ?? this.acquiredDate,
      storageCondition: storageCondition ?? this.storageCondition,
      storageNotes: storageNotes ?? this.storageNotes,
      quantityOnHand:
      clearQuantity ? null : (quantityOnHand ?? this.quantityOnHand),
      experimentCount: experimentCount ?? this.experimentCount,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Batch &&
              other.id == id &&
              other.species == species &&
              other.speciesKey == speciesKey &&
              other.verified == verified &&
              other.variety == variety &&
              other.source == source &&
              other.acquiredType == acquiredType &&
              other.acquiredDate == acquiredDate &&
              other.storageCondition == storageCondition &&
              other.storageNotes == storageNotes &&
              other.quantityOnHand == quantityOnHand &&
              other.experimentCount == experimentCount &&
              other.archived == archived &&
              other.createdAt == createdAt &&
              other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    species,
    speciesKey,
    verified,
    variety,
    source,
    acquiredType,
    acquiredDate,
    storageCondition,
    storageNotes,
    quantityOnHand,
    experimentCount,
    archived,
    createdAt,
    updatedAt,
  );
}