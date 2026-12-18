part of 'user_bloc.dart';

@freezed
sealed class UserEvent with _$UserEvent {
  const factory UserEvent.requested() = _RequestedUserEvent;
  const factory UserEvent.updated(User user) = _UpdatedUserEvent;
}

@freezed
sealed class UserState with _$UserState {
  const UserState._();

  const factory UserState.initial() = InitialUserState;
  const factory UserState.loading() = LoadingUserState;
  const factory UserState.success(User user) = SuccessUserState;
  const factory UserState.failure(AppException exception) = FailureUserState;

  bool get isLoading => this is LoadingUserState;
}
