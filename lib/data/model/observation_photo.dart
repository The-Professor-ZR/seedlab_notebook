import '../../core/constants/enums.dart';

class ObservationPhoto {
  const ObservationPhoto({
    required this.id,
    required this.localPath,
    this.remoteUrl,
    this.status = PhotoBackupStatus.onPhone,
  });

  final String id;
  final String localPath;
  final String? remoteUrl;
  final PhotoBackupStatus status;

  factory ObservationPhoto.fromMap(Map<String, dynamic> map) {
    return ObservationPhoto(
      id: (map['id'] as String?) ?? '',
      localPath: (map['localPath'] as String?) ?? '',
      remoteUrl: map['remoteUrl'] as String?,
      status: PhotoBackupStatus.fromName(map['status'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'localPath': localPath,
      'remoteUrl': remoteUrl,
      'status': status.name,
    };
  }

  ObservationPhoto copyWith({
    String? localPath,
    String? remoteUrl,
    PhotoBackupStatus? status,
  }) {
    return ObservationPhoto(
      id: id,
      localPath: localPath ?? this.localPath,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ObservationPhoto &&
              other.id == id &&
              other.localPath == localPath &&
              other.remoteUrl == remoteUrl &&
              other.status == status;

  @override
  int get hashCode => Object.hash(id, localPath, remoteUrl, status);
}

class PhotoCounts {
  const PhotoCounts({
    this.onPhone = 0,
    this.backedUp = 0,
    this.waiting = 0,
  });

  final int onPhone;
  final int backedUp;
  final int waiting;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is PhotoCounts &&
              other.onPhone == onPhone &&
              other.backedUp == backedUp &&
              other.waiting == waiting;

  @override
  int get hashCode => Object.hash(onPhone, backedUp, waiting);
}