# Starter Test Support

Test fakes and helpers shared by the app and the package tests: a fake HTTP adapter for Dio, a JSON API mock
that runs the real client, and widget and BLoC test helpers.

## Features

- **HTTP fakes**: `FakeHttpClientAdapter`, `jsonBody` and `fakeDio` answer Dio requests without a network
- **JSON API mock**: `MockJsonApi` runs a real `DioApiClient` against raw JSON replies and records each request
- **Widget tests**: `settle` pumps a fixed number of frames; `FieldEditor` edits a text field the way a keyboard does
- **BLoC tests**: `dispatchTwiceWhileHeld` sends an event again while the first one is still running

## Installation

This is a dev-only package: list it under `dev_dependencies`, never under `dependencies`.

```yaml
dev_dependencies:
  starter_test_support:
    path: packages/starter_test_support
```

In this repository it is a workspace member, so the app and the packages list it as a bare
`starter_test_support:` entry.

It depends on `flutter_test`, `bloc`, `dio` and `starter_toolkit`.

## Usage

There is no barrel export; import the file you need.

### Fake HTTP Adapter

```dart
import 'package:starter_test_support/fake_http_client_adapter.dart';

final adapter = FakeHttpClientAdapter((options) async => jsonBody({'id': '1'}));
final dio = fakeDio(adapter, interceptors: [const AppErrorInterceptor()]);

await dio.get<Object?>('/users/1');

expect(adapter.requests.single.path, '/users/1');
```

The responder may throw to simulate a transport failure. `jsonBody(data, statusCode: 404)` builds an error reply.

### MockJsonApi

A real `DioApiClient` whose adapter answers routes with raw JSON, so a data source's `fromJson`/`toJson` run for
real. Routes match method and path (the method defaults to `GET`).

```dart
import 'package:starter_test_support/mock_json_api.dart';

final api = MockJsonApi(mapErrors: true);
api.reply('/tasks', [taskJson]);
api.reply('/tasks', taskJson, method: HttpMethod.post, statusCode: 201);
api.fail('/tasks/1', statusCode: 404);

final dataSource = ApiTaskDataSource(api.apiClient);
await dataSource.getTasks();

expect(api.requests.single.path, '/tasks');
```

| Member | Does |
|---|---|
| `MockJsonApi(baseUrl:, mapErrors:)` | `mapErrors` adds `AppErrorInterceptor`, so a failure carries the `AppException` a repository would see |
| `apiClient`, `dio` | The client to hand to a data source, and its `Dio` |
| `reply(path, json, method:, statusCode:)` | Fixed answer for a route |
| `fail(path, method:, statusCode:, errorBody:)` | Error answer, 500 by default |
| `replyInTurn(path, turns, method:)` | Answers successive calls with `turns` in order, then repeats the last one |
| `hold(path, method:)` | Returns a `Completer`; the next matching call waits until it completes |
| `requests` | `RecordedRequest`s (`method`, `path`, `query`, `body`) in arrival order |
| `reset()` | Fresh `dio` and `apiClient`, no replies, no recorded requests |

A request with no reply throws a `StateError` that names the method and path (wrapped in a `DioException`).

### Widget and BLoC Helpers

```dart
import 'package:starter_test_support/dispatch_twice_while_held.dart';
import 'package:starter_test_support/field_editor.dart';
import 'package:starter_test_support/settle.dart';

// Use instead of pumpAndSettle: shimmers and loaders never stop animating
await settle(tester); // one pump plus `frames` (default 2) pumps of 400 ms

// Real keyboard-style edits, so input formatters see each change
final editor = FieldEditor(tester, find.byType(AppTextField));
await editor.type('9001234567');
await editor.setCaret(2);
await editor.backspace();
expect(editor.text, expected);

// The second event arrives while the first call is held
final held = api.hold('/tasks', method: HttpMethod.post);
await dispatchTwiceWhileHeld(bloc, event, held.complete);
```

`FieldEditor` also has `focus`, `select`, `paste`, `deleteForward`, `clear` and `selection`. Its finder must
match the field or a widget containing exactly one `EditableText`.

## Development

```bash
cd packages/starter_test_support
fvm flutter test
```

## Related Packages

- **starter_toolkit**: the `DioApiClient`, `HttpMethod` and `AppErrorInterceptor` behind `MockJsonApi`
- **request_logger**, **starter_toolkit**: use these fakes in their tests

## License

Private package for internal use.
