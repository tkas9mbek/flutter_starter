# Changelog

All notable changes to starter_toolkit will be documented in this file.

## [3.4.0] - 2026-12-18

### Changed
- **Breaking:** `Debouncer` moved from `utils/debouncer.dart` to `utils/form/debouncer.dart`

## [3.3.0] - 2026-12-14

Data-layer and helper fixes, upload progress and cleartext blocking. Contains breaking changes.

### Added
- MIT `LICENSE`
- `refreshBlocs()` — raises `refreshing` on every bloc, awaits the refresh and always clears the flags, also when a bloc is closed mid-refresh
- `PaginatedData.remove`, `removeWhere`, `update` and `map`
- `CleartextInterceptor` rejects `http://` requests unless the host is allowed
- `ErrorHandlingExecutor(rethrowUnexpected:)` overrides the build-mode default
- `starter_test_support` dev dependency for the shared HTTP fakes

### Changed
- **Breaking** for custom `ApiClient` implementations: `requestJson` takes an `onSendProgress` callback for POST, PUT and PATCH uploads
- **Breaking:** `data/exceptions/annotations.dart` is renamed to `data/exceptions/exception_ui_config.dart`
- **Breaking:** `capitalizeFirstLetter` is no longer declared in `string_formatting_functions.dart`; import `capitalize_first_letter.dart`
- **Breaking:** removed `MoneyConverters.numberFormat` (use `createNumberFormat()`)
- **Breaking:** removed `PrimitiveTypeConverters.nullableDataToDashedString` (use `nullableDateToDashedString`)
- **Breaking:** removed `data/client/api_response_type.dart` (`ApiResponseType`)
- **Breaking:** removed `utils/form/option_label_builders.dart` (`defaultOptionLabelBuilder`)
- In release builds an unexpected repository error is reported to `crashReporter` and thrown as `UnknownException` instead of `DevelopmentException`; debug builds rethrow it
- `ServerException` is retried only for no status, 408 or 5xx
- `removeSpaceAndSymbols` keeps letters of any script, not just Latin
- `DateTime.endOfDay` is the last microsecond of the day

### Fixed
- `AuthRefreshInterceptor` shares one refresh between concurrent 401s instead of refreshing once per queued request, and passes failures on to later interceptors
- The repository cache stores null results, shares one in-flight fetch and drops stale writes
- `RefreshableBloc.refreshing` no longer throws after `dispose()`
- `PaginatedData.fromApi` reads `perPage` from the page limit, and `reachedEnd` is right for an empty list
- `DioApiClient.requestStream` returns the response stream
- Date helpers are DST-safe; the "Today" label and the Russian month case are correct
- URL launch failures throw `UrlLaunchFailedException`, and message text is URL-encoded
- Phone (counts digits), URL and version validation
- Money and bool parsing, and image content types for uploads

## [3.2.0] - 2026-10-21

Version aligned with the app (`3.2.0`); no code changes in this package.

## [3.1.0] - 2026-10-19

Version aligned with the app (`3.1.0`), replacing the package-local 4.x numbering below; the 4.0.0 changes were already released with app `3.0.0`.

### Added
- `MockNetworkBehavior` (`data/mock/`) — shared latency and random-failure source for `Mock*DataSource` twins: `simulate()` waits then throws `InternalServerErrorException` at `failureRate`, `delay()` only waits, `chance(rate)` varies response shapes, `MockNetworkBehavior.instant()` for tests
- `CrashReporter` interface with `NoopCrashReporter` and `FirebaseCrashReporter` (`utils/crash/`) plus a global `crashReporter` (no-op until the app swaps it in after Firebase initializes); adds the `firebase_crashlytics` dependency

### Changed
- `AppException` subtypes implement `toString()` with their payload (`Server(statusCode: 502, message: ...)`, `Unknown(<error>)`), so logged errors keep their cause
- `AppErrorInterceptor` keeps the original error text in `DioException.message` when it replaces `error` with an `AppException`
- **Breaking**: `withRetry(maxRetries:)` / `RetryExecutor.maxRetries` renamed to `maxAttempts` (it counts total calls, first call included) and asserts `>= 1`
- `UnknownException.canRetry` is now `false`

## [4.0.0] - 2026-07-25

### Added
- `RepositoryCache` collaborator interface and `InMemoryRepositoryCache` — keyed
  TTL cache with lazy, sweep-on-write eviction; inject as an app-wide singleton

### Removed
- **Breaking**: `CachingExecutor` and the `withCaching()` extension — caching is
  no longer a decorator. Use the `RepositoryCache` collaborator instead

## [3.0.0] - 2026-07-08

### Added
- `RefreshableBloc` mixin (drives `MultiBlocRefreshIndicator`), `Debouncer`, `SemanticVersion`
- `ValidatableTextEditingController` with `validateAll` for single-field screens
- `saveAndValidateForm` — validates a FormBuilder form and scrolls to the first invalid field (replaces `focusOnInvalidStateField`)
- Expanded form validators (required, url, email, password, phone) and phone input formatters

### Changed
- **Breaking**: SDK `^3.12.0`; models regenerated for Freezed 3
- **Breaking**: `repository_executor.dart` no longer re-exports the executor files — import `raw_repository_executor.dart` and `repository_executor_extensions.dart` directly

## [2.1.0] - 2026-05-14

### Changed
- Updated package version to align with the main app `2.1.0` release
- Hardened API client interceptor error normalization and auth refresh behavior
- Preserved repository executor and utility APIs while improving release-readiness docs

## [2.0.0] - 2025-02-01

### Changed
- Updated to match main app version 2.0.0
- Improved code formatting and style consistency

### Maintained
- **Exception Handling System**
  - `AppException` sealed class hierarchy
  - `@ExceptionUiConfig` annotation for UI configuration
  - Type-safe exhaustive pattern matching
- **Repository Executor Pattern**
  - `RawRepositoryExecutor` base implementation
  - `ErrorHandlingExecutor` - Normalizes exceptions to `AppException`
  - `RetryExecutor` - Automatic retry with exponential backoff
  - `CachingExecutor` - Time-based caching with automatic cleanup
- **ApiClient Abstraction**
  - Type-safe generic HTTP methods
  - Interceptor support (auth refresh, error handling)
- **Utilities**
  - Date/time helpers (isToday, isTomorrow, isSameDay)
  - Form validators (phone, email, password, URL)
  - Input formatters and converters

## [1.0.0] - 2025-01-24

### Added
- Initial release with core utilities
- Exception handling infrastructure
- Repository executor decorators
- ApiClient abstraction
- Date/time and form utilities
