import 'package:equatable/equatable.dart';

enum FileStatus {
  sharded,
  linked,
  local,
}

enum FileType {
  image,
  document,
  video,
  audio,
  encrypted,
  unknown,
}

class SecretFile extends Equatable {
  final String id;
  final String filename;
  final FileType type;
  final FileStatus status;
  final int sizeBytes;
  final DateTime createdAt;
  final String? partnerDeviceId;
  final String? partnerDeviceName;
  final String? shardALabel;
  final String? shardBLabel;

  const SecretFile({
    required this.id,
    required this.filename,
    required this.type,
    required this.status,
    required this.sizeBytes,
    required this.createdAt,
    this.partnerDeviceId,
    this.partnerDeviceName,
    this.shardALabel,
    this.shardBLabel,
  });

  SecretFile copyWith({
    String? id,
    String? filename,
    FileType? type,
    FileStatus? status,
    int? sizeBytes,
    DateTime? createdAt,
    String? partnerDeviceId,
    String? partnerDeviceName,
    String? shardALabel,
    String? shardBLabel,
  }) =>
      SecretFile(
        id: id ?? this.id,
        filename: filename ?? this.filename,
        type: type ?? this.type,
        status: status ?? this.status,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        createdAt: createdAt ?? this.createdAt,
        partnerDeviceId: partnerDeviceId ?? this.partnerDeviceId,
        partnerDeviceName: partnerDeviceName ?? this.partnerDeviceName,
        shardALabel: shardALabel ?? this.shardALabel,
        shardBLabel: shardBLabel ?? this.shardBLabel,
      );

  @override
  List<Object?> get props => [id, filename, type, status, sizeBytes, createdAt, partnerDeviceId];

  String get typeLabel {
    switch (type) {
      case FileType.image: return 'IMG';
      case FileType.document: return 'DOC';
      case FileType.video: return 'VID';
      case FileType.audio: return 'AUD';
      case FileType.encrypted: return 'ENC';
      case FileType.unknown: return 'FILE';
    }
  }

  String get statusLabel {
    switch (status) {
      case FileStatus.sharded: return 'SHARDED';
      case FileStatus.linked: return 'LINKED';
      case FileStatus.local: return 'LOCAL';
    }
  }

  static FileType fromMimeType(String mimeType) {
    if (mimeType.startsWith('image/')) return FileType.image;
    if (mimeType.startsWith('video/')) return FileType.video;
    if (mimeType.startsWith('audio/')) return FileType.audio;
    if (mimeType.contains('pdf') || 
        mimeType.contains('document') || 
        mimeType.contains('text') ||
        mimeType.contains('msword')) return FileType.document;
    if (mimeType.contains('encrypted') || mimeType.contains('pgp')) return FileType.encrypted;
    return FileType.unknown;
  }
}
