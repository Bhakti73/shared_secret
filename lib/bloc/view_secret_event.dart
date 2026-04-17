part of 'view_secret_bloc.dart';

abstract class ViewSecretEvent extends Equatable {
  const ViewSecretEvent();
  @override
  List<Object?> get props => [];
}

class LoadViewSecret extends ViewSecretEvent {}

class StartProximityScan extends ViewSecretEvent {}

class UpdateShardBStatus extends ViewSecretEvent {
  final ShardStatus status;
  const UpdateShardBStatus(this.status);
  @override
  List<Object?> get props => [status];
}

class WipeSessionData extends ViewSecretEvent {}

class SimulateUnlock extends ViewSecretEvent {}
