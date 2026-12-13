# Code Review Guide

## Severity Levels

| Severity | Meaning |
|---|---|
| 🔴 Blocking | Must fix before merge — bugs, severe violations, broken architecture |
| 🟡 Mild | Can leave as TODO — mild violations (naming, structure, review-time conventions) |
| 🟢 Suggestion | Nice to have — improvements, optimizations, and low-stakes formatting nits |
| 💬 Comment | Cannot be changed retroactively — naming of commits/branches, prior decisions |

## Finding Types

| Type | When |
|---|---|
| Bug | Logic error, broken flow, crash risk, memory/resource leak |
| Severe Violation | Breaks architecture, dependency rules, or project standards |
| Mild Violation | Naming worse than optimal, structural improvement possible |
| Formatting | Whitespace, class size, comment hygiene |
| Non-optimal | Works but misses reuse, pattern, or simplification |

> Tagged `[lint]` = caught by `analysis_options.yaml` or `starter_lints`. Reviewers can skip these — the analyzer flags them.

---

## Architecture (`ARCH-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| ARCH-1 | Severe Violation 🔴 | `package:flutter/*` import in Data or Domain layer `[lint]` | Move Flutter-dependent code to Presentation, or use `package:meta`/`dart:developer` |
| ARCH-2 | Severe Violation 🔴 | BLoC depends on another BLoC (constructor injection) `[lint]` | Coordinate via `BlocListener` / `MultiBlocListener` in UI, or via route extras |
| ARCH-3 | Severe Violation 🔴 | Repository depends on a concrete DataSource | Depend on the abstract `*DataSource` interface in `domain/` |
| ARCH-4 | Severe Violation 🔴 | `GetIt.I` referenced inside Data, Domain, or BLoC `[lint: avoid_getit_outside_ui]` | Constructor inject. `GetIt.I`/`getIt` is allowed only in widgets/screens/routes and DI-module registration closures |
| ARCH-5 | Severe Violation 🔴 | UI calls a DataSource directly, skipping Repository (`[lint: ui_skips_data_layer]` catches the `data/` import, not a call through the `domain/` interface) | Route through Repository → AbstractDataSource |
| ARCH-6 | Severe Violation 🔴 | New feature has no `configs/{feature}_module.dart extends AppModule` | Add the GetIt module and register it in the root injector |
| ARCH-7 | Severe Violation 🔴 | Repository made `abstract` `[lint: repository_data_source_roles]` | Repositories are concrete facades. The `abstract` belongs on the DataSource. |
| ARCH-8 | Mild Violation 🟡 | Repository with 20+ methods | Split per entity / aggregate |
| ARCH-9 | Mild Violation 🟡 | Manual `try/catch` for cross-cutting concerns inside the repo | Use `RawRepositoryExecutor().withErrorHandling().withRetry()` decorators |

---

## BLoC (`BLOC-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| BLOC-1 | Severe Violation 🔴 | Mutable instance variables in BLoC `[lint]`. Exempt: lifecycle infra (`StreamSubscription`, `StreamController`, `Timer`, `CancelToken`) and `RefreshableBloc.refreshing` | Put all mutable data in the Freezed state |
| BLOC-2 | Bug 🔴 | Handler missing `catch` for `AppException` | Add `on AppException catch (e) { return emit(MyState.failure(e)); }` |
| BLOC-3 | Bug 🔴 | `failure` factory missing the `AppException` field | Failure must carry the exception so UI can render via `FailureWidget.large` |
| BLOC-4 | Severe Violation 🔴 | Hand-rolled sealed event/state classes `[lint: no_manual_bloc_hierarchy]` | Use `@freezed sealed class` with factory constructors |
| BLOC-5 | Severe Violation 🔴 | UI consumes a UI-model from BLoC state | BLoC stores domain models / `AppException`. Convert to UI model in the widget. |
| BLOC-6 | Mild Violation 🟡 | `BlocListener` uses legacy Freezed 2 matching (`maybeMap`/`mapOrNull`) `[lint]`¹ | Use `if-case` / `is` checks on the sealed state |
| BLOC-7 | Mild Violation 🟡 | `BlocBuilder` with non-exhaustive state handling (may return nullable Widget) `[lint]`¹ | Use an exhaustive `switch` over the sealed state |
| BLOC-8 | Mild Violation 🟡 | Event names in imperative tense (`SubmitForm`) | Past tense: `Submitted`, `Refreshed` |
| BLOC-9 | Mild Violation 🟡 | Short redirect target (`_Loading`) | Full name: `LoadingLoginState` (public for states, `_SubmittedLoginEvent` private for events) |
| BLOC-10 | Mild Violation 🟡 | Variable named `s` for state | Use `successState`, `failureState`, etc. |
| BLOC-11 | Mild Violation 🟡 | Final `emit(...)` without `return` | `return emit(state)` to make control flow explicit |
| BLOC-12 | Formatting 🟢 | No blank line before `emit(...)` `[lint: blank_line_before_emit]` | Add blank line per project convention |
| BLOC-13 | Formatting 🟢 | State helper using a verbose pattern match for a `bool` check | `bool get isLoading => this is LoadingMyState;` |
| BLOC-14 | Mild Violation 🟡 | Handler that starts work (submit, resend, delete) uses the default transformer | `on<...>(_onSubmitted, transformer: droppable())` so a second tap is ignored |

