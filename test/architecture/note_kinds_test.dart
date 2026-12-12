import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_action.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_form.dart';
import 'package:starter/features/note/ui/editor/model/note_editor_ui_model.dart';
import 'package:starter/features/note/ui/feed/model/note_kind_ui_model.dart';
import 'package:starter/features/note/ui/feed/model/note_row_ui_model.dart';
import 'package:starter/l10n/generated/l10n.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';

import '../features/note/model/note_mock_models.dart';
import 'helpers/feature_scan.dart';
import 'helpers/shrink_only_allowlist.dart';

// The one place per concern that may branch on a note kind (POLY-1), plus code
// that narrows to the one variant a kind-only action works on. A new kind is
// added in the switches and nowhere else; the compiler finds their missing
// arms, this list finds a new branching site.
const _allowlist = <String, String>{
  'note/data/mock/mock_note_data_source.dart':
      'mock twin: request → stored note; task and checklist writes narrow',
  'note/model/note.dart': 'Note.kind and Note.actions',
  'note/ui/details/bloc/note_details_bloc.dart':
      'refreshPreview narrows to LinkNote',
  'note/model/note_create_request.dart': 'NoteCreateRequest.issues: rules',
  'note/ui/details/widget/note_details_body.dart': 'details card',
  'note/ui/editor/model/note_editor_ui_model.dart': 'editor fields and request',
  'note/ui/feed/model/note_kind_ui_model.dart': 'label and icon',
  'note/ui/feed/model/note_row_ui_model.dart': 'feed row payload',
  'note/ui/feed/widget/note_feed_tile.dart': 'feed row trailing widget',
};

final _kindNames = NoteKind.values.map((kind) => kind.name);

/// Files that branch on a note kind: an arm or comparison on a `NoteKind`
/// value, or a pattern / type test on a per-kind variant of `Note`,
/// `NoteCreateRequest` or `NoteRowUiModel`.
Map<String, String> kindBranchingSites(
  FeatureScan scan,
  Iterable<String> kinds,
) {
  final branch = _kindBranch(kinds);

  return {
    for (final file in scan.files)
      if (branch.allMatches(file.code).toList() case final matches
          when matches.isNotEmpty)
        file.path: {for (final match in matches) match[0]!.trim()}.join(', '),
  };
}

/// Kind-branching files with a `_ =>` or `default:` arm (POLY-7): such an arm
/// swallows a new kind instead of failing to compile.
Map<String, String> kindSwitchesWithWildcard(
  FeatureScan scan,
  Iterable<String> kinds,
) {
  final branching = kindBranchingSites(scan, kinds);

  return {
    for (final path in branching.keys)
      if (_wildcardArm.firstMatch(scan.fileAt(path)!.code) case final match?)
        path: match[0]!.trim(),
  };
}

/// `noteKind<Kind>` (label) and `newNote<Kind>` (editor title) per kind.
List<String> missingKindKeys(
  Map<String, Object?> arb,
  Iterable<String> kinds,
) => kinds
    .expand((kind) => ['noteKind${_pascal(kind)}', 'newNote${_pascal(kind)}'])
    .where((key) => !arb.containsKey(key))
    .toList();

final _wildcardArm = RegExp(r'(?<![\w$])_\s*=>|\bdefault\s*:');

RegExp _kindBranch(Iterable<String> kinds) {
  final variants = [...kinds, 'unknown']
      .map((kind) => '${_pascal(kind)}Note(?:CreateRequest|RowUiModel)?')
      .join('|');

  return RegExp(
    [
      r'\bNoteKind\.\w+\s*(?:=>|:|\|\||==|!=)',
      r'(?:==|!=)\s*NoteKind\.\w+',
      '\\b(?:$variants)\\(',
      '\\bfinal\\s+(?:$variants)\\s+\\w+\\s*(?:=>|\\)|\\|\\||when\\b)',
      '\\bis!?\\s+(?:$variants)\\b',
    ].join('|'),
  );
}

String _pascal(String name) => '${name[0].toUpperCase()}${name.substring(1)}';

