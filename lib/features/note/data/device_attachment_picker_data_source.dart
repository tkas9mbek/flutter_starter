import 'package:image_picker/image_picker.dart';
import 'package:starter/features/note/domain/attachment_picker_data_source.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/picked_attachment.dart';

// Picks from the device gallery. image_picker cannot pick documents, so
// `file` is offered only by the mock picker.
class DeviceAttachmentPickerDataSource implements AttachmentPickerDataSource {
  const DeviceAttachmentPickerDataSource(this._picker);

  final ImagePicker _picker;

  @override
  Set<NoteAttachmentKind> get supportedKinds => const {
    NoteAttachmentKind.photo,
    NoteAttachmentKind.video,
  };

  @override
  Future<PickedAttachment?> pick(NoteAttachmentKind kind) async {
    final file = await switch (kind) {
      NoteAttachmentKind.photo => _picker.pickImage(
        source: ImageSource.gallery,
      ),
      NoteAttachmentKind.video => _picker.pickVideo(
        source: ImageSource.gallery,
      ),
      NoteAttachmentKind.file ||
      NoteAttachmentKind.unknown => Future<XFile?>.value(),
    };
    if (file == null) {
      return null;
    }

    return PickedAttachment(
      path: file.path,
      name: file.name,
      kind: kind,
      sizeBytes: await file.length(),
    );
  }
}
