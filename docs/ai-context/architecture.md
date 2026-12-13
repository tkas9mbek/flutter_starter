# Architecture — AI Context

Concise rules. Full reasoning: [../guides/architecture.md](../guides/architecture.md). Hard rules `A1`–`A8` (concrete repos over abstract DataSources, no BLoC→BLoC / repo→repo deps, GetIt modules, `AppException`, `Localizer`, `ThemeProvider`) live in the [AGENTS.md](../../AGENTS.md) Architecture table.

## Packages

`lib/features/{feature}/` holds features (`account`, `application`, `auth`, `note`, `task`). App-wide code lives in `lib/core/`: DI, router, globals, `environment`, `dev_tools`, `preferences` (theme, language), `connectivity`, `notifications`, `remote_config`, `teaching` (pattern catalog, "Why" sheet). Workspace packages under `packages/`: `starter_toolkit` (exceptions, `ApiClient`, executors, `MockNetworkBehavior`, `CrashReporter`), `starter_uikit` (widgets, flat theme), `starter_lints`, `request_logger` (in-app HTTP log: Dio interceptor + screen, shown from the environment banner), `starter_test_support` (shared test helpers).

## Layers

```
Presentation (Flutter, BLoC) → Domain (Repo, AbstractDS, Model) ← Data (DS impl, ApiClient)
```

- **Domain** = contracts only. No Flutter, no horizontal deps.
- **Data** implements Domain abstractions. No Flutter.
- **Presentation** is the only layer that imports Flutter.

## Decisions

- Cross-cutting concerns on a repo call → compose in the DI module from a single local `base = const RawRepositoryExecutor().withErrorHandling()`, inject via constructor params. Baseline is `.withErrorHandling()`; append `.withRetry(maxAttempts: 3, retryDelay: ...)` only for idempotent reads (today `ProfileRepository`, `PushTokenRepository`, `RemoteConfigRepository`, `NoteRepository`). Caching is the `RepositoryCache` collaborator (`InMemoryRepositoryCache` in `starter_toolkit`; consumer: `NoteRepository` link previews). See [repository_executor.md](repository_executor.md).
- Offline twin for a DataSource → `Mock*DataSource` + `Mock*Scenarios` in `data/mock/`, takes `MockNetworkBehavior`; chosen with `mockOrProd(mock:, prod:)` ([mocking.md](mocking.md)).
- Crash reporting → `crashReporter` (`CrashReporter` in `starter_toolkit`, swapped to `FirebaseCrashReporter` in `main.dart` only when `FirebaseConfig.enabled`); never import Crashlytics elsewhere.
- New exception type → `final class` subtype of `AppException` with `@ExceptionUiConfig` → run generator ([exception.md](exception.md)).
- Several screens show the same data → the repository (a `registerLazySingleton`) exposes a `changes` stream and each bloc adds `.refreshed()` on it; no stream → pop with `true` and the opener reloads. Recipes: [../guides/common_problems.md](../guides/common_problems.md).
- Sign-out → clear local state first, call the server in parallel and ignore its failure ([../guides/common_problems.md](../guides/common_problems.md)).
- Forms → `AppForm` from `starter_uikit`, never a bare `FormBuilder`.
- Shared widget/util → check `starter_uikit` / `starter_toolkit` first.
- `application` is the composition root: exempt from the layer shape; no feature imports it. Direction: `application` → `account`, `auth`, `core`; `account` → `auth`, `core`; `auth`, `task`, `note` → `core`.
- A feature imports another's `domain/` / `model/`, never its `data/` / `ui/`. Documented exceptions: the allowlist in `test/architecture/feature_boundaries_test.dart`.
- Dio clients and interceptor order → [../guides/networking.md](../guides/networking.md).

## Code generation

Generated files are never hand-edited — rerun the generator.

| Tool | Command | Run after changing | Output |
|------|---------|--------------------|--------|
| build_runner | `fvm flutter pub run build_runner build --delete-conflicting-outputs` | Router configs, Freezed classes (incl. BLoC events/states), JSON models | `*.gr.dart`, `*.freezed.dart`, `*.g.dart` |
| Exception mapper | `dart run utils/generators/generate_exception_mapper.dart` | `AppException` classes / `@ExceptionUiConfig` | Exception mapper + decorator |
| intl_utils | `fvm flutter --no-color pub global run intl_utils:generate` | ARB files (`intl_en.arb`, `intl_ru.arb`); run in each package whose ARB changed | `l10n/generated/` (`Localizer`, `ToolkitLocalizer`, `UikitLocalizer`) |
| spider | `spider build` in `packages/starter_uikit` (app assets: at the root) | Assets in `packages/starter_uikit/assets/` (root: `assets/`) | `packages/starter_uikit/lib/resources/` (`UiSvgIcons`, `Images`, fonts); root: `lib/resources/` |

## Feature folder

```
lib/features/{feature}/
├── data/        # DS impl (api/local); mock/ = Mock*DataSource + scenarios
├── domain/      # AbstractDS + Repository
├── model/       # domain models
├── configs/     # GetIt module
└── ui/          # subfeature folders ONLY, e.g. list/, details/, common/
```

`ui/` never holds a flat `bloc/`/`screen/`/`widget/` or loose files: each screen lives in a logic-separated subfeature folder (`list/`, `details/`, `create/`) with `bloc/`, `screen/`, `widget/` (+ `model/`), ≥2 files (bloc + screen, or a complex screen with widgets); `common/` and BLoC-only folders (`auth/ui/session/`) need no screen. Widgets/BLoCs shared by subfeatures go to `ui/common/` (app-agnostic ones to `starter_uikit`).