¹ The `prefer_map_or_null` / `bloc_listener_builder_usage` lints only fire on legacy Freezed 2 pattern-matching methods (`when`/`map` families), which this project does not call. New code pattern-matches with Dart `switch` / `if-case` directly.

---

## Exception Handling (`EXC-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| EXC-1 | Severe Violation 🔴 | New `AppException` subtype without `@ExceptionUiConfig` | Add the annotation, then run the generator |
| EXC-2 | Severe Violation 🔴 | Manual edits to `exception_ui_mapper.dart` or `exception_ui_mapper_decorator.dart` | These are generated. Run `dart run utils/generators/generate_exception_mapper.dart` |
| EXC-3 | Severe Violation 🔴 | Catching bare `Exception` in BLoC | Catch `AppException` and let other errors crash; wrap data calls with `withErrorHandling()` |
| EXC-4 | Mild Violation 🟡 | `withRetry()` placed inside `withErrorHandling()` | `withErrorHandling()` must be the innermost decorator |
| EXC-5 | Mild Violation 🟡 | Hardcoded English error string in UI | Use the localized message from `ExceptionUiMapper(context).map(exception)` or `FailureWidget*` |

---

## UI / Theming (`UI-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| UI-1 | Severe Violation 🔴 | Hardcoded user-facing string. Dev-only teaching strings shown only when `AppEnvironment.showBanner` (Why sheets, Patterns, dev menu) are exempt | `Localizer.of(context).{key}` |
| UI-2 | Mild Violation 🟡 | Hardcoded color or `TextStyle` `[lint: no_hardcoded_colors]` | `ThemeProvider.of(context).theme` / `.textStyles` |
| UI-3 | Severe Violation 🔴 | Reimplements a widget that exists in `starter_uikit` | Use `FailureWidget.large`, `EmptyInformationBody`, `AppElevatedButton`, `AppTextField`, etc. |
| UI-4 | Severe Violation 🔴 | `Widget _buildFoo()` builder method | Extract to a `StatelessWidget`/`StatefulWidget` class |
| UI-5 | Mild Violation 🟡 | Single widget added to a `children:` list as a literal element | Use spread: `if (cond) ...[Widget()]` even for one |
| UI-6 | Mild Violation 🟡 | Block body where arrow body fits | Use `=>` (except `build()`, nested callbacks, and `if-case` listener bodies) |
| UI-7 | Mild Violation 🟡 | `BuildContext` used after `await` without `mounted` check | `if (!context.mounted) return;` after the await |
| UI-8 | Mild Violation 🟡 | `FormBuilder` / `FormBuilder*` used directly | Use `AppForm` and the `starter_uikit` form widgets (`AppTextField`, `AppDropdownField`, …) |
| UI-9 | Mild Violation 🟡 | `build()` widget tree is too deeply nested | Extract deep subtrees into their own widget classes |
| UI-10 | Severe Violation 🔴 | Shared widget uses raw `Color(0x…)`, `Colors.*` (except `AppColors.transparent`) or a hand-built `TextStyle` | Read from `ThemeProvider` tokens — see `docs/rules/uikit.md` |
| UI-11 | Mild Violation 🟡 | New/changed `starter_uikit` widget lacks a `packages/starter_uikit/lib/example/` gallery section or a behavior test | Add both (`packages/starter_uikit/test/widgets/<category>/`) |
| UI-12 | Mild Violation 🟡 | `starter_uikit` widget outside a category folder, feature-specific, several public classes per file, missing `///`, or barrel import | Follow `docs/rules/uikit.md` |
| UI-13 | Mild Violation 🟡 | Bare `GestureDetector` as a tap target, an icon-only tap without `semanticLabel`, or a disabled control with a no-op `onTap` | `AppTapArea` (or `InkWell` / a Material button); localized `semanticLabel` for icons; `onTap: null` when disabled |

