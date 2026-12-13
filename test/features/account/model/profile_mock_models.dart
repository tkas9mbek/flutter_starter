import 'package:starter/features/account/model/user.dart';

import '../../../support/fixtures.dart';

class ProfileMockModels {
  static final Map<String, dynamic> _rawUser = fixtureMap(
    'account',
    'user.json',
  );
  static final Map<String, dynamic> _rawUpdatedUser = fixtureMap(
    'account',
    'user_updated.json',
  );

  static final User _user = User.fromJson(_rawUser);
  static final User _updatedUser = User.fromJson(_rawUpdatedUser);

  static Map<String, dynamic> get rawUser =>
      Map<String, dynamic>.from(_rawUser);

  static Map<String, dynamic> get rawUpdatedUser =>
      Map<String, dynamic>.from(_rawUpdatedUser);

  static User get user => _user;

  static User get updatedUser => _updatedUser;
}
