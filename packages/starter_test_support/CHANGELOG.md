# Changelog

All notable changes to starter_test_support will be documented in this file.

## [0.1.0] - 2026-12-14

First release: the test fakes and helpers shared by the app and the packages.

### Added
- MIT `LICENSE`
- `FakeHttpClientAdapter`, `jsonBody` and `fakeDio` (moved here from the `starter_toolkit` test support folder)
- `MockJsonApi` and `RecordedRequest`: a real `DioApiClient` over raw JSON replies, with held and in-turn replies and optional `AppErrorInterceptor` mapping
- `settle`, `FieldEditor` and `dispatchTwiceWhileHeld` for widget and BLoC tests
