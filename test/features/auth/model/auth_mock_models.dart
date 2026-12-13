import 'package:starter/features/account/model/user.dart';
import 'package:starter/features/auth/model/auth_token.dart';

import '../../../support/fixtures.dart';

class AuthMockModels {
  static final Map<String, dynamic> _rawToken = fixtureMap(
    'auth',
    'token.json',
  );
  static final Map<String, dynamic> _rawUser = fixtureMap('auth', 'user.json');

  static final AuthToken _authToken = AuthToken.fromJson(_rawToken);
  static final User _user = User.fromJson(_rawUser);

  static Map<String, dynamic> get rawToken =>
      Map<String, dynamic>.from(_rawToken);

  static Map<String, dynamic> get rawUser =>
      Map<String, dynamic>.from(_rawUser);

  static AuthToken get authToken => _authToken;

  static User get user => _user;
}
