import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/task/domain/task_repository.dart';
import 'package:starter/features/task/model/task.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/refreshable_bloc.dart';
import 'package:starter_toolkit/utils/date/date_time_extension.dart';

part 'calendar_bloc.freezed.dart';

@freezed
sealed class CalendarEvent with _$CalendarEvent {
  const factory CalendarEvent.dateSelected(DateTime date) =
      _DateSelectedCalendarEvent;

  const factory CalendarEvent.refreshed() = _RefreshedCalendarEvent;
}

@freezed
sealed class CalendarStatus with _$CalendarStatus {
  const factory CalendarStatus.initial() = InitialCalendarStatus;

  const factory CalendarStatus.loading() = LoadingCalendarStatus;

  const factory CalendarStatus.success({required List<Task> tasks}) =
      SuccessCalendarStatus;

  const factory CalendarStatus.failure({required AppException exception}) =
      FailureCalendarStatus;
}

@freezed
abstract class CalendarState with _$CalendarState {
  const factory CalendarState({
    required DateTime selectedDate,
    required CalendarStatus status,
  }) = _CalendarState;

  const CalendarState._();

  factory CalendarState.initial() => CalendarState(
    selectedDate: DateTime.now().onlyDay,
    status: const CalendarStatus.initial(),
  );

  bool get isLoading => status is LoadingCalendarStatus;
}

class CalendarBloc extends Bloc<CalendarEvent, CalendarState>
    with RefreshableBloc {
  CalendarBloc(this._repository) : super(CalendarState.initial()) {
    on<_DateSelectedCalendarEvent>(_onDateSelected);
    on<_RefreshedCalendarEvent>(_onRefreshed);
    _changesSubscription = _repository.changes.listen(
      (_) => add(const CalendarEvent.refreshed()),
    );
  }

  final TaskRepository _repository;
  late final StreamSubscription<void> _changesSubscription;

  Future<void> _onDateSelected(
    _DateSelectedCalendarEvent event,
    Emitter<CalendarState> emit,
  ) async {
    final day = event.date.onlyDay;

    emit(
      state.copyWith(selectedDate: day, status: const CalendarStatus.loading()),
    );

    return _loadTasks(day, emit);
  }

  // No loading state: the pull-to-refresh indicator is already visible.
  Future<void> _onRefreshed(
    _RefreshedCalendarEvent event,
    Emitter<CalendarState> emit,
  ) async {
    if (!refreshing) {
      emit(state.copyWith(status: const CalendarStatus.loading()));
    }

    try {
      return await _loadTasks(state.selectedDate, emit);
    } finally {
      refreshing = false;
    }
  }

  // Loads run concurrently, so an answer that arrives after another day was selected is dropped.
  Future<void> _loadTasks(DateTime day, Emitter<CalendarState> emit) async {
    try {
      final tasks = await _repository.getTasksByDate(day);
      if (state.selectedDate != day) {
        return;
      }

      return emit(
        state.copyWith(
          status: CalendarStatus.success(tasks: _sortByStartTime(tasks)),
        ),
      );
    } on AppException catch (e) {
      if (state.selectedDate != day) {
        return;
      }

      return emit(state.copyWith(status: CalendarStatus.failure(exception: e)));
    }
  }

  List<Task> _sortByStartTime(List<Task> tasks) =>
      [...tasks]..sort((a, b) => a.startTime.compareTo(b.startTime));

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    dispose();

    return super.close();
  }
}
