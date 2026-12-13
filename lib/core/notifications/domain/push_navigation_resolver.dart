import 'package:starter/core/notifications/model/push_message.dart';

// The UI, which owns the router, assigns onOpened; callbacks outside the tree (a local-notification tap) call resolve.
class PushNavigationResolver {
  void Function(PushMessage message)? onOpened;

  void resolve(PushMessage message) => onOpened?.call(message);
}
