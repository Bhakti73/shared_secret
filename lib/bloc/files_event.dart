part of 'files_bloc.dart';

abstract class FilesEvent extends Equatable {
  const FilesEvent();
  @override
  List<Object?> get props => [];
}

class LoadFiles extends FilesEvent {}

class SearchFiles extends FilesEvent {
  final String query;
  const SearchFiles(this.query);
  @override
  List<Object?> get props => [query];
}

class FilterFiles extends FilesEvent {
  final String filter;
  const FilterFiles(this.filter);
  @override
  List<Object?> get props => [filter];
}
