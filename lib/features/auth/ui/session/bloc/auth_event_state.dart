part of 'auth_bloc.dart';

@freezed
sealed class AuthEvent with _$AuthEvent {
  const factory AuthEvent.initialized() = _InitializedAuthEvent;

  const factory AuthEvent.logoutRequested() = _LogoutRequestedAuthEvent;

  const factory AuthEvent.loggedOut() = _LoggedOutAuthEvent;

  const factory AuthEvent.signedIn() = _SignedInAuthEvent;
}

@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.unknown() = UnknownAuthState;

  const factory AuthState.newUser() = NewUserAuthState;

  const factory AuthState.unauthenticated() = UnauthenticatedAuthState;

  const factory AuthState.authenticated() = AuthenticatedAuthState;

  const AuthState._();
}
