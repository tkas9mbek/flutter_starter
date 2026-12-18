part of 'registration_bloc.dart';

@freezed
sealed class RegistrationEvent with _$RegistrationEvent {
  const factory RegistrationEvent.submitted(RegistrationForm form) =
      _SubmittedRegistrationEvent;
}

@freezed
sealed class RegistrationState with _$RegistrationState {
  const RegistrationState._();

  const factory RegistrationState.initial() = InitialRegistrationState;

  const factory RegistrationState.loading() = LoadingRegistrationState;

  const factory RegistrationState.success() = SuccessRegistrationState;

  const factory RegistrationState.failure(AppException exception) =
      FailureRegistrationState;

  bool get isLoading => this is LoadingRegistrationState;
}
