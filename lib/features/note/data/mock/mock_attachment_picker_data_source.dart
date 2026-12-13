import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

// Serves the canned files of a kind in turn, so repeated picks walk through
// the success, oversize and server-rejected cases. No I/O, so no simulate().
class MockAttachmentPickerDataSource implements AttachmentPickerDataSource {
  final _pickCounts = <NoteAttachmentKind, int>{};

  @override
  Set<NoteAttachmentKind> get supportedKinds => {
    for (final file in MockNoteScenarios.pickableFiles) file.kind,
  };

  @override
  Future<PickedAttachment?> pick(NoteAttachmentKind kind) async {
    final files = MockNoteScenarios.pickableFiles
        .where((file) => file.kind == kind)
        .toList();
    if (files.isEmpty) {
      return null;
    }

    final count = _pickCounts[kind] ?? 0;
    _pickCounts[kind] = count + 1;

    return files[count % files.length];
  }
}
