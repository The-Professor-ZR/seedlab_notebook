import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/enums.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.tempUnit = TempUnit.celsius,
    this.photoBackupEnabled = false,
    required this.createdAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final TempUnit tempUnit;
  final bool photoBackupEnabled;
  final DateTime createdAt;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      displayName: (map['displayName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      tempUnit: TempUnit.fromName(map['tempUnit'] as String?),
      photoBackupEnabled: (map['photoBackupEnabled'] as bool?) ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'tempUnit': tempUnit.name,
      'photoBackupEnabled': photoBackupEnabled,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppUser copyWith({
    String? displayName,
    TempUnit? tempUnit,
    bool? photoBackupEnabled,
  }) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      tempUnit: tempUnit ?? this.tempUnit,
      photoBackupEnabled: photoBackupEnabled ?? this.photoBackupEnabled,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AppUser &&
              other.uid == uid &&
              other.displayName == displayName &&
              other.email == email &&
              other.tempUnit == tempUnit &&
              other.photoBackupEnabled == photoBackupEnabled &&
              other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    uid,
    displayName,
    email,
    tempUnit,
    photoBackupEnabled,
    createdAt,
  );
}