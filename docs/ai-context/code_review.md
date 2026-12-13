# Code Review — AI Context

Concise checklist. Full rules: [../guides/code_review.md](../guides/code_review.md).

## Severity

| Symbol | Meaning |
|--------|---------|
| 🔴 Blocking | Must fix before merge |
| 🟡 Mild | TODO acceptable |
| 🟢 Suggestion | Nice to have (incl. low-stakes formatting nits) |
| 💬 Comment | Cannot be changed retroactively — naming of commits/branches, prior decisions |

Rules tagged `[lint]` are auto-enforced — skip in manual review.

## ARCH (architecture)

| ID | Severity | Rule |
|---|---|---|
| ARCH-1 | 🔴 `[lint]` | No Flutter / `dart:ui` in data or domain |
| ARCH-2 | 🔴 `[lint]` | No BLoC depends on another BLoC |
| ARCH-3 | 🔴 | Repository depends on **abstract** DataSource |
| ARCH-4 | 🔴 `[lint]` | `getIt`/`GetIt.I` only in widgets / screens / routes / DI-module registration closures (`avoid_getit_outside_ui`) |
| ARCH-5 | 🔴 `[lint]` | UI never calls DataSource directly (`ui_skips_data_layer` flags `data/` imports; a `domain/` DataSource call is still on the reviewer) |
| ARCH-6 | 🔴 | New feature has `configs/{feature}_module.dart extends AppModule` |
| ARCH-7 | 🔴 `[lint]` | Repositories are concrete; the abstract is the DataSource (`repository_data_source_roles`) |
| ARCH-8 | 🟡 | Repository with 20+ methods → split per entity |
| ARCH-9 | 🟡 | Manual try/catch instead of `RawRepositoryExecutor` decorators |

## BLOC

| ID | Severity | Rule |
|---|---|---|
| BLOC-1 | 🔴 `[lint]` | No mutable instance fields on Bloc/Cubit. Exempt: lifecycle infra (`StreamSubscription`, `StreamController`, `Timer`, `CancelToken`) and the `RefreshableBloc.refreshing` flag |
| BLOC-2 | 🔴 | Handler catches `AppException` |
| BLOC-3 | 🔴 | Failure factory carries `AppException` |
| BLOC-4 | 🔴 `[lint]` | Events + states are `@freezed sealed class` (`no_manual_bloc_hierarchy` flags hand-written subclass trees) |
| BLOC-5 | 🔴 | BLoC stores domain models / `AppException`, not UI models |
| BLOC-6 | 🟡 `[lint]` | `BlocListener` uses `if-case` / `is` checks, not the generated `when`/`maybeMap`/`mapOrNull` extensions |
| BLOC-7 | 🟡 | `BlocBuilder` uses an exhaustive `switch` over the sealed state (always returns Widget) |
| BLOC-8 | 🟡 | Events are past-tense (`Submitted`, `Refreshed`) |
| BLOC-9 | 🟡 | Full Freezed redirect targets (`LoadingMyState`, not `_Loading`; states public, events private) |
| BLOC-10 | 🟡 | Variable names: `successState`, `failureState` — never `s` |
| BLOC-11 | 🟡 | Final emit uses `return emit(...)` |
| BLOC-12 | 🟢 `[lint]` | Blank line before every `emit(...)` |
| BLOC-13 | 🟢 | `bool get isLoading => this is LoadingMyState` |
| BLOC-14 | 🟡 | Handler that starts work (submit, resend, delete) is registered with `transformer: droppable()` |

## EXC (exceptions)

| ID | Severity | Rule |
|---|---|---|
| EXC-1 | 🔴 | New `AppException` subtype has `@ExceptionUiConfig` |
| EXC-2 | 🔴 | Don't edit `exception_ui_mapper*.dart` by hand — run generator |
| EXC-3 | 🔴 | Catch `AppException`, never bare `Exception` (in BLoC) |
| EXC-4 | 🟡 | Decorator order — `withErrorHandling()` is innermost |
| EXC-5 | 🟡 | No hardcoded UI error strings — use `ExceptionUiMapper` / `FailureWidget*` |

## UI

