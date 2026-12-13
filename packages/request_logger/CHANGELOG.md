# Changelog

All notable changes to request_logger will be documented in this file.

## [0.2.0] - 2026-12-13

### Added
- Search by URL, method or status text, an all / success / failed / pending filter and a "Copy cURL" action (single-quote safe; redacted values stay redacted); the button and list rows use `AppTapArea`
- `RequestLogger.overlay` shows a draggable pill (clamped to the safe area, failed-call badge) that opens and closes the log; the dev menu has a "Floating log pill" switch
- Optional `RequestLogger.onSettings` shows a settings action in the log's top bar

### Changed
- **Breaking**: `HttpLogManager`, the `Http*Bean` classes and `RequestStatus` are replaced by an immutable `RequestLogEntry`, `RequestLogStatus` and a `RequestLogStore` (`InMemoryRequestLogStore`, 100 entries) with a `RequestLogGate`; `RequestLogger` is an instance, `RequestLogger.dioInterceptor()` and `RequestLoggerButton` are unchanged
- A retried request is logged as its own entry; log ids no longer come from `options.hashCode`; form data, binary, stream and oversized bodies are normalized before they are stored, and a failing capture never blocks the request
- Redaction matches names case-insensitively, ignoring `-` and `_`, by exact name or suffix (`password`, `token`, `secret`, `apiKey`, `otp`, `pin`), at any map and list depth; JSON and form-urlencoded string bodies are parsed; bearer and JWT fragments in text are masked; secrets in the URL query are hidden on request, response and error
- Configured through `LogRedaction` (`LogRedaction.standard()` by default); the `hiddenHeaders` / `hiddenFields` constructor parameters still work
- The banner pill toggles the log and shares its open state with the floating pill through `RequestLogger.navigation`, so either one closes the log and any screen over it
- `LogRedactor` methods are renamed to verbs

### Fixed
- Wider redaction (name fragments, more fields, URL user info, the URL inside error text); cancelled calls fall under Failed; the details screen updates live

## [0.1.0] - 2026-10-08

First release, shipped with app `3.1.0`.

### Added
- `DioLogInterceptor` and `RequestLogger.dioInterceptor()` — capture every request, response and error into an in-memory `HttpLogManager` (50 newest calls)
- `LogRedactor` — hides configured header and body-field names (`authorization`, `refreshToken`, `accessToken`, `authToken` by default) before capture
- `RequestLogListScreen` with a `StatusPill` per call colored by HTTP status class (2xx success, 4xx warning, 5xx or no response error), and `RequestLogDetailsScreen` with `Request` and `Response` / `Error` tabs and copy-to-clipboard
- `RequestLoggerButton` — flat pill that opens the list through the app's `navigatorKey`; optional `color` (defaults to `theme.warning`)
- Error logs show the error type, message and server response body, and keep the original Dio cause when behind `AppErrorInterceptor`
- Interceptor, redaction and UI tests under `test/`

### Changed
- Screens and the button are styled with the flat `starter_uikit` tokens (`AppRadii`, `StatusPill`, `theme.accent`, `onStatus`)
