import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_logger/capture/request_log_body_normalizer.dart';

void main() {
  const normalizer = RequestLogBodyNormalizer();

  test('keeps JSON-safe values and parses JSON text into a tree', () {
    expect(normalizer.normalize({'a': 1, 'b': true}), {'a': 1, 'b': true});
    expect(normalizer.normalize('{"a": [1, 2]}'), {
      'a': [1, 2],
    });
    expect(normalizer.normalize('plain text'), 'plain text');
    expect(normalizer.normalize(null), isNull);
  });

  test('describes FormData by its fields and file names', () {
    final form = FormData()
      ..fields.addAll(const [
        MapEntry('title', 'Report'),
        MapEntry('tag', 'a'),
        MapEntry('tag', 'b'),
      ])
      ..files.add(
        MapEntry(
          'file',
          MultipartFile.fromBytes([1, 2, 3], filename: 'report.pdf'),
        ),
      );

    final normalized = normalizer.normalize(form)! as Map<String, Object?>;

    expect(normalized['fields'], {
      'title': 'Report',
      'tag': ['a', 'b'],
    });
    expect(normalized['files'], [containsPair('filename', 'report.pdf')]);
    expect(normalized['files'], [containsPair('key', 'file')]);
    expect(normalized['files'], [containsPair('length', 3)]);
  });

  test(
    'describes bytes by their length',
    () => expect(normalizer.normalize(Uint8List(42)), '<42 bytes binary>'),
  );

  test('describes a stream without reading it', () {
    final controller = StreamController<List<int>>();
    // close() without a listener never completes, so it is not awaited.
    addTearDown(() => unawaited(controller.close()));

    final normalized = normalizer.normalize(
      controller.stream,
      contentType: 'application/octet-stream',
      contentLength: 10,
    );

    expect(normalized, startsWith('<'));
    expect(normalized, contains('application/octet-stream'));
    expect(normalized, contains('10 bytes'));
    expect(controller.hasListener, isFalse);
  });

  test('truncates text over the limit with a marker', () {
    const small = RequestLogBodyNormalizer(maxTextLength: 10);

    final truncated = small.truncate('x' * 25);

    expect(truncated, startsWith('x' * 10));
    expect(truncated, endsWith('<truncated, 25 characters in total>'));
    expect(small.truncate('short'), 'short');
  });

  test('truncates a large map as its JSON text', () {
    const small = RequestLogBodyNormalizer(maxTextLength: 10);

    expect(
      small.truncate({'key': 'a long value'}),
      endsWith('<truncated, 22 characters in total>'),
    );
  });

  test('cuts nesting deeper than the depth limit', () {
    const shallow = RequestLogBodyNormalizer(maxDepth: 2);

    expect(
      shallow.normalize({
        'a': {
          'b': {'c': 1},
        },
      }),
      {
        'a': {
          'b': {'c': '<nested deeper than 2 levels>'},
        },
      },
    );
  });

  test('uses toJson of a model and toString of a readable object', () {
    expect(normalizer.normalize(_JsonModel()), {'id': 7});
    expect(normalizer.normalize(Uri.parse('https://a.test')), 'https://a.test');
  });

  group('never throws', () {
    test(
      'an unencodable object is described by its type',
      () => expect(
        normalizer.normalize(_Opaque()),
        '<_Opaque: not representable>',
      ),
    );

    test(
      'an object whose toString throws is described by its type',
      () => expect(
        normalizer.normalize(_ThrowingToString()),
        '<_ThrowingToString: not representable>',
      ),
    );

    test('a truncation of an unencodable value returns it unchanged', () {
      final value = [_Opaque()];

      expect(normalizer.truncate(value), same(value));
    });
  });
}

class _JsonModel {
  Map<String, Object?> toJson() => {'id': 7};
}

class _Opaque {}

class _ThrowingToString {
  @override
  String toString() => throw StateError('no text');
}
