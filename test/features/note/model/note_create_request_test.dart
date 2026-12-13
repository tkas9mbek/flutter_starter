import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_issue.dart';
import 'package:starter/features/note/model/note_rules.dart';

final _start = DateTime(2025, 1, 24, 10);

NoteCreateRequest _event({required DateTime endsAt}) =>
    NoteCreateRequest.event(title: 'Offsite', startsAt: _start, endsAt: endsAt);

NoteCreateRequest _memory({String text = '', int attachments = 0}) =>
    NoteCreateRequest.memory(
      title: 'Snow',
      text: text,
      happenedOn: DateTime(2025, 1, 12),
      attachmentIds: List.generate(attachments, (index) => 'a$index'),
    );

NoteCreateRequest _checklist(List<String> items) =>
    NoteCreateRequest.checklist(title: 'Groceries', items: items);

NoteCreateRequest _link(String url) =>
    NoteCreateRequest.link(title: 'Docs', url: url);

List<String> _lines(int count) =>
    List.generate(count, (index) => 'Item $index');

void main() {
  void expectIssues(Map<String, (NoteCreateRequest, List<NoteIssue>)> table) =>
      table.forEach(
        (name, row) =>
            test('$name → ${row.$2}', () => expect(row.$1.issues, row.$2)),
      );

  group(
    'issues — one valid request per kind',
    () => expectIssues({
      'task': (
        NoteCreateRequest.task(title: 'Passport', dueDate: DateTime(2025)),
        [],
      ),
      'event': (_event(endsAt: _start.add(const Duration(hours: 1))), []),
      'memory with text only': (_memory(text: 'White street'), []),
      'memory with an attachment only': (_memory(attachments: 1), []),
      'checklist': (_checklist(['Milk', '', 'Bread']), []),
      'link': (_link(' https://example.com/a '), []),
    }),
  );

  group(
    'issues — invalid requests',
    () => expectIssues({
      'event ending at its start': (
        _event(endsAt: _start),
        [NoteIssue.endNotAfterStart],
      ),
      'event ending before its start': (
        _event(endsAt: _start.subtract(const Duration(minutes: 1))),
        [NoteIssue.endNotAfterStart],
      ),
      'memory with no text and no attachments': (
        _memory(text: '  '),
        [NoteIssue.memoryEmpty],
      ),
      'checklist with only blank lines': (
        _checklist(['', '  ']),
        [NoteIssue.checklistEmpty],
      ),
      'link ftp://x': (_link('ftp://x'), [NoteIssue.urlInvalid]),
      'link "not a url"': (_link('not a url'), [NoteIssue.urlInvalid]),
      'link https://': (_link('https://'), [NoteIssue.urlInvalid]),
    }),
  );

  group(
    'issues — limits',
    () => expectIssues({
      'memory with maxAttachments': (
        _memory(attachments: NoteRules.maxAttachments),
        [],
      ),
      'memory with one attachment over': (
        _memory(attachments: NoteRules.maxAttachments + 1),
        [NoteIssue.tooManyAttachments],
      ),
      'checklist with maxItems': (_checklist(_lines(NoteRules.maxItems)), []),
      'checklist with one item over': (
        _checklist(_lines(NoteRules.maxItems + 1)),
        [NoteIssue.tooManyItems],
      ),
      'blank lines do not count towards maxItems': (
        _checklist([..._lines(NoteRules.maxItems), '', ' ']),
        [],
      ),
      'task never has issues (no rules)': (
        const NoteCreateRequest.task(title: ''),
        [],
      ),
    }),
  );
}