---

## Naming (`NAME-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| NAME-1 | Mild Violation 🟡 | `Impl` suffix on class `[lint]` | Concrete name describing the source: `ApiUserDataSource`, not `UserDataSourceImpl` |
| NAME-2 | Mild Violation 🟡 | `Model` suffix on a domain data class `[lint]` | Drop the suffix: `User`, not `UserModel` |
| NAME-3 | Mild Violation 🟡 | Anti-pattern suffix: `Helper`, `Manager`, `Data`, `Info`, `Util` `[lint]` | Use `Feature + Description + Type` |
| NAME-4 | Mild Violation 🟡 | Verb-based BLoC name | Noun-based: `LoginBloc`, not `SubmitLoginBloc` |
| NAME-5 | Mild Violation 🟡 | Method missing a verb prefix | `fetchUsers`, not `users` |
| NAME-6 | Mild Violation 🟡 | Concrete data source name has source suffix | Source prefix first: `ApiUserDataSource`, `LocalUserDataSource`, `MockUserDataSource` |
| NAME-7 | Mild Violation 🟡 | File name doesn't match class `[lint: match_file_name_to_class]` | `user_repository.dart` for `UserRepository` |

---

## File Organization (`FILE-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| FILE-1 | Mild Violation 🟡 | Hand-written route class next to a screen | Annotate the screen with `@RoutePage()` and register it in `AppRouter`; routes are generated, never hand-written |
| FILE-2 | Mild Violation 🟡 | Class > 200 lines | Split into widgets / mixins |
| FILE-3 | Mild Violation 🟡 | Feature missing one of: `data/`, `domain/`, `model/`, `configs/`, `ui/` | Match the layout from [structure guide](./structure.md) |
| FILE-4 | Mild Violation 🟡 | UI subfolder layout doesn't match feature complexity | Simple → `bloc/`, `screen/`, `widget/`. Complex → split by flow (`list/`, `details/`, `operation/`) |

---

## Pagination (`PAG-*`) — see [pagination.md](pagination.md)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| PAG-1 | Severe Violation 🔴 | Paged DataSource/Repository does not return `PaginatedListItems<T>` with `{required int page}`, or the mock returns another shape | 1-based `page`; mock slices `(page - 1) * pageSize` |
| PAG-2 | Severe Violation 🔴 | Separate `loadingMore` variant/bool or `int _page` field | `PaginatedData<T> data` + `loadMoreState` in the data-carrying variant |
| PAG-3 | Mild Violation 🟡 | Event names or load-more concurrency off the standard | `requested()`, `loadMoreRequested()`, `refreshed()`; load-more uses `droppable()`, or a `loadMoreState` guard when the list can be replaced mid-request |
| PAG-4 | Severe Violation 🔴 | Load-more handler fires without `canLoadMore`, or applies the answer without checking `emit.isDone` and that the list was not replaced | Early-return, emit `loadMoreState: loading`, fetch `data.nextPage`, re-check after the `await` |
| PAG-5 | Severe Violation 🔴 | Next page mutates `items` or hand-builds `PaginatedData` | `data.merge(PaginatedData.fromApi(page))` |
| PAG-6 | Severe Violation 🔴 | Load-more failure emits top-level `failure(e)` | `copyWith(loadMoreState: failure)`, keep `data` |
| PAG-7 | Severe Violation 🔴 | Manual `ListView.builder` + scroll listener | `PaginatedListView` / `SliverPaginatedListView` |
| PAG-8 | Severe Violation 🔴 | Refresh merges onto old pages, or `RefreshableBloc` contract broken | Reload page 1; `finally { refreshing = false; }`, `close()` → `dispose()` |
| PAG-9 | Mild Violation 🟡 | Load-more not covered by `blocTest`, or the test waits on retry backoff | Merge / no-op / failure-keeps-data cases with an immediately-throwing DS |

