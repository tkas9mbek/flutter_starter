# Testing Guide

> **Philosophy:** test the layers that contain *logic*, and lean on the **no-mock vertical slice** for everything else. Each data source ships as an `Api*DataSource` and a `Mock*DataSource` twin behind `mockOrProd`. Feature-flow tests wire the twin (built with `const MockNetworkBehavior.instant()`): no network stack, yet the real bloc/repository/executor wiring is proven. The `Api*DataSource` contract (method, path, body, `fromJson`) is locked separately, once per data source (§5.1, §5.4). Prioritise coverage-per-unit-of-effort, not a coverage percentage.

**The most coverage-dense test is the feature-flow slice (#4)**: one run lights up the bloc, the executor, the repository's delegation and the twin's happy path with nothing stubbed. It is the **backbone alongside the bloc test (#2)** and is **mandatory per feature**. Spend less on narrow mock-heavy tests that mostly cover generated code, more on the slice that proves real wiring.

## 1. The test types

| # | Type | Tests a layer with… | What it covers | What it can't | Effort |
|---|------|---------------------|----------------|---------------|--------|
| 1 | **Model serialization** | mapping | real `fromJson`/`toJson` **exercised on the way** through the `Api*DataSource` test (§5.1); standalone only for enum/`@JsonKey` defaults no DS reaches | vanity round-trips, logic, UI | XS |
| 2 | **BLoC unit** *(backbone)* | logic | every event→state transition, repo calls, error→failure (with an *immediately-throwing* repo) | retry *timing* (that's #3), rendering, wiring | S |
| 3 | **Repository executor** *(central)* | logic | error mapping, retry/backoff timing, cache TTL — once, for all repos | per-feature behaviour | S |
| 4 | **Feature-flow** *(backbone, integration)* | thin glue | `BLoC → Repository → MockDataSource` end-to-end — **happy path + one error branch** | API contracts, pixels | M |
| 5 | **Widget smoke** *(data-driven)* | rendering | a table of `(widget, state)` pairs builds without throwing; l10n keys exist; nullable branches render | exact pixels, deep behaviour | S |
| 6 | **DI graph smoke** | wiring | every registered type resolves from GetIt | logic, UI | XS |

**Do NOT write per-repository unit tests.** A repository is a thin facade (`getX() => _executor.execute(_ds.getX)`); a unit test only re-asserts delegation. Delegation is proven *transitively* by the feature-flow test (#4), and the only real repo-layer logic, the executor decorators, is tested **once, centrally (#3)**. Add a repository test only when a repo gains real logic (coordinates several data sources, merges/transforms results, owns cache keys), as `NoteRepository` does (`test/features/note/data/note_repository_test.dart`).

## 2. What each feature must have (the policy)

Replace "aim for 100%" with a per-feature checklist:

- ✅ **One feature-flow test per feature (#4)** — real BLoC → real Repo → real `Mock*DataSource`, **happy path + one failure-state assertion**. This is the backbone; it closes the delegation blind spot for *every* feature, not just critical ones.
- ✅ **One BLoC unit test per bloc/cubit (#2)** — success, empty, failure for every event.
- ✅ **A data-driven widget smoke (#5)** covering each reused widget and param-only screen in its key states (currently one app-wide table in `test/uikit/uikit_widgets_smoke_test.dart`).
- ✅ The feature's blocs **appear in the DI graph smoke test (#6)** (`test/core/di_graph_test.dart`).
- ✅ **Model test (#1) only** for non-trivial mapping (enums, `@JsonKey` defaults, non-obvious nested) — skip plain round-trips entirely.

Central, once for the whole app: the **executor tests (#3)** and the **DI graph smoke test (#6)** — both already at the efficient frontier; leave them as-is.

## 3. Layout

The current tree:

```
test/features/{feature}/
├── assets/        # feature-local JSON fixtures (e.g. task1.json)
├── model/         # *MockModels fixture builder (rawX + built X via fromJson)
├── data/          # Api*DataSource contract tests (api_<feature>_data_source_test.dart)
├── bloc/          # bloc unit tests
├── widget/        # bespoke-finder screen tests (only where content matters)
└── integration/   # feature-flow tests (mandatory per feature)
test/architecture/                        # layer and feature-boundary specs (§5.7)
test/core/di_graph_test.dart              # DI smoke (app-wide)
test/uikit/uikit_widgets_smoke_test.dart  # data-driven widget smoke table (app-wide)
test/support/
├── pump.dart      # wrapApp() / wrapWidget() for widget smokes
├── fixtures.dart  # fixtureMap/List(feature, file)  +  sharedFixtureMap/List(file)
└── assets/        # shared cross-feature fixtures (create when a fixture is used by 2+ features)
```

Widget smokes live in the app-wide table; a per-feature `widget/` directory exists only for bespoke-finder tests (today under `account`, `auth`, `note` and `task`, e.g. `test/features/account/widget/profile_screen_test.dart`, which asserts the rendered content of the profile screen). Helpers shared with the packages (`MockJsonApi`, `settle`, `FieldEditor`, `dispatchTwiceWhileHeld`) live in `packages/starter_test_support`. Shared `starter_uikit` widgets and the `request_logger` UI have behavior tests inside their own packages (`packages/starter_uikit/test/widgets/<category>/`, `packages/request_logger/test/`), run with `flutter test` from the package.

**Fixtures have two homes:** a fixture used by **one** feature lives in `test/features/<feature>/assets/` (load via `fixtureMap('<feature>', 'x.json')`); a fixture used by **several** features lives in `test/support/assets/` (load via `sharedFixtureMap('x.json')` — no feature, so there's no cross-feature path coupling). Never hand-roll a `File(...).readAsStringSync()` loader — use `test/support/fixtures.dart`.

## 4. Shared conventions

- **Build models from JSON + `fromJson`**, never construct domain models inline in assertions. Keep fixtures in `assets/` and the built models in a per-feature `*MockModels` builder (e.g. `TaskMockModels.task1` / `ProfileMockModels.user` / `.rawUser`) so DS, bloc, and integration tests share one source of truth.
- **Exercise real `fromJson`/`toJson` on the way** through the `Api*DataSource` test — invoke the captured `fromJson` on a raw fixture, capture the request `body` for `toJson` (§5.1). Don't stub `fromJson: any(named:)` and return a hand-built model.
- **`registerFallbackValue`** for every custom type used inside an `any(named:)`/`any()` matcher (mocktail), in `setUpAll` — including `HttpMethod` and the `T Function(Map<String,dynamic>)` `fromJson` type when those are matched with `any(named:)`.
- **No `state.toString()` assertions** — compare states via Freezed's generated equality.
- **No sleep-based waits.** Use `blocTest`'s `wait:` only for **debounce** windows; **never** to sit through retry backoff — assert the failure state with a repo that throws immediately and let the executor test (#3) own retry timing.

## 5. Patterns

### 5.1 Model serialization (#1) — exercise real `fromJson`/`toJson` *on the way*

A standalone `fromJson`/`toJson` round-trip tests the **generator** (already tested upstream) and only inflates line coverage on `*.g.dart`/`*.freezed.dart`. **Don't write round-trips.** Instead, exercise the model's *real* (de)serialization **on the production path** — through the `Api*DataSource` test that already has to exist, where the data source passes `fromJson:`/`body: model.toJson()` to `ApiClient.requestJson`. One test then covers the DS wiring **and** the serialization, with no duplicated model literals.

#### Step 1 — a fixture builder per feature (no duplication)

Keep the raw JSON and the built models in one place, so every test (DS, bloc, integration) shares a single source of truth:

```dart
// test/features/account/model/profile_mock_models.dart
class ProfileMockModels {
  static final Map<String, dynamic> _rawUser = fixtureMap('account', 'user.json'); // test/support/fixtures.dart

  static Map<String, dynamic> get rawUser => Map<String, dynamic>.from(_rawUser);
  static final User user = User.fromJson(_rawUser);          // built once, via the real fromJson
}
```

#### Step 2 — run the *real* `fromJson` (don't stub it away)

`requestJson<T>` takes a `fromJson:` callback. Stubbing it with `fromJson: any(named: 'fromJson')` and returning a hand-built model **bypasses deserialization entirely**. Instead, reach into the recorded invocation, pull out the **real** callback the DS passed, and apply it to the raw fixture — so `T.fromJson` actually runs:

```dart
// A reusable answer: applies the real fromJson the DS passed to a raw fixture.
Future<User> Function(Invocation) deserialize(Map<String, dynamic> raw) =>
    (invocation) async {
      final fromJson =
          invocation.namedArguments[#fromJson] as User Function(Map<String, dynamic>);

      return fromJson(raw);
    };

test('GETs /profile and deserializes via the real User.fromJson', () async {
  when(
    () => mockApiClient.requestJson<User>(
      method: HttpMethod.get,
      path: '/profile',
      fromJson: any(named: 'fromJson'),
    ),
  ).thenAnswer(deserialize(ProfileMockModels.rawUser));      // ← real fromJson runs here

  final result = await dataSource.getUserProfile();

  expect(result, ProfileMockModels.user);                    // equal to the fixture-built model
});
```

The exact methods: `invocation.namedArguments[#fromJson]` (the `#fromJson` symbol keys the named arg) → cast to `T Function(Map<String, dynamic>)` → call it on the raw map.

#### Step 3 — run the *real* `toJson` (capture the request body)

For write endpoints the DS sends `body: model.toJson()`. Capture it with `captureAny(named: 'body')` and assert **concrete serialized values** (not just equality to `model.toJson()`, which is circular) — that proves `toJson` produced the right wire shape, e.g. a `DateTime` rendered as ISO:

```dart
test('POSTs the request serialized via the real toJson, then deserializes the reply', () async {
  when(
    () => mockApiClient.requestJson<Task>(
      method: HttpMethod.post,
      path: '/tasks',
      body: any(named: 'body'),
      fromJson: any(named: 'fromJson'),
    ),
  ).thenAnswer((invocation) async {
    final fromJson =
        invocation.namedArguments[#fromJson] as Task Function(Map<String, dynamic>);

    return fromJson(TaskMockModels.rawTask3);
  });

  final result = await dataSource.createTask(taskRequest);    // a TaskCreateRequest

  expect(result, TaskMockModels.task3);

  final body = verify(
    () => mockApiClient.requestJson<Task>(
      method: HttpMethod.post,
      path: '/tasks',
      body: captureAny(named: 'body'),                        // ← capture what toJson produced
      fromJson: any(named: 'fromJson'),
    ),
  ).captured.single as Map<String, dynamic>;

  expect(body['date'], '2025-01-20T00:00:00.000');            // real toJson: DateTime → ISO
});
```

#### Fallbacks & matchers

- If the `when` matcher uses `any(named: 'method')` / `any(named: 'fromJson')`, register fallbacks **once** in `setUpAll`: `registerFallbackValue(HttpMethod.get);` and a fallback for the function type (`registerFallbackValue(User.fromJson);`). If instead you match the **literal** `method: HttpMethod.get` / `path: '/profile'` (preferred — it also asserts the wiring), no `HttpMethod` fallback is needed.
- **Void endpoints** (`requestVoid`, e.g. `logout`) carry no model — assert the wiring only:
  ```dart
  test('logout POSTs /auth/logout', () async {
    when(() => mockApiClient.requestVoid(method: HttpMethod.post, path: '/auth/logout', headers: any(named: 'headers')))
        .thenAnswer((_) async {});
    await dataSource.logout(AuthMockModels.authToken);
    verify(() => mockApiClient.requestVoid(method: HttpMethod.post, path: '/auth/logout', headers: any(named: 'headers'))).called(1);
  });
  ```

#### `MockJsonApi`: the same proof without captures

`MockJsonApi` (`package:starter_test_support/mock_json_api.dart`) is a real `DioApiClient` whose adapter answers
with raw JSON, so `fromJson` and `toJson` run untouched. Use it or the captured callbacks; both satisfy `T4b`.

```dart
final api = MockJsonApi(mapErrors: true);
final dataSource = ApiProfileDataSource(api.apiClient);

api.reply('/profile', ProfileMockModels.rawUser);

expect(await dataSource.getUserProfile(), ProfileMockModels.user);
expect(api.requests.single.path, '/profile');
```

`fail(path)` answers with an error status, `replyInTurn` gives successive answers and `hold(path)` keeps a call
open until you complete it. See `test/features/account/data/api_profile_data_source_test.dart`.

#### The only standalone #1 test left

Write a separate model test **only** when a non-obvious mapping is reached by *no* DS test — a union or enum fallback,
or `@JsonKey(defaultValue:)`:

```dart
// test/features/note/model/note_test.dart
test('an unknown kind becomes UnknownNote', () {
  expect(Note.fromJson(NoteMockModels.rawUnknown), isA<UnknownNote>());
});
```

### 5.2 BLoC unit (#2) — the backbone

Mock the repository, drive every event, assert the state sequence. Cover **success, empty, failure** per event.

```dart
class MockTaskRepository extends Mock implements TaskRepository {}

blocTest<TasksListBloc, TasksListState>(
  'emits [loading, success] on requested',
  build: () {
    when(() => repository.getTasks())
        .thenAnswer((_) async => TaskMockModels.allTasks);
    return TasksListBloc(repository);
  },
  act: (bloc) => bloc.add(const TasksListEvent.requested()),
  expect: () => [
    const TasksListState.loading(),
    isA<SuccessTasksListState>(),
  ],
);
```

- **Nested-status blocs** (e.g. `CalendarBloc`): drive the bloc and assert against the state's persistent data plus the nested status (`state.selectedDate`, `state.status`) — that's the contract the UI consumes. **Debounced blocs** (e.g. `TasksSearchBloc`) are the one legitimate `wait:` use.
- **Failure path:** make the mocked repo **throw immediately** and assert the bloc reaches its failure state — `expect` it directly, no `wait:`. Retry *behaviour* (that the executor retries N times with backoff) is **not** the bloc's concern; it is proven once in the executor test (#3). Never pay an `8s` `wait:` to sit through real backoff in a bloc test.
- **Double submit (`T9`):** for a `droppable()` handler that starts work, add the event twice while the first call is
  held, then assert one call and one success. `dispatchTwiceWhileHeld(bloc, event, release)` from
  `starter_test_support` does the steps:

```dart
final held = Completer<void>();
// in build: when(() => dataSource.deleteNote(id)).thenAnswer((_) => held.future);

act: (bloc) => dispatchTwiceWhileHeld(bloc, NoteDetailsEvent.deleted(id), held.complete),
verify: (_) => verify(() => dataSource.deleteNote(id)).called(1),
```

#### Real blocs inside `testWidgets`

Widget tests in `test/` give widgets a `MockBloc` (stubbed with `whenListen`). Real blocs run in `blocTest` or plain
`test()`, where `addTearDown(bloc.close)` is fine. Keep it that way if you can: under the fake clock of
`testWidgets`, closing a bloc can hang the whole test.

| Bloc created in the test body | `addTearDown(bloc.close)` | `await bloc.close()` in the body |
|---|---|---|
| handler uses `droppable()` | hangs | works |
| default transformer | works | hangs |

If a widget test needs a real `droppable()` bloc, release every held call, pump, and end the body with
`await bloc.close()`.


### 5.3 Repository executor (#3) — central, in `starter_toolkit` *(leave as-is)*

The only real repo-layer logic, shared by every repository, and the **single owner of retry/backoff timing**. Test it **once**. This tier is already at the efficient frontier — don't expand or duplicate it per feature.

```dart
test('withErrorHandling passes an AppException through, maps DioException', () {
  final executor = const RawRepositoryExecutor().withErrorHandling();
  expect(
    () => executor.execute<void>(() async => throw const NoInternetException()),
    throwsA(isA<NoInternetException>()),
  );
  // a DioException is mapped by status code via AppException.fromDioResponse
});

test('withRetry retries a retryable failure up to maxAttempts attempts', () async {
  var calls = 0;
  final executor = const RawRepositoryExecutor()
      .withErrorHandling()
      .withRetry(maxAttempts: 3, retryDelay: const Duration(milliseconds: 1));
  await expectLater(
    executor.execute<void>(() async { calls++; throw const NoInternetException(); }),
    throwsA(isA<NoInternetException>()),
  );
  expect(calls, 3); // maxAttempts total attempts; non-retryable → 1
});
```

### 5.4 Feature-flow / integration (#4) — the backbone, mandatory per feature

Wire the **real** bloc, **real** repository, and the **real `Mock*DataSource`** built with `const MockNetworkBehavior.instant()` (no wait, no random failure) — stub nothing else. One run proves the whole shipping path, delegation included, which is why it **replaces** per-repository tests and scattered mocked-repo bloc edge cases.

**Assert two paths:** the happy path *and* one error branch. The error assertion exercises the executor's error *mapping*, the repo's error delegation and the bloc's failure state for one extra `expect` — the highest marginal ROI in the suite. Produce the error either with a throwing stub of the abstract data source (below) or through a sentinel input the twin refuses (`M7`/`M9`, e.g. `MockAuthScenarios.wrongOtp`). Do not unit-test the twin's own fault injection (`MockNetworkBehavior.simulate()` failures).

```dart
// test/features/task/integration/integration_test.dart (abridged)
class _ThrowingTaskDataSource implements TaskDataSource {
  // every method throws — e.g. `throw const NoInternetException();`
}

void main() {
  TasksListBloc buildBloc(TaskDataSource dataSource) => TasksListBloc(
        TaskRepository(
          const RawRepositoryExecutor().withErrorHandling(),
          dataSource,                    // ← the data source that ships
        ),
      );

  test('task-list flow reaches a grouped success state', () async {
    final bloc = buildBloc(MockTaskDataSource(const MockNetworkBehavior.instant()));
    bloc.add(const TasksListEvent.requested());
    await bloc.stream.firstWhere(
      (s) => s is SuccessTasksListState || s is FailureTasksListState,
    );
    expect(bloc.state, isA<SuccessTasksListState>());
  });

  test('task-list flow surfaces a failure end-to-end', () async {
    final bloc = buildBloc(_ThrowingTaskDataSource());
    bloc.add(const TasksListEvent.requested());
    await bloc.stream.firstWhere(
      (s) => s is SuccessTasksListState || s is FailureTasksListState,
    );
    expect(bloc.state, isA<FailureTasksListState>()); // executor map + repo + bloc, one expect
  });
}
```

> **API contract path:** keep each `api_<feature>_data_source_test.dart` separate from the flow tests: wire `Api*DataSource` + a mocked `ApiClient` to lock method/path/body shape, then run the captured `fromJson`/`toJson` on fixtures (see `test/features/task/data/api_task_data_source_test.dart`), or use `MockJsonApi` (§5.1).

### 5.5 Widget smoke (#5) — data-driven

One helper, then a **table loop** over `(widget, state)` pairs — pump each, assert it builds. This is the **only** layer that catches a `build()` crash, a **deleted l10n key**, a missing provider, or a broken nullable branch. The live example is `test/uikit/uikit_widgets_smoke_test.dart`.

```dart
// test/support/pump.dart (abridged: it also takes `language` and `textScale`)
Widget wrapApp(Widget child) => ThemeProvider(        // above MaterialApp, so pushed sheets find it
  child: MaterialApp(
    locale: const Locale('ru'),
    localizationsDelegates: const [
      Localizer.delegate, UikitLocalizer.delegate, ToolkitLocalizer.delegate,
      GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate, // so `ru` is supported by all delegates
    ],
    supportedLocales: Localizer.delegate.supportedLocales,
    home: child,
  ),
);
Widget wrapWidget(Widget child) => wrapApp(Scaffold(body: child)); // leaf widgets
```

```dart
// One loop replaces N near-identical testWidgets blocks
// (real table: test/uikit/uikit_widgets_smoke_test.dart).
final smokeCases = <String, Widget Function()>{
  'TitleAppBar': () => const Scaffold(appBar: TitleAppBar(title: 'Title')),
  'EmptyInformationBody': () => const EmptyInformationBody(text: 'Empty'),
  'FailureWidget.large': () =>
      FailureWidget.large(exception: _exception, onRetry: () {}),
  'FailureWidget.small': () =>
      FailureWidget.small(exception: _exception, onRetry: () {}),
  'CustomCircularProgressIndicator': () =>
      const CustomCircularProgressIndicator.adaptive(),
};

smokeCases.forEach((name, build) {
  testWidgets('$name builds without throwing', (tester) async {
    await tester.pumpWidget(wrapApp(build()));
    await tester.pumpAndSettle();              // let localization load
    expect(tester.takeException(), isNull);    // ← the assertion that matters
  });
});
```

**Grow the table from this repo's reused widgets** — each row guards every screen that embeds the widget. Good candidates beyond the uikit table: `TaskDateGroupCard` (task list), `CalendarHorizontalDatePicker` / `CalendarDatePickerItem` (calendar), `ProfileHeader` / `AboutSettingsSection` (profile), `TaskDetailsContent` (task details). Reserve a separate bespoke-finder test only where the *content* (not just absence of a crash) is the contract — e.g. an empty task list rendering the empty state.

> Don't pump **bloc-driven full screens** (they create their bloc via `getIt`); that needs DI setup for little gain. Their child widgets are covered by the table above, their logic by the bloc test. If you must, register a stub bloc in `getIt` for that test.

### 5.6 DI graph smoke (#6) — one test, biggest safety/line *(leave as-is)*

Configure every module, resolve every feature type. Catches a missing/broken registration (the `factory` vs `lazySingleton` bug class) instantly instead of at runtime. Already efficient — don't touch it.

```dart
// test/core/di_graph_test.dart (abridged — see the real file)
void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    // …stub the flutter_secure_storage method channel the same way
    await getIt.reset();
    await AppConfigurator.configure();
  });

  test('GetIt-registered blocs resolve', () {
    expect(getIt<CalendarBloc>(), isA<CalendarBloc>());
    expect(getIt<TasksListBloc>(), isA<TasksListBloc>());
    expect(getIt<TasksSearchBloc>(), isA<TasksSearchBloc>());
    expect(getIt<TaskCreationBloc>(), isA<TaskCreationBloc>());
    expect(getIt<LoginBloc>(), isA<LoginBloc>());
    expect(getIt<RegistrationBloc>(), isA<RegistrationBloc>());
    expect(getIt<OtpBloc>(), isA<OtpBloc>());
    expect(getIt<UserBloc>(), isA<UserBloc>());
    // …one line per feature bloc
  });
}
```

> Core/Data modules touch platform plugins (shared_preferences, secure storage). Stub those channels in `setUp` (as above). The goal is only "the graph resolves," so the stubs can be empty.

### 5.7 Table tests and architecture specs

**Table tests** suit models, rules and UI models: one `Map` of input to expected value, one `test` per row. The
Notebook tests in `test/features/note/model/` follow it.

**Architecture specs** check a rule over the whole source tree: cross-feature imports, `ui/` reaching `data/`,
repository or bloc dependencies, a missing mock twin, a routed screen without a "Why" button. Each uses
`expectShrinkOnly`: a violation outside the allowlist fails, and so does an allowlist entry that is no longer a
violation. Fix the code instead of adding an entry.

`test/architecture/note_kinds_test.dart` is the spec for the note kinds. It lists the only files that may branch on a
kind, rejects a `_` or `default:` arm there, and checks each kind has its ARB keys.

---

## 6. Running & coverage

```bash
fvm flutter test --concurrency 4              # all tests
fvm flutter test --coverage --concurrency 4   # with coverage
fvm flutter test test/features/task           # one feature
```

**Use a coverage *filter*, not a coverage *target*.** Run **`utils/testing/coverage.sh`**. It runs the suite, counts files no
test imports, drops the globs in [`utils/testing/coverage_exclude.txt`](../../utils/testing/coverage_exclude.txt) (generated code,
mock twins, DI, `main.dart`, the uikit gallery), prints a per-layer breakdown and writes `coverage/html/index.html`.
Each glob there says why. Never exclude a file because it is hard to test.

To see where the time of that run went: `fvm dart run utils/testing/slowest_tests.dart build/test_report.json`.

Coverage is a *map of gaps*, not a target — read the **filtered** report to find untested *logic* branches; don't chase a number. No target coverage figures are tracked; expect the logic layers to sit well above the all-in filtered number, which the untested UI-screen surface drags down — that's expected, since full bloc-driven screens aren't pumped (§5.5).

## 7. Anti-patterns

| Don't | Do |
|-------|----|
| Round-trip every model through JSON | Exercise `fromJson`/`toJson` **on the way** through the API-DS test (§5.1); standalone only for enum/`@JsonKey` defaults (#1) |
| Stub `fromJson: any(named:)` and return a hand-built model | Invoke the **captured** `fromJson` (`invocation.namedArguments[#fromJson]`) on a raw fixture; build the expected model from the same fixture |
| Assert `body == model.toJson()` and call it a toJson test | `captureAny(named: 'body')` then assert **concrete serialized values** (e.g. `body['date'] == '…ISO…'`) |
| Unit-test the twin or its `MockNetworkBehavior` fault injection | Cover its happy + error path (throwing stub or sentinel input) via the feature-flow test (#4) |
| Pay `wait: 8s` to sit through retry backoff in a bloc test | Assert failure with an **immediately-throwing** repo; retry timing is the executor's (#3) |
| Unit-test a thin repository (`verify(ds.getX).called(1)`) | Cover it via the mandatory feature-flow test (#4) |
| Ship a feature-flow test with only a happy path | Add **one failure-state assertion** (#4) |
| Hand-write N near-identical widget smokes | Loop a `(widget, state)` table; bespoke finders only where content matters (#5) |
| Run the whole feature-flow slice against `Api*DataSource` + mocked `ApiClient` | Feature-flow uses the twin (#4); lock the `ApiClient` contract in the `Api*` test (§5.1) |
| Re-test error/retry per repository | Test the executor once, centrally (#3) |
| Chase 100% coverage everywhere | Follow the per-feature policy (§2); read the **filtered** coverage report |
| `sleep()` / real delays | `blocTest` `wait:` (debounce only) or `fakeAsync` |
| Construct domain models inline in tests | Build from JSON fixtures via `fromJson` |
| `addTearDown(bloc.close)` on a `droppable()` bloc inside `testWidgets` | A `MockBloc`, or `await bloc.close()` in the body (§5.2) |

---

## See also

- [../ai-context/testing.md](../ai-context/testing.md) — condensed cheat-sheet.
- [bloc.md](../rules/bloc.md) — bloc state shapes the bloc tests assert against.
- [exception_handling.md](./exception_handling.md) — what the executor tests (#3) verify.
