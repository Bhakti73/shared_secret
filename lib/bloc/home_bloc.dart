import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/models.dart';
import '../services/services.dart';

part 'home_state.dart';
part 'home_event.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeState()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshHome>(_onRefreshHome);
    
    add(LoadHomeData());
  }

  Future<void> _onLoadHomeData(LoadHomeData event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final files = await DatabaseService.getFiles();
      final deviceName = 'Nightshade';
      final deviceId = await SecureStorageService.getOrCreateDeviceId();
      
      emit(state.copyWith(
        status: HomeStatus.loaded,
        files: files,
        deviceName: deviceName,
        deviceId: deviceId,
      ));
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.error, error: e.toString()));
    }
  }

  Future<void> _onRefreshHome(RefreshHome event, Emitter<HomeState> emit) async {
    add(LoadHomeData());
  }
}
