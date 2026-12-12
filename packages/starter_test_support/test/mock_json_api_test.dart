import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_test_support/mock_json_api.dart';
import 'package:starter_test_support/recorded_request.dart';
import 'package:starter_toolkit/data/client/http_method.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/data/model/title_item.dart';

Future<TitleItem> _getItem(MockJsonApi api) => api.apiClient.requestJson(
  method: HttpMethod.get,
  path: '/items/7',
  fromJson: TitleItem.fromJson,
);

Matcher _dioErrorWith(Matcher error) =>
    isA<DioException>().having((e) => e.error, 'error', error);

void main() {
  late MockJsonApi api;

  setUp(() => api = MockJsonApi());

  group('reply', () {
    test('runs the real fromJson on the raw JSON', () async {
      api.reply('/items/7', {'id': '7', 'title': 'Groceries'});

      expect(await _getItem(api), TitleItem(id: '7', title: 'Groceries'));
    });

    test('records method, relative path, query and wire-JSON body', () async {
      api.reply('/items', {'title': 'Saved'}, method: HttpMethod.post);

      await api.apiClient.requestJson(
        method: HttpMethod.post,
        path: '/items',
        queryParameters: {'draft': 'true'},
        body: TitleItem(id: '1', title: 'Saved'),
        fromJson: TitleItem.fromJson,
      );

      expect(api.requests, [
        isA<RecordedRequest>()
            .having((r) => r.method, 'method', HttpMethod.post)
            .having((r) => r.path, 'path', '/items')
            .having((r) => r.query, 'query', {'draft': 'true'})
            .having((r) => r.body, 'body', {'title': 'Saved', 'id': '1'}),
      ]);
    });

    test('answers only the method it was registered for', () async {
      api.reply('/items/7', {'title': 'Posted'}, method: HttpMethod.post);

      await expectLater(
        _getItem(api),
        throwsA(_dioErrorWith(isA<StateError>())),
      );
    });
  });

  group('fail', () {
    test('throws a bad-response DioException with the status', () async {
      api.fail('/items/7', statusCode: 404);

      await expectLater(
        _getItem(api),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'status', 404),
        ),
      );
    });

    test('with mapErrors the error is the AppException', () async {
      api = MockJsonApi(mapErrors: true)
        ..fail('/items/7', statusCode: 404, errorBody: {'message': 'Gone'});

      await expectLater(
        _getItem(api),
        throwsA(
          _dioErrorWith(
            isA<ServerException>()
                .having((e) => e.statusCode, 'statusCode', 404)
                .having((e) => e.message, 'message', 'Gone'),
          ),
        ),
      );
    });
  });

  test('replyInTurn answers in order and repeats the last turn', () async {
    api.replyInTurn('/items/7', [
      {'title': 'a'},
      {'title': 'b'},
    ]);

    final titles = [
      for (var call = 0; call < 3; call++) ...[(await _getItem(api)).title],
    ];

    expect(titles, ['a', 'b', 'b']);
  });

  test('hold keeps the call pending until completed', () async {
    api.reply('/items/7', {'title': 'Held'});
    final gate = api.hold('/items/7');
    TitleItem? result;

    final call = _getItem(api).then((item) => result = item);
    await pumpEventQueue();

    expect(result, isNull);
    expect(api.requests, hasLength(1), reason: 'a held call is recorded');

    gate.complete();
    await call;

    expect(result?.title, 'Held');
  });

  group('unmatched route', () {
    test(
      'fails with a StateError naming method and path',
      () => expectLater(
        _getItem(api),
        throwsA(
          _dioErrorWith(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('GET /items/7'),
            ),
          ),
        ),
      ),
    );

    test('keeps the StateError with mapErrors', () async {
      api = MockJsonApi(mapErrors: true);

      await expectLater(
        _getItem(api),
        throwsA(_dioErrorWith(isA<StateError>())),
      );
    });
  });

  test('reset drops replies and recorded requests', () async {
    api.reply('/items/7', {'title': 'Old'});
    await _getItem(api);

    api.reset();

    expect(api.requests, isEmpty);
    await expectLater(_getItem(api), throwsA(_dioErrorWith(isA<StateError>())));
  });
}
