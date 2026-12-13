// ignore_for_file: class_size_warning — one search flow: query, suggestion, and result handlers

import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';

part 'tasks_search_bloc.freezed.dart';
part 'tasks_search_event_state.dart';

// Handlers run independently of each other, so an answer is dropped when a newer search has changed the state meanwhile.
class TasksSearchBloc extends Bloc<TasksSearchEvent, TasksSearchState> {
  TasksSearchBloc(this._taskRepository) : super(const TasksSearchState()) {
    on<_QueryChangedTasksSearchEvent>(
      _onQueryChanged,
      transformer: (events, mapper) =>
          restartable<_QueryChangedTasksSearchEvent>()(
            events.debounceTime(_typingPause),
            mapper,
          ),
    );
    on<_QuerySubmittedTasksSearchEvent>(
      _onQuerySubmitted,
      transformer: restartable(),
    );
    on<_RefreshedTasksSearchEvent>(_onRefreshed, transformer: restartable());
    on<_LoadMoreRequestedTasksSearchEvent>(_onLoadMoreRequested);
    on<_RecentClearedTasksSearchEvent>(_onRecentCleared);
    _changesSubscription = _taskRepository.changes.listen((_) {
      if (state.status is ResultsTasksSearchStatus) {
        add(const TasksSearchEvent.refreshed());
      }

      if (state.status is SuggestionsTasksSearchStatus) {
        add(TasksSearchEvent.queryChanged(state.query));
      }
    });
  }

  static const _maxRecentQueries = 5;
  static const _typingPause = Duration(milliseconds: 300);

  final TaskRepository _taskRepository;
  late final StreamSubscription<void> _changesSubscription;

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();

    return super.close();
  }

  Future<void> _onQueryChanged(
    _QueryChangedTasksSearchEvent event,
    Emitter<TasksSearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      return emit(
        state.copyWith(query: '', status: const TasksSearchStatus.idle()),
      );
    }

    emit(state.copyWith(query: query));
    final startStatus = state.status;

    try {
      final firstPage = await _taskRepository.searchTasks(query, page: 1);
      if (emit.isDone || !_isStillShowing(query, startStatus)) {
        return;
      }

      return emit(
        state.copyWith(
          status: TasksSearchStatus.suggestions(
            tasks: firstPage.elements,
            query: query,
          ),
        ),
      );
    } on AppException catch (e) {
      if (emit.isDone || !_isStillShowing(query, startStatus)) {
        return;
      }

      return emit(state.copyWith(status: TasksSearchStatus.failure(e)));
    }
  }

  Future<void> _onQuerySubmitted(
    _QuerySubmittedTasksSearchEvent event,
    Emitter<TasksSearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      return;
    }

    return _runQuery(query, emit);
  }

  Future<void> _onRefreshed(
    _RefreshedTasksSearchEvent event,
    Emitter<TasksSearchState> emit,
  ) async {
    final query = state.query;
    if (query.isEmpty) {
      return;
    }

    return _runQuery(query, emit);
  }

  void _onRecentCleared(
    _RecentClearedTasksSearchEvent event,
    Emitter<TasksSearchState> emit,
  ) => emit(state.copyWith(recentQueries: const []));

  Future<void> _onLoadMoreRequested(
    _LoadMoreRequestedTasksSearchEvent event,
    Emitter<TasksSearchState> emit,
  ) async {
    // Not droppable(): a stale page request must not block the next page of a list that replaced it.
    final status = state.status;
    if (status is! ResultsTasksSearchStatus ||
        !status.data.canLoadMore ||
        status.loadMoreState.isLoading) {
      return;
    }

    final loadingStatus = status.copyWith(
      loadMoreState: BlocLoadState.loading,
      loadMoreException: null,
    );

    emit(state.copyWith(status: loadingStatus));

    try {
      final nextPage = await _taskRepository.searchTasks(
        status.query,
        page: status.data.nextPage,
      );
      if (emit.isDone || !_isStillShowing(status.query, loadingStatus)) {
        return;
      }

      return emit(
        state.copyWith(
          status: loadingStatus.copyWith(
            data: status.data.merge(PaginatedData.fromApi(nextPage)),
            loadMoreState: BlocLoadState.loaded,
          ),
        ),
      );
    } on AppException catch (e) {
      if (emit.isDone || !_isStillShowing(status.query, loadingStatus)) {
        return;
      }

      return emit(
        state.copyWith(
          status: loadingStatus.copyWith(
            loadMoreState: BlocLoadState.failure,
            loadMoreException: e,
          ),
        ),
      );
    }
  }

  Future<void> _runQuery(String query, Emitter<TasksSearchState> emit) async {
    emit(
      state.copyWith(
        query: query,
        status: const TasksSearchStatus.loading(),
        recentQueries: _prependRecent(query),
      ),
    );

    try {
      final firstPage = await _taskRepository.searchTasks(query, page: 1);
      if (emit.isDone || state.query != query) {
        return;
      }

      return emit(
        state.copyWith(
          status: TasksSearchStatus.results(
            data: PaginatedData.fromApi(firstPage),
            query: query,
          ),
        ),
      );
    } on AppException catch (e) {
      if (emit.isDone || state.query != query) {
        return;
      }

      return emit(state.copyWith(status: TasksSearchStatus.failure(e)));
    }
  }

  bool _isStillShowing(String query, TasksSearchStatus status) =>
      state.query == query && state.status == status;

  List<String> _prependRecent(String query) => [
    query,
    ...state.recentQueries.where(
      (recent) => recent.toLowerCase() != query.toLowerCase(),
    ),
  ].take(_maxRecentQueries).toList();
}
