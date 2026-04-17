part of 'view_secret_bloc.dart';

enum ViewSecretStatus { initial, loading, loaded, error }
enum ShardStatus { waiting, detected, verified, failed }

class ViewSecretState extends Equatable {
  final ViewSecretStatus status;
  final List<SecretFile> files;
  final ShardStatus shardBStatus;
  final bool isScanning;
  final Uint8List? decryptedData;
  final String? error;

  const ViewSecretState({
    this.status = ViewSecretStatus.initial,
    this.files = const [],
    this.shardBStatus = ShardStatus.waiting,
    this.isScanning = false,
    this.decryptedData,
    this.error,
  });

  bool get canDecrypt => shardBStatus == ShardStatus.verified;

  ViewSecretState copyWith({
    ViewSecretStatus? status,
    List<SecretFile>? files,
    ShardStatus? shardBStatus,
    bool? isScanning,
    Uint8List? decryptedData,
    String? error,
  }) => ViewSecretState(
    status: status ?? this.status,
    files: files ?? this.files,
    shardBStatus: shardBStatus ?? this.shardBStatus,
    isScanning: isScanning ?? this.isScanning,
    decryptedData: decryptedData ?? this.decryptedData,
    error: error,
  );

  @override
  List<Object?> get props => [status, files, shardBStatus, isScanning, decryptedData, error];
}
