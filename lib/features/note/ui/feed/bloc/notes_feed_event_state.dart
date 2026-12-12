part of 'notes_feed_bloc.dart';

@freezed
sealed class NotesFeedEvent with _$NotesFeedEvent {
  const factory NotesFeedEvent.requested() = _RequestedNotesFeedEvent;

  const factory NotesFeedEvent.refreshed() = _RefreshedNotesFeedEvent;

  const factory NotesFeedEvent.loadMoreRequested() =
      _LoadMoreRequestedNotesFeedEvent;

  const factory NotesFeedEvent.queryChanged(String query) =
      _QueryChangedNotesFeedEvent;

  // Null clears the filter.
  const factory NotesFeedEvent.kindFilterChanged(NoteKind? kind) =
      _KindFilterChangedNotesFeedEvent;
}

@freezed
sealed class NotesFeedStatus with _$NotesFeedStatus {
  const factory NotesFeedStatus.loading() = LoadingNotesFeedStatus;

  const factory NotesFeedStatus.results({
    required PaginatedData<Note> data,
    @Default(BlocLoadState.loaded) BlocLoadState loadMoreState,
    AppException? loadMoreException,
  }) = ResultsNotesFeedStatus;

  const factory NotesFeedStatus.failure(AppException exception) =
      FailureNotesFeedStatus;
}

// The query and the filter outlive every status change, so they sit beside it.
@freezed
abstract class NotesFeedState with _$NotesFeedState {
  const factory NotesFeedState({
    @Default(NotesFeedStatus.loading()) NotesFeedStatus status,
    @Default('') String query,
    NoteKind? kind,
  }) = _NotesFeedState;

  const NotesFeedState._();

  bool get isLoading => status is LoadingNotesFeedStatus;

  bool get isFiltered => query.isNotEmpty || kind != null;
}
