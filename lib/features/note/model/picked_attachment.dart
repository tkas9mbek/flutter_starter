import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';

part 'picked_attachment.freezed.dart';

// A file chosen on the device, before it is uploaded.
@freezed
abstract class PickedAttachment with _$PickedAttachment {
  const factory PickedAttachment({
    required String path,
    required String name,
    required NoteAttachmentKind kind,
    required int sizeBytes,
  }) = _PickedAttachment;

  const PickedAttachment._();

  bool get exceedsLimit => sizeBytes > kind.maxBytes;
}
