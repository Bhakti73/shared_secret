part of 'files_bloc.dart';

enum FilesStatus { initial, loading, loaded, error }

class FilesState extends Equatable {
  final FilesStatus status;
  final List<SecretFile> files;
  final List<SecretFile> filteredFiles;
  final String filter;
  final String searchQuery;
  final String? error;

  const FilesState({
    this.status = FilesStatus.initial,
    this.files = const [],
    this.filteredFiles = const [],
    this.filter = 'all',
    this.searchQuery = '',
    this.error,
  });

  FilesState copyWith({
    FilesStatus? status,
    List<SecretFile>? files,
    List<SecretFile>? filteredFiles,
    String? filter,
    String? searchQuery,
    String? error,
  }) => FilesState(
    status: status ?? this.status,
    files: files ?? this.files,
    filteredFiles: filteredFiles ?? this.filteredFiles,
    filter: filter ?? this.filter,
    searchQuery: searchQuery ?? this.searchQuery,
    error: error,
  );

  @override
  List<Object?> get props => [status, files, filteredFiles, filter, searchQuery, error];
}
