import 'package:starter/features/account/model/user.dart';

abstract class ProfileDataSource {
  Future<User> getUserProfile();
}
