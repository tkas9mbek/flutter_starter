import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';

part 'note_attachment.freezed.dart';

part 'note_attachment.g.dart';

@Freezed(fromJson: true, toJson: true)
abstract class NoteAttachment with _$NoteAttachment {
  const factory NoteAttachment({
    required String id,
    required String name,
    @JsonKey(unknownEnumValue: NoteAttachmentKind.unknown)
    required NoteAttachmentKind kind,
    required int sizeBytes,
    String? url,
  }) = _NoteAttachment;

  factory NoteAttachment.fromJson(Map<String, dynamic> json) =>
      _$NoteAttachmentFromJson(json);
}
