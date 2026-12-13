import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

// How an attachment kind is handled before and during its upload: whether a
// picked file may be sent, and what the upload declares about it. `from` is
// the one switch on NoteAttachmentKind outside the UI.
sealed class NoteAttachmentStrategy {
  const NoteAttachmentStrategy();

  factory NoteAttachmentStrategy.from(NoteAttachmentKind kind) =>
      switch (kind) {
        NoteAttachmentKind.photo => const _PhotoAttachmentStrategy(),
        NoteAttachmentKind.video => const _VideoAttachmentStrategy(),
        NoteAttachmentKind.file => const _FileAttachmentStrategy(),
        NoteAttachmentKind.unknown => const _UnknownAttachmentStrategy(),
      };

  // Null when [file] may be uploaded; the limit itself is data on the kind.
  NoteIssue? check(PickedAttachment file) =>
      file.exceedsLimit ? NoteIssue.attachmentTooLarge : null;

  // The MIME type the upload declares for [fileName].
  String contentTypeOf(String fileName);

  // Form fields sent beside the file.
  Map<String, String> uploadFields(PickedAttachment file) => {
    'kind': file.kind.name,
  };
}

final class _PhotoAttachmentStrategy extends NoteAttachmentStrategy {
  const _PhotoAttachmentStrategy();

  @override
  String contentTypeOf(String fileName) => switch (_extensionOf(fileName)) {
    'png' => 'image/png',
    'heic' => 'image/heic',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    // Camera rolls default to JPEG, so an unnamed format is sent as one.
    _ => 'image/jpeg',
  };
}

final class _VideoAttachmentStrategy extends NoteAttachmentStrategy {
  const _VideoAttachmentStrategy();

  @override
  String contentTypeOf(String fileName) => switch (_extensionOf(fileName)) {
    'mov' => 'video/quicktime',
    'webm' => 'video/webm',
    _ => 'video/mp4',
  };
}

final class _FileAttachmentStrategy extends NoteAttachmentStrategy {
  const _FileAttachmentStrategy();

  @override
  String contentTypeOf(String fileName) => switch (_extensionOf(fileName)) {
    'pdf' => 'application/pdf',
    'txt' => 'text/plain',
    _ => _binary,
  };
}

// A kind added on the backend later is shown but never uploaded from here.
final class _UnknownAttachmentStrategy extends NoteAttachmentStrategy {
  const _UnknownAttachmentStrategy();

  @override
  String contentTypeOf(String fileName) => _binary;
}

const _binary = 'application/octet-stream';

String _extensionOf(String fileName) {
  final dot = fileName.lastIndexOf('.');

  return dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
}