| ID | Severity | Rule |
|---|---|---|
| UI-1 | 🔴 | All user-facing strings via `Localizer.of(context)`. Exempt: dev-only teaching strings shown only when `AppEnvironment.showBanner` (Why sheets, Patterns, dev menu) |
| UI-2 | 🟡 `[lint]` | No hardcoded `Color()` / `Colors.X` outside theme/constants/tokens/converters; no raw palette `AppColors.*` outside `starter_uikit/lib/theme/` (except `transparent`) |
| UI-3 | 🔴 | Reuse `starter_uikit` widgets before writing your own — rows/cards/status labels compose `AppCard`, `GroupedRowsCard`, `AppListTile`, `StatusPill`, not a feature-local card or tile |
| UI-4 | 🔴 `[lint]` | No `Widget _buildFoo()` — extract to a class |
| UI-5 | 🟡 `[lint]` | Spread `if (cond) ...[Widget()]` even for one |
| UI-6 | 🟡 `[lint]` | `=>` except `build()`, nested callbacks, and `if-case` listener bodies |
| UI-7 | 🟡 | `if (!context.mounted) return;` after every `await` that uses context (`S7`) |
| UI-8 | 🟡 | Use `AppForm` and `starter_uikit` form widgets, not bare `FormBuilder` / `FormBuilder*` |
| UI-9 | 🟡 `[lint]` | `build()` widget nesting ≤ 8 levels — extract deep subtrees |
| UI-10 | 🔴 | Shared widget takes color/typography only from `ThemeProvider` tokens (role tokens used for their role: `accent`, `errorText`/`successText`, `onStatus`) — no `Color(0x…)`, `Colors.*` (except `AppColors.transparent`), hand-built `TextStyle`; flat design: no shadow/elevation/ripple/tint, radii from `AppRadii` ([uikit.md](../rules/uikit.md)) |
| UI-11 | 🟡 | New/changed `starter_uikit` widget has a gallery section in `lib/example/` and a behavior test in `packages/starter_uikit/test/widgets/<category>/` |
| UI-12 | 🟡 | `starter_uikit` widget sits in a category folder, is not feature-specific, one public class per file, 1–3 line `///` summary, no barrel import |
| UI-13 | 🟡 | Tappable area uses `AppTapArea` (or `InkWell` / a Material button), never a bare `GestureDetector`; icon-only taps pass a localized `semanticLabel`; disabled → `onTap: null` |

## NAME

| ID | Severity | Rule |
|---|---|---|
| NAME-1 | 🟡 | No `Impl` suffix |
| NAME-2 | 🟡 | No `Model` suffix on domain types |
| NAME-3 | 🟡 | No `Helper` / `Manager` / `Data` / `Info` / `Util` suffixes |
| NAME-4 | 🟡 | BLoCs are nouns (`LoginBloc`, not `SubmitLoginBloc`) |
| NAME-5 | 🟡 | Methods start with a verb |
| NAME-6 | 🟡 | Source prefix first: `ApiUserDataSource` |
| NAME-7 | 🟡 `[lint]` | File name == class name (`match_file_name_to_class`) |

## FILE

| ID | Severity | Rule |
|---|---|---|
| FILE-1 | 🟡 | Hand-written route class beside a screen (use `@RoutePage()` + `AppRouter`) |
| FILE-2 | 🟡 | Class > 200 lines → split |
| FILE-3 | 🟡 | Feature has `data/`, `domain/`, `model/`, `configs/`, `ui/` |
| FILE-4 | 🟡 | UI subfolder layout matches feature complexity |

## PAG (pagination — rule detail in [pagination.md](pagination.md))

