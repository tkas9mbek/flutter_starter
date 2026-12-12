import 'package:flutter_test/flutter_test.dart';
import 'package:starter/features/note/data/mock/mock_note_data_source.dart';
import 'package:starter/features/note/data/mock/mock_note_scenarios.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter/features/note/model/note_kind.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/mock/mock_network_behavior.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

// No BLoC reads notes yet (N3), so these flows run repository → twin.
void main() {
  NoteRepository buildRepository() {
    final base = const RawRepositoryExecutor().withErrorHandling();
    final repository = NoteRepository(
      readExecutor: base,
      writeExecutor: base,
      cache: InMemoryRepositoryCache(),
      dataSource: MockNoteDataSource(const MockNetworkBehavior.instant()),
    );
    addTearDown(repository.dispose);

    return repository;
  }

  group('seed', () {
    test('page 1 is full and every kind is in the seed', () async {
      final repository = buildRepository();

      final firstPage = await repository.getNotes(page: 1);

      expect(firstPage.elements, hasLength(MockNoteScenarios.pageSize));
      expect(firstPage.countPages, greaterThan(1));
      expect(
        MockNoteScenarios.seed().map((note) => note.kind).toSet(),
        NoteKind.values.toSet(),
      );
    });

    test('filters by kind and query', () async {
      final repository = buildRepository();

      final links = await repository.getNotes(page: 1, kind: NoteKind.link);
      final matches = await repository.getNotes(page: 1, query: 'PASSPORT');

      expect(links.elements, isNotEmpty);
      expect(links.elements, everyElement(isA<LinkNote>()));
      expect(matches.elements.map((note) => note.title), [
        contains('passport'),
      ]);
    });
  });

  group('create flow', () {
    final requests = <NoteCreateRequest, TypeMatcher<Note>>{
      const NoteCreateRequest.task(title: 'Flow task'): isA<TaskNote>(),
      NoteCreateRequest.event(
        title: 'Flow event',
        startsAt: DateTime(2030, 5, 10, 9),
        endsAt: DateTime(2030, 5, 10, 10),
      ): isA<EventNote>(),
      NoteCreateRequest.memory(
        title: 'Flow memory',
        text: 'A good day',
        happenedOn: DateTime(2030, 5, 10),
      ): isA<MemoryNote>(),
      const NoteCreateRequest.checklist(
        title: 'Flow checklist',
        items: ['Milk', ' ', 'Bread'],
      ): isA<ChecklistNote>(),
      const NoteCreateRequest.link(
        title: 'Flow link',
        url: 'https://www.example.com/a',
      ): isA<LinkNote>(),
    };

    requests.forEach(
      (request, variant) => test(
        '${request.title} comes back as its variant, first on page 1',
        () async {
          final repository = buildRepository();

          final created = await repository.createNote(request);

          expect(
            created,
            variant.having((note) => note.title, 'title', request.title),
          );
          final firstPage = await repository.getNotes(page: 1);
          expect(firstPage.elements.first, created);
        },
      ),
    );

    test('a checklist drops blank lines; a link gets a preview', () async {
      final repository = buildRepository();

      final checklist = await repository.createNote(requests.keys.elementAt(3));
      final link = await repository.createNote(requests.keys.last);

      expect((checklist as ChecklistNote).items.map((item) => item.text), [
        'Milk',
        'Bread',
      ]);
      expect((link as LinkNote).preview?.host, 'example.com');
    });
  });

  group('change flow', () {
    test('setTaskDone marks the task done', () async {
      final repository = buildRepository();
      final task = await repository.createNote(
        const NoteCreateRequest.task(title: 'Flow task'),
      );

      final done = await repository.setTaskDone(task.id, isDone: true);

      expect((done as TaskNote).isDone, isTrue);
      expect((await repository.getNotes(page: 1)).elements.first, done);
    });

    test('setChecklistItemDone checks one item', () async {
      final repository = buildRepository();
      final checklist =
          await repository.createNote(
                const NoteCreateRequest.checklist(
                  title: 'Flow',
                  items: ['A', 'B'],
                ),
              )
              as ChecklistNote;

      final updated = await repository.setChecklistItemDone(
        checklist.id,
        checklist.items.first.id,
        isDone: true,
      );

      expect((updated as ChecklistNote).doneCount, 1);
    });

    test('setTaskDone on a missing id surfaces the backend 404', () {
      final repository = buildRepository();

      expect(
        repository.setTaskDone('missing-id', isDone: true),
        throwsA(
          isA<ServerException>().having(
            (exception) => exception.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('deleteNote removes the note', () async {
      final repository = buildRepository();
      final target = (await repository.getNotes(page: 1)).elements.first;

      await repository.deleteNote(target.id);

      final firstPage = await repository.getNotes(page: 1);
      expect(
        firstPage.elements.map((note) => note.id),
        isNot(contains(target.id)),
      );
    });
  });
}
