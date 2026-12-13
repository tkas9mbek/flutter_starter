# Networking

The app has two Dio clients: one that sends the token and one that does not. Both are built by
[`DioProvider`](../../lib/core/data/dio_provider.dart) and registered in
[`DataModule`](../../lib/core/di/data_module.dart). Data sources never touch Dio; they use `ApiClient`.

## 1. The two clients

| Registration | Built with | Use it for |
|---|---|---|
| `getIt<ApiClient>()` | `getDio(useToken: true)` | Calls that need a signed-in user |
| `getIt<ApiClient>(instanceName: InstanceNames.unauthorized)` | `getDio(useToken: false)` | Login, registration and other calls made before sign-in |

The feature module picks one when it builds the `Api*DataSource`. See `AuthModule` for both.

## 2. Interceptor order

Dio runs interceptors in the order they were added, for requests and for errors alike.

| # | Interceptor | Client | What it does |
|---|---|---|---|
| 1 | `CleartextInterceptor` | both | Rejects `http://` with a `DevelopmentException` before anything is sent |
| 2 | `StoredTokenInterceptor` (wired in `DataModule`) | token | Adds `Authorization: Bearer <token>`. A header the caller set wins. No stored token: logs out and rejects with `UnauthorizedException` |
| 3 | `AuthRefreshInterceptor` | token | Refreshes the token on a 401 and replays the request. **Not installed today**, see section 3 |
| 4 | `AppErrorInterceptor` | both | Puts an `AppException` into `DioException.error` |
| 5 | Request logger | both | Added only when `AppEnvironment.showBanner` is true. Runs last, so it logs the final headers and the mapped error |

`ErrorHandlingExecutor` then unwraps `DioException.error` in the repository, so a BLoC catches `AppException`.
See [exception_handling.md](exception_handling.md).

## 3. Token refresh is off

`DioProvider` adds `AuthRefreshInterceptor` only when it gets a `tryRefreshToken` callback. `DataModule` passes
none. So a 401 from the server reaches the BLoC as `UnauthorizedException`, and nothing signs the user out.

To turn it on:

1. Pass `tryRefreshToken` to `DioProvider` in `DataModule`. It should call the refresh endpoint through the
   `unauthorized` client and store the new token. A replayed request is signed again with that token.
2. Test with an expired token and two requests in flight. They should share one refresh.

## 4. Plain HTTP and local backends

`CleartextInterceptor` allows no plain-HTTP host by default, and `getDio` has no parameter for the list. To
call a local backend over `http://`, name its host where the interceptor is added in `dio_provider.dart`:

```dart
dio.interceptors.add(const CleartextInterceptor(allowedHosts: {'localhost'}));
```

The platform may block plain HTTP too (Android network security config, iOS App Transport Security).

## 5. Debug proxy

Send traffic through Charles or Proxyman with a build-time switch:

```bash
fvm flutter run --dart-define=HTTP_PROXY=192.168.1.10:8888
```

It works in debug builds only and accepts the proxy's certificate. Profile and release builds ignore it.
See [`dio_proxy.dart`](../../lib/core/data/dio_proxy.dart).

## 6. Base URLs and timeouts

Both live in [`core_consts.dart`](../../lib/core/global/core_consts.dart). The URLs are `example.com`
placeholders. A dev-menu switch to an environment that still uses one is refused in every build, before anything
changes (`EnvironmentRepository.changeEnvironment`); `DataModule` also asserts it in debug builds, for an
environment stored earlier.

**Do now:** replace `prodBaseUrl` and `devBaseUrl`, then run the app in the dev environment and check the
request log for your host.