## Model (`MODEL-*`) and Reuse (`REUSE-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| MODEL-1 | Mild Violation 🟡 | Serialized enum without an `unknown` fallback | Add `unknown` + `@JsonKey(unknownEnumValue: …)` |
| REUSE-1 | Non-optimal 🟡 | Same enum/sealed type switched in 3+ places | UI model with one `from()` switch, or strategy — see [polymorphism.md](polymorphism.md) |
| REUSE-2 | Non-optimal 🟢 | Same algorithm repeated with small differences | Extract and parameterize |

## Testing (`TEST-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| TEST-1 | Severe Violation 🔴 | Domain models constructed inline in tests | Build via JSON fixture + `fromJson` in `test/features/{feature}/assets/` |
| TEST-2 | Severe Violation 🔴 | `MissingStubError` because `any(named: ...)` lacks fallback | `registerFallbackValue` for every custom type used inside `any(named:)` |
| TEST-3 | Mild Violation 🟡 | `blocTest` sized to sit through retry backoff (e.g. `wait: 8s`) | Assert failure with an immediately-throwing repo; `wait:` is for debounce only — retry timing belongs to the central executor test |
| TEST-4 | Mild Violation 🟡 | BLoC test missing failure-path coverage | Cover success, empty, and failure for every event |
| TEST-5 | Mild Violation 🟡 | Feature-flow (integration) test stubbing the repository or executor | Wire real BLoC → real Repo → real `Mock*DataSource` (built with `MockNetworkBehavior.instant()`); stub nothing. Lock the `ApiClient` contract separately in the API-DS test. |
| TEST-6 | Mild Violation 🟡 | New DataSource method without a `Mock*DataSource` twin, or a twin using `Future.delayed` / UI strings / `UnimplementedError` instead of `MockNetworkBehavior` + a backend-shaped `AppException` | Add the twin method per [mocking.md](./mocking.md) (`M1`–`M10`) |
| TEST-7 | Mild Violation 🟡 | A `droppable()` handler that starts work has no double-dispatch test (`T9`) | Add the event twice while the first call is held; assert one call ([testing.md](./testing.md)) |
| TEST-8 | Severe Violation 🔴 | A layer, boundary or twin violation is added to a shrink-only allowlist in `test/architecture/` | Fix the code. The allowlist only gets shorter |

---

## Comments & Style (`STYLE-*`)

| ID | Type | Description | Suggested Fix |
|---|---|---|---|
| STYLE-1 | Mild Violation 🟡 | Comment restating what the code does | Remove. Self-document via better names. |
| STYLE-2 | Mild Violation 🟡 | TODO without an owner or ticket | `// TODO(@user, #123): …` |
| STYLE-3 | Mild Violation 🟡 | Public API in `starter_*` package missing `///` doc | Add 1–3 line doc summary |
| STYLE-4 | Formatting 🟢 | Missing trailing comma | Add — required by formatter |
| STYLE-5 | Formatting 🟢 | Double quotes for a string `[lint]` | Single quotes |
| STYLE-6 | Formatting 🟢 | Relative import inside `lib/` `[lint]` | `package:` import |
| STYLE-7 | Formatting 🟢 | Rule re-derived from raw fields at call sites | Named getter/method on the owning type ("tell, don't ask", `code_preferences.md` § 15) |

---

## Lints without a rule ID

The analyzer also reports these, so skip them in review. Details are in
[starter_lints](../../packages/starter_lints/README.md).

- `no_manual_copy_with`: a hand-written `copyWith` on a non-Freezed state.
- `avoid_abstract_name_prefix`: an `I` or `Abstract` prefix on a type.
- `bloc_inline_event_handler`: logic written inside `on<Event>(...)`.
- `prefer_named_parameters`: 5 or more positional parameters.
- `no_raw_http_calls`: a request made on a raw `Dio` instead of `ApiClient`.

---

## Review Workflow

1. **Pull** the branch, run `fvm flutter analyze` and `fvm flutter test --concurrency 4`. Fail → block.
2. **Read the diff** top-to-bottom against this checklist. Tag findings as `<ID>: <severity> <comment>`.
3. **Cluster** findings: blockers first, then mild, then suggestions.
4. **Approve only when** all 🔴 are resolved and 🟡 either fixed or tagged with TODO referencing the rule ID.
