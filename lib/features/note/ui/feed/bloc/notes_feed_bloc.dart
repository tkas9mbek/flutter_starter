// ignore_for_file: class_size_warning — one feed flow: first page, refresh, load-more, query and filter share _load

import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';

part 'notes_feed_bloc.freezed.dart';
part 'notes_feed_event_state.dart';

class NotesFeedBloc extends Bloc<NotesFeedEvent, NotesFeedState>
    with RefreshableBloc {
  NotesFeedBloc(this._repository) : super(const NotesFeedState()) {
    on<_RequestedNotesFeedEvent>(_onRequested);
    on<_RefreshedNotesFeedEvent>(_onRefreshed);
    on<_LoadMoreRequestedNotesFeedEvent>(
      _onLoadMoreRequested,
      transformer: droppable(),
    );
    on<_QueryChangedNotesFeedEvent>(
      _onQueryChanged,
      transformer: restartable(),
    );
    on<_KindFilterChangedNotesFeedEvent>(
      _onKindFilterChanged,
      transformer: restartable(),
    );
    _changesSubscription = _repository.changes.listen(_onRepositoryChanged);
  }

  final NoteRepository _repository;
  late final StreamSubscription<void> _changesSubscription;

  void _onRepositoryChanged(void _) {
    if (state.status is ResultsNotesFeedStatus) {
      add(const NotesFeedEvent.refreshed());
    }
  }

  Future<void> _onRequested(
    _RequestedNotesFeedEvent event,
    Emitter<NotesFeedState> emit,
  ) async {
    emit(state.copyWith(status: const NotesFeedStatus.loading()));

    return _load(emit);
  }

  // No loading emit: the pull-to-refresh indicator is already visible.
  Future<void> _onRefreshed(
    _RefreshedNotesFeedEvent event,
    Emitter<NotesFeedState> emit,
  ) async {
    try {
      return await _load(emit);
    } finally {
      refreshing = false;
    }
  }

  Future<void> _onQueryChanged(
    _QueryChangedNotesFeedEvent event,
    Emitter<NotesFeedState> emit,
  ) => _reloadWith(state.copyWith(query: event.query.trim()), emit);

  Future<void> _onKindFilterChanged(
    _KindFilterChangedNotesFeedEvent event,
    Emitter<NotesFeedState> emit,
  ) => _reloadWith(state.copyWith(kind: event.kind), emit);

  Future<void> _onLoadMoreRequested(
    _LoadMoreRequestedNotesFeedEvent event,
    Emitter<NotesFeedState> emit,
  ) async {
    final status = state.status;
    if (status is! ResultsNotesFeedStatus || !status.data.canLoadMore) {
      return;
    }

    final loadingMore = status.copyWith(
      loadMoreState: BlocLoadState.loading,
      loadMoreException: null,
    );
    emit(state.copyWith(status: loadingMore));

    // False once a new query or filter replaced the list during the request.
    bool isCurrent() => !emit.isDone && state.status == loadingMore;

    try {
      final nextPage = await _repository.getNotes(
        page: status.data.nextPage,
        query: state.query,
        kind: state.kind,
      );
      if (!isCurrent()) {
        return;
      }

      final merged = status.data.merge(PaginatedData.fromApi(nextPage));

      return emit(
        state.copyWith(
          status: loadingMore.copyWith(
            data: merged,
            loadMoreState: BlocLoadState.loaded,
          ),
        ),
      );
    } on AppException catch (e) {
      if (!isCurrent()) {
        return;
      }

      return emit(
        state.copyWith(
          status: loadingMore.copyWith(
            loadMoreState: BlocLoadState.failure,
            loadMoreException: e,
          ),
        ),
      );
    }
  }

  // A changed query or filter starts over from page 1; an unchanged one is a no-op.
  Future<void> _reloadWith(
    NotesFeedState filtered,
    Emitter<NotesFeedState> emit,
  ) async {
    if (filtered.query == state.query && filtered.kind == state.kind) {
      return;
    }

    emit(filtered.copyWith(status: const NotesFeedStatus.loading()));

    return _load(emit);
  }

  // Every first-page path ends here, with the query and filter from state.
  Future<void> _load(Emitter<NotesFeedState> emit) async {
    final NotesFeedState(:query, :kind) = state;
    // False once a newer query or filter owns the list.
    bool isCurrent() =>
        !emit.isDone && state.query == query && state.kind == kind;

    try {
      final firstPage = await _repository.getNotes(
        page: 1,
        query: query,
        kind: kind,
      );
      if (!isCurrent()) {
        return;
      }

      final data = PaginatedData.fromApi(firstPage);

      return emit(state.copyWith(status: NotesFeedStatus.results(data: data)));
    } on AppException catch (e) {
      if (!isCurrent()) {
        return;
      }

      return emit(state.copyWith(status: NotesFeedStatus.failure(e)));
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    dispose();

    return super.close();
  }
}
