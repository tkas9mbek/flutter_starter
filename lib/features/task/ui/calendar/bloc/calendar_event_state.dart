part of 'calendar_bloc.dart';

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
