import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/note_attachment_kind.dart';
import 'package:starter/features/note/model/note_attachment_strategy.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/picked_attachment.dart';
import 'package:starter/features/note/ui/common/model/note_attachment_kind_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';

PickedAttachment _picked(NoteAttachmentKind kind, int sizeBytes) =>
    PickedAttachment(
      path: '/files/a',
      name: 'a',
      kind: kind,
      sizeBytes: sizeBytes,
    );

void main() {
  group('NoteAttachmentStrategy.check (size limit)', () {
    const uploadable = [
      NoteAttachmentKind.photo,
      NoteAttachmentKind.video,
      NoteAttachmentKind.file,
    ];

    for (final kind in uploadable) {
      test('$kind: exactly maxBytes passes, one byte more is too large', () {
        final strategy = NoteAttachmentStrategy.from(kind);

        expect(strategy.check(_picked(kind, kind.maxBytes)), isNull);
        expect(
          strategy.check(_picked(kind, kind.maxBytes + 1)),
          NoteIssue.attachmentTooLarge,
        );
      });
    }

    test('the limits differ per kind: a video may be bigger than a photo', () {
      const size = 20 * 1024 * 1024;

      expect(
        NoteAttachmentStrategy.from(
          NoteAttachmentKind.photo,
        ).check(_picked(NoteAttachmentKind.photo, size)),
        NoteIssue.attachmentTooLarge,
      );
      expect(
        NoteAttachmentStrategy.from(
          NoteAttachmentKind.video,
        ).check(_picked(NoteAttachmentKind.video, size)),
        isNull,
      );
    });

    test('an unknown kind refuses any non-empty file', () {
      final strategy = NoteAttachmentStrategy.from(NoteAttachmentKind.unknown);

      expect(
        strategy.check(_picked(NoteAttachmentKind.unknown, 1)),
        NoteIssue.attachmentTooLarge,
      );
    });
  });

  group('NoteAttachmentStrategy.detectContentType (upload payload)', () {
    final table = <(NoteAttachmentKind, String), String>{
      (NoteAttachmentKind.photo, 'beach.JPG'): 'image/jpeg',
      (NoteAttachmentKind.photo, 'screen.png'): 'image/png',
      (NoteAttachmentKind.photo, 'live.heic'): 'image/heic',
      (NoteAttachmentKind.photo, 'no_extension'): 'image/jpeg',
      (NoteAttachmentKind.video, 'kitten.mp4'): 'video/mp4',
      (NoteAttachmentKind.video, 'trip.MOV'): 'video/quicktime',
      (NoteAttachmentKind.video, 'clip.webm'): 'video/webm',
      (NoteAttachmentKind.video, 'clip.avi'): 'video/mp4',
      (NoteAttachmentKind.file, 'recipe.pdf'): 'application/pdf',
      (NoteAttachmentKind.file, 'notes.txt'): 'text/plain',
      (NoteAttachmentKind.file, 'archive.zip'): 'application/octet-stream',
      (NoteAttachmentKind.unknown, 'scan.pdf'): 'application/octet-stream',
    };

    table.forEach(
      (input, expected) => test(
        '${input.$1} ${input.$2} → $expected',
        () => expect(
          NoteAttachmentStrategy.from(input.$1).detectContentType(input.$2),
          expected,
        ),
      ),
    );
  });

  test('NoteAttachmentStrategy.buildUploadFields names the kind', () {
    for (final kind in NoteAttachmentKind.values) {
      expect(
        NoteAttachmentStrategy.from(kind).buildUploadFields(_picked(kind, 1)),
        {'kind': kind.name},
      );
    }
  });

  group('NoteAttachmentKindUiModel (row preview)', () {
    late Localizer localizer;

    setUpAll(() async => localizer = await Localizer.load(const Locale('en')));

    test('every kind has a non-empty label and icon', () {
      for (final kind in NoteAttachmentKind.values) {
        final kindUi = NoteAttachmentKindUiModel.from(kind, localizer);

        expect(kindUi.label, isNotEmpty, reason: '$kind');
        expect(kindUi.icon, isNotEmpty, reason: '$kind');
      }
    });

    test('photo, video and file look different', () {
      final looks = {
        for (final kind in [
          NoteAttachmentKind.photo,
          NoteAttachmentKind.video,
          NoteAttachmentKind.file,
        ])
          NoteAttachmentKindUiModel.from(kind, localizer).icon,
      };

      expect(looks, hasLength(3));
    });

    test('the summary is the kind and the size in megabytes', () {
      final photoUi = NoteAttachmentKindUiModel.from(
        NoteAttachmentKind.photo,
        localizer,
      );

      expect(photoUi.formatSummary(2621440, localizer), 'Photo · 2.5 MB');
      expect(photoUi.formatSummary(0, localizer), 'Photo · 0.0 MB');
    });
  });
}
