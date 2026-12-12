import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_rules.dart';

part 'note_create_request.freezed.dart';

part 'note_create_request.g.dart';

// Each variant writes its own body; `kind` tells the backend which one it is.
@Freezed(unionKey: 'kind', fromJson: false, toJson: true)
sealed class NoteCreateRequest with _$NoteCreateRequest {
  const factory NoteCreateRequest.task({
    required String title,
    @Default('') String text,
    DateTime? dueDate,
  }) = TaskNoteCreateRequest;

  const factory NoteCreateRequest.event({
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    @Default('') String text,
    String? location,
  }) = EventNoteCreateRequest;

  const factory NoteCreateRequest.memory({
    required String title,
    required DateTime happenedOn,
    @Default('') String text,
    @Default(<String>[]) List<String> attachmentIds,
  }) = MemoryNoteCreateRequest;

  const factory NoteCreateRequest.checklist({
    required String title,
    required List<String> items,
    @Default('') String text,
  }) = ChecklistNoteCreateRequest;

  const factory NoteCreateRequest.link({
    required String title,
    required String url,
    @Default('') String text,
  }) = LinkNoteCreateRequest;

  const NoteCreateRequest._();

  // The one switch that picks a kind's rules; empty when the request is valid.
  // A toJson-only class serializes getters too, hence the JsonKey.
  @JsonKey(includeToJson: false)
  List<NoteIssue> get issues => switch (this) {
    final TaskNoteCreateRequest request => _check(request, NoteRules.task),
    final EventNoteCreateRequest request => _check(request, NoteRules.event),
    final MemoryNoteCreateRequest request => _check(request, NoteRules.memory),
    final ChecklistNoteCreateRequest request => _check(
      request,
      NoteRules.checklist,
    ),
    final LinkNoteCreateRequest request => _check(request, NoteRules.link),
  };
}

List<NoteIssue> _check<R extends NoteCreateRequest>(
  R request,
  List<NoteRule<R>> rules,
) => rules.map((rule) => rule(request)).nonNulls.toList();
