import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../core/utils/date_utils.dart';
import 'observation_photo.dart';

class Observation {
  const Observation({
    required this.date,
    required this.newGerminated,
    required this.failed,
    this.note = '',
    this.photos = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final DateTime date;
  final int newGerminated;
  final int failed;
  final String note;
  final List<ObservationPhoto> photos;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get id => AppDateUtils.toKey(date);

  bool get hasPhotos => photos.isNotEmpty;

  factory Observation.fromMap(Map<String, dynamic> map) {
    final now = DateTime.now();
    final rawPhotos = (map['photos'] as List<dynamic>?) ?? const [];
    return Observation(
      date: AppDateUtils.fromKey(map['date'] as String?) ?? now,
      newGerminated: (map['newGerminated'] as num?)?.toInt() ?? 0,
      failed: (map['failed'] as num?)?.toInt() ?? 0,
      note: (map['note'] as String?) ?? '',
      photos: rawPhotos
          .map((e) =>
          ObservationPhoto.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? now,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? now,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': id,
      'newGerminated': newGerminated,
      'failed': failed,
      'note': note,
      'photos': photos.map((p) => p.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Observation copyWith({
    DateTime? date,
    int? newGerminated,
    int? failed,
    String? note,
    List<ObservationPhoto>? photos,
    DateTime? updatedAt,
  }) {
    return Observation(
      date: date ?? this.date,
      newGerminated: newGerminated ?? this.newGerminated,
      failed: failed ?? this.failed,
      note: note ?? this.note,
      photos: photos ?? this.photos,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Observation &&
              other.date == date &&
              other.newGerminated == newGerminated &&
              other.failed == failed &&
              other.note == note &&
              listEquals(other.photos, photos) &&
              other.createdAt == createdAt &&
              other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    date,
    newGerminated,
    failed,
    note,
    Object.hashAll(photos),
    createdAt,
    updatedAt,
  );
}