| ID | Severity | Rule |
|---|---|---|
| PAG-1 | 🔴 | DataSource/Repository/`Mock*` twin return `PaginatedListItems<T>` with `{required int page}` (1-based) |
| PAG-2 | 🔴 | State holds `PaginatedData<T> data` + `loadMoreState` in the data-carrying variant — no `loadingMore` variant/bool, no `int _page` |
| PAG-3 | 🟡 | Events `requested()` / `loadMoreRequested()` / `refreshed()`; load-more uses `droppable()`, or a `loadMoreState` guard when the list can be replaced mid-request (as `NotesFeedBloc` does) |
| PAG-4 | 🔴 | Load-more early-returns unless results state && `canLoadMore`; emits `loadMoreState: loading` on the same variant; guards `emit.isDone` |
| PAG-5 | 🔴 | Append via `data.merge(PaginatedData.fromApi(page))` — never mutate `items` |
| PAG-6 | 🔴 | Load-more failure → `copyWith(loadMoreState: failure)` keeping `data`, never top-level `failure(e)` |
| PAG-7 | 🔴 | UI uses `PaginatedListView` / `SliverPaginatedListView`; no manual `ListView.builder` + scroll listener |
| PAG-8 | 🔴 | `refreshed()` reloads page 1 (no merge); with `MultiBlocRefreshIndicator` the bloc uses `RefreshableBloc` (`finally { refreshing = false; }`, `close()` → `dispose()`) |
| PAG-9 | 🟡 | `blocTest` covers load-more (merge / no-op when `!canLoadMore` / failure keeps data) with an immediately-throwing DS, no `wait:` |

## MODEL

| ID | Severity | Rule |
|---|---|---|
| MODEL-1 | 🟡 | Serialized (`fromJson`) enum has `unknown` + `@JsonKey(unknownEnumValue: …)` (`S9`) |

## REUSE (rule detail in [polymorphism.md](polymorphism.md))

| ID | Severity | Rule |
|---|---|---|
| REUSE-1 | 🟡 | Same enum / sealed type switched in 3+ places → UI model (`from()` holds the one switch) or strategy (`POLY-1`) |
| REUSE-2 | 🟢 | Same algorithm repeated with small differences → extract shared logic, parameterize the differences (`POLY-9`) |

## TEST

| ID | Severity | Rule |
|---|---|---|
| TEST-1 | 🔴 | Build mocks via JSON + `fromJson` |
| TEST-2 | 🔴 | Register fallback values for custom types in `any(named:)` |
| TEST-3 | 🟡 | `blocTest` never sits through retry backoff — immediately-throwing repo/DS; `wait:` only for debounce (`T3`, `T6`) |
| TEST-4 | 🟡 | Cover success / empty / failure per event |
| TEST-5 | 🟡 | Feature-flow test (mandatory per feature, `T2`) wires real BLoC → real Repo → real `Mock*DataSource`, stubbing nothing; `ApiClient` contract locked separately in the API-DS test |
| TEST-6 | 🟡 | New DataSource method without a `Mock*DataSource` twin, or a twin using `Future.delayed` / UI strings / `UnimplementedError` instead of `MockNetworkBehavior` + backend-shaped `AppException` ([mocking.md](mocking.md) `M1`–`M10`) |
| TEST-7 | 🟡 | `droppable()` handler that starts work has no double-dispatch test (`T9`) |
| TEST-8 | 🔴 | Layer, boundary or twin violation added to a shrink-only allowlist in `test/architecture/` instead of fixed |

## STYLE

| ID | Severity | Rule |
|---|---|---|
| STYLE-1 | 🟡 | No comments restating what the code does |
| STYLE-2 | 🟡 | TODOs include owner + ticket: `// TODO(@user, #123): …` |
| STYLE-3 | 🟡 | Public APIs in `starter_*` packages have `///` summary |
| STYLE-4 | 🟢 | Trailing commas |
| STYLE-5 | 🟢 `[lint]` | Single quotes |
| STYLE-6 | 🟢 `[lint]` | Package imports inside `lib/` |
| STYLE-7 | 🟢 | Tell, don't ask (`S8`) — rule in a named getter/method, not re-derived from raw fields at call sites |

## Lints without a rule ID `[lint]`

`no_manual_copy_with`, `avoid_abstract_name_prefix`, `bloc_inline_event_handler`, `prefer_named_parameters`, `no_raw_http_calls` — see [starter_lints](../../packages/starter_lints/README.md).

## Workflow

1. Pull, run `fvm flutter analyze`, `fvm dart run custom_lint --no-fatal-infos --no-fatal-warnings` (`analyze` skips `starter_lints`) and `fvm flutter test --concurrency 4` — fail = block.
2. Read diff against this checklist; tag findings as `<RULE-ID>: <severity> <comment>`.
3. Cluster: blockers first, then mild, then suggestions.
4. Approve only when 🔴 are resolved and 🟡 are fixed or TODO'd with rule ID.
