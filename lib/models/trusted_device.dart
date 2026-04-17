import 'package:equatable/equatable.dart';

enum DeviceStatus {
  inRange,
  outOfRange,
  detected,
}

class TrustedDevice extends Equatable {
  final String id;
  final String name;
  final String cryptoId;
  final DateTime linkedAt;
  final DeviceStatus status;
  final int? rssi;
  final String? distanceLabel;

  const TrustedDevice({
    required this.id,
    required this.name,
    required this.cryptoId,
    required this.linkedAt,
    this.status = DeviceStatus.outOfRange,
    this.rssi,
    this.distanceLabel,
  });

  TrustedDevice copyWith({
    String? id,
    String? name,
    String? cryptoId,
    DateTime? linkedAt,
    DeviceStatus? status,
    int? rssi,
    String? distanceLabel,
  }) =>
      TrustedDevice(
        id: id ?? this.id,
        name: name ?? this.name,
        cryptoId: cryptoId ?? this.cryptoId,
        linkedAt: linkedAt ?? this.linkedAt,
        status: status ?? this.status,
        rssi: rssi ?? this.rssi,
        distanceLabel: distanceLabel ?? this.distanceLabel,
      );

  @override
  List<Object?> get props => [id, name, cryptoId, linkedAt, status, rssi];

  String get shortCryptoId {
    if (cryptoId.length <= 16) return cryptoId;
    return '${cryptoId.substring(0, 8)}...${cryptoId.substring(cryptoId.length - 8)}';
  }

  static String getDistanceLabel(int? rssi) {
    if (rssi == null) return '—';
    if (rssi >= -60) return '~2m';
    if (rssi >= -75) return '~8m';
    return 'out of range';
  }
}
