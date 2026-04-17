part of 'home_bloc.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<SecretFile> files;
  final String deviceName;
  final String deviceId;
  final String? error;

  const HomeState({
    this.status = HomeStatus.initial,
    this.files = const [],
    this.deviceName = '',
    this.deviceId = '',
    this.error,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<SecretFile>? files,
    String? deviceName,
    String? deviceId,
    String? error,
  }) => HomeState(
    status: status ?? this.status,
    files: files ?? this.files,
    deviceName: deviceName ?? this.deviceName,
    deviceId: deviceId ?? this.deviceId,
    error: error,
  );

  @override
  List<Object?> get props => [status, files, deviceName, deviceId, error];

  int get shardedCount => files.where((f) => f.status == FileStatus.sharded).length;
  int get linkedCount => files.where((f) => f.status == FileStatus.linked).length;
}
