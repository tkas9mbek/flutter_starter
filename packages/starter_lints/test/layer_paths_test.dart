import 'package:starter_lints/src/layer_paths.dart';
import 'package:test/test.dart';

void main() {
  group('libFolders', () {
    test('returns the folders below the last lib/', () {
      expect(libFolders('/app/lib/features/task/ui/screen/task_screen.dart'), [
        'features',
        'task',
        'ui',
        'screen',
      ]);
    });

    test('uses the last lib/ when the path has several', () {
      expect(
        libFolders('/repo/lib/packages/toolkit/lib/data/client/api.dart'),
        ['data', 'client'],
      );
    });

    test('returns an empty list for a file directly in lib/', () {
      expect(libFolders('/app/lib/main.dart'), isEmpty);
    });

    test('returns null outside lib/', () {
      expect(libFolders('/app/test/features/task_test.dart'), isNull);
    });
  });

  group('sourceFolders', () {
    test('returns the folders below lib/', () {
      expect(sourceFolders('/data/ci/app/lib/features/note/ui/x.dart'), [
        'features',
        'note',
        'ui',
      ]);
    });

    test('falls back to the folders below test/', () {
      expect(sourceFolders('/theme/app/test/widgets/x_test.dart'), ['widgets']);
    });

    test('returns null outside lib/ and test/', () {
      expect(sourceFolders('/app/tool/x.dart'), isNull);
    });
  });

  group('isTwinFile', () {
    test('is true under a mock folder', () {
      expect(
        isTwinFile('/app/lib/features/task/data/mock/task_source.dart'),
        isTrue,
      );
    });

    test('is true for mock_ and fake_ file names', () {
      expect(isTwinFile('/app/lib/data/mock_task_data_source.dart'), isTrue);
      expect(isTwinFile('/app/lib/data/fake_task_data_source.dart'), isTrue);
    });

    test('is false for a regular file', () {
      expect(isTwinFile('/app/lib/data/api_task_data_source.dart'), isFalse);
    });

    test('is false for a mock folder outside lib/', () {
      expect(isTwinFile('/app/test/mock/task_source.dart'), isFalse);
    });
  });

  group('isGeneratedOrTest', () {
    for (final path in [
      '/app/lib/a.g.dart',
      '/app/lib/a.freezed.dart',
      '/app/lib/a.gr.dart',
      '/app/lib/a.config.dart',
      '/app/test/a_test.dart',
    ]) {
      test('is true for $path', () {
        expect(isGeneratedOrTest(path), isTrue);
      });
    }

    test('is false for a hand-written source file', () {
      expect(
        isGeneratedOrTest('/app/lib/features/task/a_config.dart'),
        isFalse,
      );
    });
  });

  group('isIgnoredForFile', () {
    test('matches a bare rule name', () {
      expect(
        isIgnoredForFile(
          '// ignore_for_file: class_size_warning\n',
          'class_size_warning',
        ),
        isTrue,
      );
    });

    test('matches a rule name followed by a reason', () {
      expect(
        isIgnoredForFile(
          '// ignore_for_file: class_size_warning — single visitor\n',
          'class_size_warning',
        ),
        isTrue,
      );
    });

    test('matches every rule in a list followed by a reason', () {
      const source =
          '// ignore_for_file: prefer_arrow_except_build, class_size_warning — '
          'reason with commas, and colons: too\n';

      expect(isIgnoredForFile(source, 'prefer_arrow_except_build'), isTrue);
      expect(isIgnoredForFile(source, 'class_size_warning'), isTrue);
    });

    test('does not match a word that only appears in the reason', () {
      const source =
          '// ignore_for_file: prefer_arrow_except_build — unlike '
          'class_size_warning, this, one: stays\n';

      expect(isIgnoredForFile(source, 'class_size_warning'), isFalse);
    });

    test('does not match a rule named after a comma inside the reason', () {
      const source =
          '// ignore_for_file: prefer_arrow_except_build — see, '
          'class_size_warning\n';

      expect(isIgnoredForFile(source, 'class_size_warning'), isFalse);
    });

    test('matches type=lint', () {
      expect(
        isIgnoredForFile(
          '// ignore_for_file: type=lint\n',
          'class_size_warning',
        ),
        isTrue,
      );
    });

    test('reads every ignore_for_file comment in the file', () {
      const source =
          '// ignore_for_file: prefer_arrow_except_build\n'
          'import "a.dart";\n'
          '// ignore_for_file: class_size_warning — reason\n';

      expect(isIgnoredForFile(source, 'class_size_warning'), isTrue);
    });

    test('ignores a line-level ignore and other rules', () {
      const source =
          '// ignore: class_size_warning\n'
          '// ignore_for_file: class_size_warning_extra\n';

      expect(isIgnoredForFile(source, 'class_size_warning'), isFalse);
    });

    test('is false for a file without ignores', () {
      expect(isIgnoredForFile('class A {}\n', 'class_size_warning'), isFalse);
    });
  });
}
