import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

// Where attachments come from: the device gallery, or canned files in the
// mock environment. The module picks one; callers never ask which.
abstract class AttachmentPickerDataSource {
  // The kinds this source can pick; the editor offers only these.
  Set<NoteAttachmentKind> get supportedKinds;

  // Null when the user cancels.
  Future<PickedAttachment?> pick(NoteAttachmentKind kind);
}
