import 'package:starter/features/auth/model/auth_token.dart';

abstract class AuthLocalDataSource {
  Future<void> clearStorage();

  Future<void> saveToken(AuthToken token);

  // Clears secure storage on first launch; returns whether the app was launched before.
  Future<bool> clearIfNotLaunchedBefore();

  Future<AuthToken?> getToken();
}
