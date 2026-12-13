import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter/features/note/data/mock/mock_attachment_picker_data_source.dart';
import 'package:starter/features/note/domain/note_data_source.dart';
import 'package:starter/features/note/domain/note_repository.dart';
import 'package:starter/features/note/model/note.dart';
import 'package:starter/features/note/model/note_create_request.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/paginated_list_items.dart';
import 'package:starter_toolkit/data/repository_cache/in_memory_repository_cache.dart';
import 'package:starter_toolkit/data/repository_executor/raw_repository_executor.dart';
import 'package:starter_toolkit/data/repository_executor/repository_executor_extensions.dart';

import '../model/note_mock_models.dart';

// T1 exception: the repository has its own logic (two executors, a cache and
// the change stream), so it gets a test beyond the feature flow.
class _MockNoteDataSource extends Mock implements NoteDataSource {}

const _request = NoteCreateRequest.task(title: 'Renew passport');
const _url = 'https://example.com';

void main() {
  setUpAll(() => registerFallbackValue(_request));

  late _MockNoteDataSource dataSource;
  late NoteRepository repository;

  setUp(() {
    dataSource = _MockNoteDataSource();
    // The chains NoteModule builds, with no wait between retries.
    final base = const RawRepositoryExecutor().withErrorHandling();
    repository = NoteRepository(
      readExecutor: base.withRetry(maxAttempts: 3, retryDelay: Duration.zero),
      writeExecutor: base,
      cache: InMemoryRepositoryCache(),
      dataSource: dataSource,
      attachmentPicker: MockAttachmentPickerDataSource(),
    );
  });

  tearDown(() => repository.dispose());

  group('retry', () {
    test('a read that fails twice succeeds on the third call', () async {
      final page = PaginatedListItems<Note>(
        pageLimit: 10,
        countItems: 1,
        countPages: 1,
        elements: [NoteMockModels.task],
      );
      var calls = 0;
      when(() => dataSource.getNotes(page: 1)).thenAnswer((_) async {
        calls++;
        if (calls < 3) {
          throw const NoInternetException();
        }

        return page;
      });

      final result = await repository.getNotes(page: 1);

      expect(result, page);
      verify(() => dataSource.getNotes(page: 1)).called(3);
    });

    test('a write that fails is not retried', () async {
      when(
        () => dataSource.createNote(any()),
      ).thenThrow(const NoInternetException());

      await expectLater(
        repository.createNote(_request),
        throwsA(isA<NoInternetException>()),
      );
      verify(() => dataSource.createNote(any())).called(1);
    });
  });

  group('link preview cache', () {
    setUp(
      () => when(
        () => dataSource.getLinkPreview(_url),
      ).thenAnswer((_) async => NoteMockModels.linkPreview),
    );

    test('a second read is served from the cache', () async {
      await repository.getLinkPreview(_url);
      final result = await repository.getLinkPreview(_url);

      expect(result, NoteMockModels.linkPreview);
      verify(() => dataSource.getLinkPreview(_url)).called(1);
    });

    test('refreshLinkPreview fetches again', () async {
      await repository.getLinkPreview(_url);
      await repository.refreshLinkPreview(_url);

      verify(() => dataSource.getLinkPreview(_url)).called(2);
    });
  });

  group('changes', () {
    final note = NoteMockModels.task;
    final writes = <String, Future<Object?> Function(NoteRepository)>{
      'createNote': (repository) => repository.createNote(_request),
      'deleteNote': (repository) => repository.deleteNote('1'),
      'setTaskDone': (repository) => repository.setTaskDone('1', isDone: true),
      'setChecklistItemDone': (repository) =>
          repository.setChecklistItemDone('4', 'i3', isDone: true),
    };

    void stubWrites(Future<Note> Function() answer) {
      when(() => dataSource.createNote(any())).thenAnswer((_) => answer());
      when(() => dataSource.deleteNote('1')).thenAnswer((_) => answer());
      when(
        () => dataSource.setTaskDone('1', isDone: true),
      ).thenAnswer((_) => answer());
      when(
        () => dataSource.setChecklistItemDone('4', 'i3', isDone: true),
      ).thenAnswer((_) => answer());
    }

    writes.forEach((name, write) {
      test('$name announces a change', () async {
        stubWrites(() async => note);
        final announced = expectLater(repository.changes, emits(anything));

        await write(repository);

        await announced;
      });

      test('a failed $name announces nothing', () async {
        stubWrites(() async => throw const NoInternetException());
        var announced = false;
        final subscription = repository.changes.listen((_) => announced = true);
        addTearDown(subscription.cancel);

        await expectLater(
          write(repository),
          throwsA(isA<NoInternetException>()),
        );
        await Future<void>.delayed(Duration.zero);

        expect(announced, isFalse);
      });
    });
  });
}
