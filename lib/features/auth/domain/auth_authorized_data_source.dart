import 'package:starter/features/auth/model/auth_token.dart';

abstract class AuthAuthorizedDataSource {
  // The token is passed in: local storage is already cleared by the time the request is sent.
  Future<void> logout(AuthToken token);
}
