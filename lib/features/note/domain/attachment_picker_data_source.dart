import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

// Device gallery or canned mock files; the module picks one, callers never ask which.
abstract class AttachmentPickerDataSource {
  // The kinds this source can pick; the editor offers only these.
  Set<NoteAttachmentKind> get supportedKinds;

  // Null when the user cancels.
  Future<PickedAttachment?> pick(NoteAttachmentKind kind);
}