Map<String, Object?> _arb(String locale) =>
    jsonDecode(File('lib/l10n/intl_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

// Every field any kind can show, filled, so each kind's editor can build its
// request. A new kind with a new field adds it here.
final _filledForm = NoteEditorForm(
  title: 'Title',
  text: 'Text',
  location: 'Office',
  items: 'One\nTwo',
  url: 'https://example.com',
  dueDate: DateTime(2025, 1, 20),
  date: DateTime(2025, 1, 20),
  startTime: const TimeOfDay(hour: 9, minute: 0),
  endTime: const TimeOfDay(hour: 10, minute: 0),
  happenedOn: DateTime(2025, 1, 20),
);

Note _fixtureOf(NoteKind kind) => NoteMockModels.all.firstWhere(
  (note) => note.kind == kind,
  orElse: () => fail(
    'No fixture for $kind: add Note.${kind.name}, map it in Note.kind and add '
    'test/features/note/assets/note_${kind.name}.json to NoteMockModels.all',
  ),
);

void main() {
  late Localizer localizer;

  setUpAll(() async => localizer = await Localizer.load(const Locale('en')));

  for (final kind in NoteKind.values) {
    group('$kind', () {
      test('has a Note variant, a fixture and its name on the wire', () {
        final note = _fixtureOf(kind);

        expect(
          note.toJson()['kind'],
          kind.name,
          reason:
              'the API filters by NoteKind.name, so the union value of '
              'Note.${kind.name} must be "${kind.name}"',
        );
      });

      test('has a label and an icon (NoteKindUiModel.from)', () {
        final kindUi = NoteKindUiModel.from(kind, localizer);

        expect(kindUi.label, isNotEmpty);
        expect(kindUi.icon, isNotEmpty);
      });

      test('has an editor that builds its own request '
          '(NoteEditorUiModel.from → NoteCreateRequest)', () {
        final editor = NoteEditorUiModel.from(kind, localizer);
        final request = editor.toRequest(_filledForm, attachmentIds: ['a1']);

        expect(
          request.toJson()['kind'],
          kind.name,
          reason:
              'NoteEditorUiModel.from($kind) must build '
              'NoteCreateRequest.${kind.name}',
        );
      });

      test('is stored as its own variant by the mock twin', () async {
        final request = NoteEditorUiModel.from(
          kind,
          localizer,
        ).toRequest(_filledForm);
        final note = await MockNoteDataSource(
          const MockNetworkBehavior.instant(),
        ).createNote(request);

        expect(
          note.kind,
          kind,
          reason:
              'MockNoteDataSource must turn '
              'NoteCreateRequest.${kind.name} into Note.${kind.name}',
        );
      });

      test(
        'is seeded in MockNoteScenarios.seed()',
        () => expect(
          MockNoteScenarios.seed().map((note) => note.kind),
          contains(kind),
          reason: 'the mock feed must show at least one ${kind.name} note',
        ),
      );

      test(
        'has its own feed row (NoteRowUiModel.from)',
        () => expect(
          NoteRowUiModel.from(_fixtureOf(kind), now: DateTime(2025, 1, 21)),
          isNot(isA<UnknownNoteRowUiModel>()),
          reason: 'add NoteRowUiModel.${kind.name}',
        ),
      );

      test(
        'can at least be deleted (Note.actions)',
        () => expect(
          _fixtureOf(kind).actions,
          contains(NoteAction.delete),
          reason: 'a kind without actions is treated like UnknownNote',
        ),
      );

      test('has its label and editor title in en and ru', () {
        expect(missingKindKeys(_arb('en'), [kind.name]), isEmpty);
        expect(missingKindKeys(_arb('ru'), [kind.name]), isEmpty);
      });
    });
  }

  expectShrinkOnly(
    rule: 'only the one-switch-per-concern files branch on a note kind',
    violations: () => kindBranchingSites(FeatureScan.fromDisk(), _kindNames),
    allowlist: _allowlist,
  );

  test(
    'no switch on a note kind has a _ => or default: arm',
    () => expect(
      kindSwitchesWithWildcard(FeatureScan.fromDisk(), _kindNames),
      isEmpty,
    ),
  );

  group('the rule', () {
    const kinds = ['task', 'link'];

    Map<String, String> branching(String source) =>
        kindBranchingSites(FeatureScan({'a/ui/a_widget.dart': source}), kinds);

    test(
      'reports an arm on a NoteKind value',
      () => expect(
        branching('final a = switch (kind) { NoteKind.task => 1 };').keys,
        ['a/ui/a_widget.dart'],
      ),
    );

    test(
      'reports a comparison with a NoteKind value',
      () => expect(branching('final a = kind == NoteKind.link;'), hasLength(1)),
    );

    for (final source in [
      'switch (note) { TaskNote() => 1 }',
      'switch (note) { final LinkNote link => 1 }',
      'switch (row) { UnknownNoteRowUiModel() => 1 }',
      'switch (request) { final TaskNoteCreateRequest r => 1 }',
      'final a = note is LinkNote;',
    ]) {
      test(
        'reports a variant pattern: $source',
        () => expect(branching(source), hasLength(1)),
      );
    }

    for (final source in [
      'const kinds = [NoteKind.task, NoteKind.link];',
      'class A { final TaskNote note; }',
      'class A { final a = TaskNoteDetailsCard(); }',
      '// switch (kind) { NoteKind.task => 1 }',
      'final a = switch (note.kind) { final kind? => 1, null => 0 };',
    ]) {
      test(
        'ignores code that does not branch: $source',
        () => expect(branching(source), isEmpty),
      );
    }

    test('reports a wildcard arm in a kind switch', () {
      final scan = FeatureScan({
        'a/ui/wild.dart': 'switch (kind) { NoteKind.task => 1, _ => 0 }',
        'a/ui/fallback.dart': 'switch (note) { case LinkNote(): default: }',
        'a/ui/plain.dart': 'switch (x) { 1 => 1, _ => 0 }',
      });

      expect(kindSwitchesWithWildcard(scan, kinds).keys, [
        'a/ui/wild.dart',
        'a/ui/fallback.dart',
      ]);
    });

    test(
      'accepts a closure with an unused parameter',
      () => expect(
        kindSwitchesWithWildcard(
          FeatureScan({
            'a/ui/a.dart':
                'switch (kind) { NoteKind.task => list.map((_) => 1) }',
          }),
          kinds,
        ),
        isEmpty,
      ),
    );

    test(
      'reports a kind without its ARB keys',
      () => expect(
        missingKindKeys({'noteKindTask': '', 'newNoteTask': ''}, kinds),
        ['noteKindLink', 'newNoteLink'],
      ),
    );
  });
}
