# Changelog

All notable changes to request_logger will be documented in this file.

## [0.2.0] - 2026-12-14

A rewrite of the capture and storage layer, with wider redaction and a list you can search, filter and open from a floating pill. Contains breaking changes.

### Added
- MIT `LICENSE`
- `RequestLogger` instances with their own store and interceptor; configurable `gate`, `normalizer`, `strings` (`RequestLoggerStrings`), `clipboard`, `redaction`, `store` and `onSettings`
- `LogRedaction` (`standard()`, `withHidden()`, `none()`)
- List search by URL, method or status text, and an all / success / failed / pending filter
- "Copy cURL" on the details screen (single-quote safe; redacted values stay redacted)
- `RequestLogger.overlay`: a draggable pill, kept inside the safe area, with a failed-call badge
- `RequestLogger.navigation`: `open`, `close`, `toggle` and `isOpen` for the list
- `RequestLogger.onSettings` shows a settings action in the log's top bar

### Changed
- **Breaking:** removed `HttpLogManager`; entries live in a `RequestLogStore` (`InMemoryRequestLogStore`, 100 entries instead of 50)
- **Breaking:** removed `HttpBean`, `HttpRequestBean`, `HttpResponseBean` and `HttpErrorBean`; one call is an immutable `RequestLogEntry`
- **Breaking:** `RequestStatus` is replaced by `RequestLogStatus` (`sending`, `success`, `clientError`, `serverError`, `failed`, `noInternet`, `cancelled`)
- **Breaking:** `DioLogInterceptor` requires a `store` and extends `Interceptor`; `hiddenHeaders` / `hiddenFields` still work and add to `LogRedaction`
- **Breaking:** `LogRedactor` takes a `LogRedaction`; `headers`, `fields` and `body` are renamed to `redactHeaders`, `redactFields` and `redactBody`
- **Breaking:** `RequestLogDetailsScreen` and `RequestLogListItem` take `entry` instead of `log`
- `RequestLogger.dioInterceptor()` returns the shared interceptor of `RequestLogger.instance`
- A much wider default hidden set: cookie and proxy headers, one-time codes, keys, card and session values, names matched case-insensitively ignoring `-`, `_` and spaces, by exact name, suffix or fragment, at any depth, in JSON and form-encoded text, URL query and user info, error text, and bearer tokens and JWTs in any text
- A retried request is logged as its own entry; log ids no longer come from `options.hashCode`
- The pills toggle the log and share its open state, so either one closes the log and any screen over it; the button and list rows use `AppTapArea`

### Fixed
- Form data, binary, stream and oversized bodies are normalized before they are stored, and a failing capture never blocks the request
- Cancelled calls fall under Failed
- The details screen updates live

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
