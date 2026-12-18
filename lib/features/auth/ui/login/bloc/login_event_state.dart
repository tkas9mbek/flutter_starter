part of 'login_bloc.dart';

@freezed
sealed class LoginEvent with _$LoginEvent {
  const factory LoginEvent.submitted(LoginForm form) = _SubmittedLoginEvent;
}

@freezed
sealed class LoginState with _$LoginState {
  const LoginState._();

  const factory LoginState.initial() = InitialLoginState;

  const factory LoginState.loading() = LoadingLoginState;

  const factory LoginState.success() = SuccessLoginState;

  const factory LoginState.failure(AppException exception) = FailureLoginState;

  bool get isLoading => this is LoadingLoginState;
}
