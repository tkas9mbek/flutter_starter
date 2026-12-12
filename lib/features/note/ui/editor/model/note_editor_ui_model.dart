import 'package:flutter/foundation.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_field.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/l10n/generated/l10n.dart';

// Per kind: which fields the editor shows and how the form becomes a request.
// The screen asks for `fields` and `toRequest` and never checks the kind.
sealed class NoteEditorUiModel {
  const NoteEditorUiModel({required this.title});

  // The one switch on NoteKind for the editor.
  factory NoteEditorUiModel.from(NoteKind kind, Localizer localizer) =>
      switch (kind) {
        NoteKind.task => _TaskEditorUiModel(title: localizer.newNoteTask),
        NoteKind.event => _EventEditorUiModel(title: localizer.newNoteEvent),
        NoteKind.memory => _MemoryEditorUiModel(title: localizer.newNoteMemory),
        NoteKind.checklist => _ChecklistEditorUiModel(
          title: localizer.newNoteChecklist,
        ),
        NoteKind.link => _LinkEditorUiModel(title: localizer.newNoteLink),
      };

  // The screen title.
  final String title;

  @protected
  List<NoteEditorField> get kindFields;

  @protected
  bool get supportsAttachments => false;

  // Template method: title, then the kind's own fields, then the free text.
  // A kind fills in the middle and cannot change the order.
  @nonVirtual
  List<NoteEditorField> get fields => [
    NoteEditorField.title,
    ...kindFields,
    if (supportsAttachments) ...[NoteEditorField.attachments],
    NoteEditorField.text,
  ];

  // Called only after the form validated, so a kind's required values are set.
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  });
}

final class _TaskEditorUiModel extends NoteEditorUiModel {
  const _TaskEditorUiModel({required super.title});

  @override
  List<NoteEditorField> get kindFields => const [NoteEditorField.dueDate];

  @override
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  }) => NoteCreateRequest.task(
    title: form.title,
    text: form.text,
    dueDate: form.dueDate,
  );
}

final class _EventEditorUiModel extends NoteEditorUiModel {
  const _EventEditorUiModel({required super.title});

  @override
  List<NoteEditorField> get kindFields => const [
    NoteEditorField.date,
    NoteEditorField.startTime,
    NoteEditorField.endTime,
    NoteEditorField.location,
  ];

  @override
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  }) => NoteCreateRequest.event(
    title: form.title,
    text: form.text,
    startsAt: form.startsAt!,
    endsAt: form.endsAt!,
    location: form.location.isEmpty ? null : form.location,
  );
}

final class _MemoryEditorUiModel extends NoteEditorUiModel {
  const _MemoryEditorUiModel({required super.title});

  @override
  List<NoteEditorField> get kindFields => const [NoteEditorField.happenedOn];

  @override
  bool get supportsAttachments => true;

  @override
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  }) => NoteCreateRequest.memory(
    title: form.title,
    text: form.text,
    happenedOn: form.happenedOn!,
    attachmentIds: attachmentIds,
  );
}

final class _ChecklistEditorUiModel extends NoteEditorUiModel {
  const _ChecklistEditorUiModel({required super.title});

  @override
  List<NoteEditorField> get kindFields => const [NoteEditorField.items];

  @override
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  }) => NoteCreateRequest.checklist(
    title: form.title,
    text: form.text,
    items: form.items
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(),
  );
}

final class _LinkEditorUiModel extends NoteEditorUiModel {
  const _LinkEditorUiModel({required super.title});

  @override
  List<NoteEditorField> get kindFields => const [NoteEditorField.url];

  @override
  NoteCreateRequest toRequest(
    NoteEditorForm form, {
    List<String> attachmentIds = const [],
  }) => NoteCreateRequest.link(
    title: form.title,
    text: form.text,
    url: form.url.trim(),
  );
}
