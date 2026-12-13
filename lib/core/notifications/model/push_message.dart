import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_message.freezed.dart';

// wasOpened: tapped (from background, terminated or a local notification), not merely arrived in the foreground.
@freezed
abstract class PushMessage with _$PushMessage {
  const factory PushMessage({
    String? title,
    String? body,
    @Default(<String, dynamic>{}) Map<String, dynamic> data,
    @Default(false) bool wasOpened,
  }) = _PushMessage;
}
