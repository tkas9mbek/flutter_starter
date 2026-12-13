# Request Logger

See every HTTP call of a dev or staging build inside the app. A Dio interceptor records each request, and a
screen lists them with their headers, bodies and timing. Credentials are redacted before anything is stored.

## Features

- Records request, response and error for every call, with timing and retries
- Redacts credentials and one-time codes before they reach memory
- List screen: newest first, live, search, filter by outcome, clear
- Details screen: `Request` and `Response` (or `Error`) tabs, copy a tab, copy the call as cURL
- A pill button for a banner, and a draggable floating pill for every screen; either one opens and closes the list
- An optional settings button in the list's top bar, for the host's own settings
- Keeps the newest 100 calls in memory; nothing is written to disk

## Installation

The package is a workspace member and a path dependency of the app:

```yaml
dependencies:
  request_logger:
    path: ./packages/request_logger
```

It depends on `dio`, `intl` and `starter_uikit`. The screens use the uikit theme, so the host app must provide
a `ThemeProvider` and `UikitLocalizer`.

## Usage

There is no barrel export; import the file you need.

### Wire the interceptor into Dio

Add it **last**, so it sees the final request and the mapped error. The app adds it only when
`env.showBanner` is true (`dev` and `mock`, never `prod`):

```dart
import 'package:request_logger/controller/request_logger.dart';

final requestLoggerInterceptors = env.showBanner
    ? [RequestLogger.dioInterceptor()]
    : const <Interceptor>[];

final dio = dioProvider.getDio(
  useToken: true,
  extraInterceptors: requestLoggerInterceptors,
);
```

A call that never goes through Dio is not listed. That includes every mock data source.

### Open the log

The dev menu has a `Request log` row and a `Floating log pill` switch. Both pills toggle the log: a tap opens the
list, the next tap on either pill closes it, and the pill shows a close icon while it is open. From your own code:

```dart
import 'package:request_logger/controller/request_logger.dart';
import 'package:request_logger/widget/request_logger_button.dart';

// A pill for a banner. It sits outside the router, so it needs the navigator key.
RequestLoggerButton(label: env.name, navigatorKey: navigatorKey);

// A draggable pill above every route, with a count of failed calls.
RequestLogger.instance.overlay.show(context, navigatorKey: navigatorKey);
RequestLogger.instance.overlay.dismiss();

// Without a pill. It shares the open list with both pills.
RequestLogger.instance.navigation.open(Navigator.of(context, rootNavigator: true));
RequestLogger.instance.navigation.close();
```

The app puts the button in `EnvironmentBannerStack`, in `lib/core/environment/ui/switcher/widget/`, which floats it
over the screen near the status bar.

### A settings button in the log

`onSettings` adds a settings button to the list's top bar; while it is null the button is hidden. It gets a context
under the host's `Navigator`. The app points it at the dev menu in `DataModule`, only when `env.showBanner` is true:

```dart
RequestLogger.instance.onSettings = env.showBanner ? DevMenuSheet.show : null;
```

### Redaction

`LogRedaction.standard()` is the default. It replaces these with `Hidden`:

| What | Hidden |
|---|---|
| Headers | `authorization`, `proxy-authorization`, `cookie`, `set-cookie` |
| Fields | `code`, `smsCode`, `otpCode`, `pinCode`, `confirmationCode`, `verificationCode`, `key` |
| Any name ending in | `token`, `password`, `secret`, `apiKey`, `otp`, `pin`, `privateKey`, `accessKey`, `signature`, `cvv`, `cvc`, `cardNumber`, `sessionId` |
| Any name containing | `password`, `secret` |
| Inside any text | `Bearer` and `Basic` credentials, JWTs |

Names match without regard to case, `-`, `_` or spaces. Fields are found at any depth, also in JSON text,
form-encoded text and query parameters. User info in a URL is hidden too.

To hide more, build your own logger and use its interceptor and screens:

```dart
final logger = RequestLogger(
  redaction: LogRedaction.standard().withHidden(
    headers: ['x-device-id'],
    fields: ['iin'],
    // also: suffixes, fragments
  ),
);

dio.interceptors.add(logger.interceptor);
RequestLoggerButton(label: 'log', navigatorKey: navigatorKey, logger: logger);
```

`LogRedaction.none()` stores everything as is. Use it only in tests of the capture itself.

### Other options

`RequestLogger(...)` also takes:

- `gate` (`RequestLogGate`): asked before every request. `always()`, `never()` or your own; a gate that throws
  counts as closed.
- `store` (`RequestLogStore`): default `InMemoryRequestLogStore` with capacity 100.
- `normalizer` (`RequestLogBodyNormalizer`): text is cut at 512K characters and nesting at 32 levels. `FormData` is
  shown as fields and file descriptions; binary and stream bodies are described, not stored.
- `strings` (`RequestLoggerStrings`): the screen texts, English by default.
- `clipboard` (`RequestLogClipboard`): where copied text goes.
- `onSettings`: the callback behind the list's settings button (see above); also settable later.

## Public API

| Class | File | Role |
|---|---|---|
| `RequestLogger` | `controller/request_logger.dart` | One log: interceptor, store, overlay, navigation, optional `onSettings`. `RequestLogger.instance` is the default |
| `RequestLogNavigation` | `controller/request_log_navigation.dart` | `RequestLogger.navigation`: `open`, `close`, `toggle` and `isOpen` for the list |
| `DioLogInterceptor` | `interceptor/dio_log_interceptor.dart` | The Dio `Interceptor`; needs a `store` |
| `LogRedaction` | `interceptor/log_redaction.dart` | What to hide |
| `RequestLogGate` | `gate/request_log_gate.dart` | Whether a request is logged |
| `RequestLogStore`, `InMemoryRequestLogStore` | `store/` | Where entries live |
| `RequestLogEntry`, `RequestLogRequest`, `RequestLogResponse`, `RequestLogError` | `data/` | One captured call and its parts |
| `RequestLogStatus` | `data/request_log_status.dart` | `sending`, `success`, `clientError`, `serverError`, `failed`, `noInternet`, `cancelled` |
| `RequestLogFilter` | `data/request_log_filter.dart` | `all`, `success`, `failed` (cancelled included), `pending` |
| `RequestLogBodyNormalizer` | `capture/request_log_body_normalizer.dart` | Makes a body safe to store and cuts it |
| `RequestLoggerStrings` | `strings/request_logger_strings.dart` | Screen texts and screen-reader labels |
| `RequestLogClipboard`, `SystemRequestLogClipboard` | `copy/` | Where copied text goes |
| `RequestLogCurlBuilder` | `copy/request_log_curl_builder.dart` | An entry as a cURL command |
| `RequestLogListScreen`, `RequestLogDetailsScreen` | `screen/` | The two screens |
| `RequestLoggerButton` | `widget/request_logger_button.dart` | Pill that toggles the list |
| `RequestLoggerOverlay`, `RequestLoggerDraggablePill` | `overlay/` | The floating pill |

## Development

```bash
cd packages/request_logger
fvm flutter test
```

The tests need no network: they run against the fake Dio adapter from
[`starter_test_support`](../starter_test_support/lib/fake_http_client_adapter.dart).

## Related Packages

- **starter_uikit**: theme tokens and widgets used by the screens
- **starter_toolkit**, **starter_test_support**: dev dependencies, tests only

## License

Private package for internal use.
