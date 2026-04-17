import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/models.dart';
import '../services/services.dart';

part 'view_secret_state.dart';
part 'view_secret_event.dart';

class ViewSecretBloc extends Bloc<ViewSecretEvent, ViewSecretState> {
  ViewSecretBloc() : super(const ViewSecretState()) {
    on<LoadViewSecret>(_onLoadViewSecret);
    on<StartProximityScan>(_onStartProximityScan);
    on<UpdateShardBStatus>(_onUpdateShardBStatus);
    on<WipeSessionData>(_onWipeSessionData);
    on<SimulateUnlock>(_onSimulateUnlock);
  }

  Future<void> _onLoadViewSecret(LoadViewSecret event, Emitter<ViewSecretState> emit) async {
    emit(state.copyWith(status: ViewSecretStatus.loading));
    try {
      final files = await DatabaseService.getFiles();
      emit(state.copyWith(
        status: ViewSecretStatus.loaded,
        files: files,
      ));
    } catch (e) {
      emit(state.copyWith(status: ViewSecretStatus.error, error: e.toString()));
    }
  }

  Future<void> _onStartProximityScan(StartProximityScan event, Emitter<ViewSecretState> emit) async {
    emit(state.copyWith(isScanning: true));
  }

  void _onUpdateShardBStatus(UpdateShardBStatus event, Emitter<ViewSecretState> emit) {
    emit(state.copyWith(shardBStatus: event.status));
  }

  void _onWipeSessionData(WipeSessionData event, Emitter<ViewSecretState> emit) {
    emit(state.copyWith(
      shardBStatus: ShardStatus.waiting,
      decryptedData: null,
    ));
  }

  void _onSimulateUnlock(SimulateUnlock event, Emitter<ViewSecretState> emit) {
    emit(state.copyWith(shardBStatus: ShardStatus.verified));
  }
}
