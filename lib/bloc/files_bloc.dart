import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/models.dart';
import '../services/services.dart';

part 'files_state.dart';
part 'files_event.dart';

class FilesBloc extends Bloc<FilesEvent, FilesState> {
  FilesBloc() : super(const FilesState()) {
    on<LoadFiles>(_onLoadFiles);
    on<SearchFiles>(_onSearchFiles);
    on<FilterFiles>(_onFilterFiles);
  }

  Future<void> _onLoadFiles(LoadFiles event, Emitter<FilesState> emit) async {
    emit(state.copyWith(status: FilesStatus.loading));
    try {
      final files = await DatabaseService.getFiles();
      emit(state.copyWith(
        status: FilesStatus.loaded,
        files: files,
        filteredFiles: files,
      ));
    } catch (e) {
      emit(state.copyWith(status: FilesStatus.error, error: e.toString()));
    }
  }

  void _onSearchFiles(SearchFiles event, Emitter<FilesState> emit) {
    final query = event.query.toLowerCase();
    final filtered = state.files.where((f) {
      return f.filename.toLowerCase().contains(query);
    }).toList();
    emit(state.copyWith(filteredFiles: filtered, searchQuery: query));
  }

  void _onFilterFiles(FilterFiles event, Emitter<FilesState> emit) {
    emit(state.copyWith(filter: event.filter));
    if (event.filter == 'all') {
      emit(state.copyWith(filteredFiles: state.files));
    } else {
      final filtered = state.files.where((f) {
        return f.status.toString().split('.').last.toLowerCase() == event.filter.toLowerCase();
      }).toList();
      emit(state.copyWith(filteredFiles: filtered));
    }
  }
}
