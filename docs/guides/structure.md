# Project Structure Guide

## Root Structure

Main directories: `lib/`, `packages/`, `assets/`, `test/`, `docs/`, `utils/`. A `work/` scratch directory (agent plans/reviews) is created on demand and is not part of a clean checkout.

```
flutter_starter/
├── lib/
│   ├── core/              # Core application components
│   ├── features/          # Feature modules
│   ├── l10n/             # ARB files and the generated Localizer
│   └── resources/        # Generated app asset references
├── packages/
│   ├── starter_toolkit/  # Shared utilities and data infrastructure
│   ├── starter_uikit/    # UI components (Flutter)
│   ├── request_logger/   # In-app HTTP request logger (Dio interceptor + UI)
│   ├── starter_lints/    # Custom lint rules
│   └── starter_test_support/ # Shared test helpers (dev dependency only)
├── assets/               # Images, icons
├── test/                 # Tests
├── docs/                 # Project context, rules, and guides
└── utils/                # deploy/, generators/, lint_report/, testing/ (coverage, slow tests)
```

### Generated Files

Never hand-edit generated files — rerun the owning generator:

- `*.gr.dart`, `*.freezed.dart`, `*.g.dart` — build_runner (routes, Freezed, JSON)
- `lib/l10n/generated/`, `packages/*/lib/l10n/generated/` — intl_utils (after ARB changes)
- Exception mapper + decorator — `dart run utils/generators/generate_exception_mapper.dart`
- `packages/starter_uikit/lib/resources/` (`UiSvgIcons`, `Images`, fonts) — `spider build` in `packages/starter_uikit` (after adding/renaming assets; config in `spider.json`)
- `lib/resources/` (app assets) — `spider build` at the repo root (config in the root `spider.json`)

---

## Core Structure

App-wide code that belongs to no single feature.

```
lib/core/
├── connectivity/         # Offline banner
├── data/                 # Dio setup, debug proxy, stored-token interceptor (NO Flutter imports)
├── dev_tools/            # Hidden dev menu
├── di/                   # DI modules, mockOrProd
├── environment/          # AppEnvironment (mock/dev/prod), switcher and banner
├── global/               # Constants, storage keys, sl
├── notifications/        # Push: setup (configs/), tap resolver (domain/), gate (ui/gate/widget/), data sources
├── preferences/          # Theme and language choice
├── remote_config/        # Firebase/asset-backed remote config (BLoC in ui/config/bloc/)
├── router/               # auto_route configuration
└── teaching/             # Pattern catalog, "Why" sheet, Patterns screen
```

A core subfolder may have its own `data/`, `domain/`, `model/`, `ui/` layers, with the same rules as a feature.
Core imports a feature only to wire it up: DI, the router and the push gate.

---

## Feature Structure

Standard pattern: data → domain → model → configs → ui

Features today: `account`, `application` (see [Feature boundaries](#feature-boundaries)), `auth`, `note` and `task`.
Start from `task` for a simple feature; read `note` when one screen must handle several kinds of data.

```
lib/features/{feature}/
├── data/                 # DataSource implementations (Api*/Local/Secure) + mock/ twins and scenarios
├── domain/               # Repository (concrete) + abstract DataSource
├── model/                # Freezed models (*.freezed.dart, *.g.dart)
├── configs/              # DI module
└── ui/                   # BLoC + screens + widgets
    ├── common/           # Shared by several subfeatures
    └── {subfeature}/
        ├── bloc/
        ├── model/        # UI models
        ├── screen/
        └── widget/
```

### Layer Rules

Follow these strictly

| Layer | Flutter? | Contains | Rules |
|-------|----------|----------|-------|
| **data/** | ❌ | DataSource implementations (Api/Local) + `mock/` twins | Pure Dart, implements Domain |
| **domain/** | ❌ | Repository (concrete), abstract DataSource | Pure Dart, delegates to DS |
| **model/** | ❌ | Freezed classes, JSON | Use `freezed` + `json_serializable` |
| **ui/** | ✅ | BLoC, Screens, Widgets | Horizontal deps OK, no business logic |

The `no_flutter_in_data_domain` lint checks `data/` and `domain/` only. `lib/core/preferences/model/` imports
Flutter on purpose: `ThemeModeOption` yields a `ThemeMode` and `LanguageOption` a `Locale`. Keep feature models
pure Dart.

## Feature Grouping

Group small, tightly related screens in one feature. `auth` holds login, OTP, registration and the session BLoC:

```
lib/features/auth/
├── configs/ data/ domain/ model/
└── ui/
    ├── login/
    ├── otp/
    ├── register/
    └── session/
```

**Group when**: small, tightly related, used together.
**Don't group when**: large, independent, different lifecycles.

### Feature boundaries

`application/` is the composition root: `application.dart` and `shell/` (app wrappers and the tab shell). It has no
data/domain/ui layers, and no feature imports it. Dependencies point one way:

| From | May depend on |
|---|---|
| `application` | `account`, `auth`, `core` |
| `account` | `auth` (logout), `core` |
| `auth`, `task`, `note` | `core` |

A feature may import another's `domain/` and `model/`, never its `data/` or `ui/`.
`test/architecture/feature_boundaries_test.dart` enforces this; its allowlist holds the few documented exceptions.

## UI Organization

`ui/` always contains subfeature folders — never `bloc/`, `screen/`, or `widget/` directly at its root.
Each subfeature owns its own `bloc/`, `screen/`, `widget/` (and `model/` if needed).

```
ui/
├── common/        # Widgets and BLoCs two or more subfeatures use
├── list/          # List view
│   ├── bloc/
│   ├── screen/
│   └── widget/
├── details/       # Detail view
└── operation/     # Create/Edit
```

A feature with a single flow still gets one subfeature folder, named after the flow (e.g. `auth/ui/login/`).
When a second subfeature needs a widget or BLoC, move it to `ui/common/`, as `task/ui/common/` does with the task
tile, the delete dialog and the delete bloc, and `note/ui/common/model/` does with the note kind UI models. `common/` and a BLoC-only folder such as `auth/ui/session/` need no
screen.

**Common subdivisions**: `list/`, `details/`, `operation/`, `settings/`

## Package Structure

Extract to packages only when used in 3+ features

### starter_toolkit (Shared Utilities & Data Infrastructure)

```
packages/starter_toolkit/lib/
├── configs/              # Shared constants
├── data/
│   ├── client/           # ApiClient, DioApiClient, HttpMethod
│   ├── exceptions/       # AppException hierarchy + @ExceptionUiConfig
│   ├── interceptor/      # Dio interceptors (cleartext, errors, auth refresh)
│   ├── mock/             # MockNetworkBehavior (shared by every Mock*DataSource)
│   ├── model/            # Shared data models (pagination, …)
│   ├── repository_cache/ # RepositoryCache + InMemoryRepositoryCache
│   └── repository_executor/  # Raw/ErrorHandling/Retry executors + extensions
├── l10n/                 # ToolkitLocalizer (generated)
└── utils/                # bloc/, converters/, crash/ (CrashReporter), date/, form/, functions/, helpers/, version/
```

**Use when**: Cross-feature helpers, data/client abstractions, reusable infrastructure

### starter_uikit (Flutter)

```
packages/starter_uikit/lib/
├── configs/          # UI constants
├── example/          # In-package example/demo screens
├── l10n/             # UikitLocalizer + ARB files (exception messages live here)
├── models/           # UI models (ExceptionUiModel, …)
├── resources/        # Spider-generated asset refs (UiSvgIcons, Images, fonts)
├── theme/            # AppColors (palette), AppTheme (role tokens), AppRadii, AppTextStyles, ThemeProvider
├── utils/            # ExceptionUiMapper (+ decorator), form/image/text-scale helpers
└── widgets/          # app_bar/, bottom/, button/, dialogs/, external/, form/, media/, misc/ (BorderedCard, GroupedRowsCard, GroupedRow, StatusPill, …), screen/, size/, status/, text/
```

**Use when**: Used in 3+ features, generic, no feature logic
**Keep in feature when**: Feature-specific or single use

### request_logger (In-app HTTP logger)

```
packages/request_logger/lib/
├── controller/       # RequestLogger (one log, its interceptor and overlay), RequestLogNavigation
├── interceptor/      # DioLogInterceptor, LogRedaction, LogRedactor
├── capture/          # Attempt tracking and body normalizing
├── data/             # Log entry, request, response, error, status, filter
├── store/            # RequestLogStore, in memory (last 100 calls)
├── gate/             # RequestLogGate: whether to log
├── copy/             # Clipboard seam and cURL builder
├── strings/          # Screen texts
├── overlay/          # Floating pill
├── screen/           # Log list + details screens
└── widget/           # RequestLoggerButton, list item, filters, JSON view
```

**Wired in**: `DataModule` (Dio interceptor, and `onSettings` so the log's top bar opens the dev menu), the environment
pill and the dev menu, all gated by
`AppEnvironment.showBanner` (dev/mock builds only). Debug tooling — keep feature code free of it.
See the [package README](../../packages/request_logger/README.md).

### starter_lints

```
packages/starter_lints/
├── lib/src/lints/    # custom_lint rules
└── lint_fixtures/    # Cases a rule must and must not report
```

**Use when**: A style/architecture rule should be enforced automatically.

### starter_test_support

```
packages/starter_test_support/lib/   # MockJsonApi, settle, FieldEditor, dispatchTwiceWhileHeld, fake Dio adapter
```

**Use when**: a test helper is needed by the app and a package, or by two packages.

## File Naming

`snake_case` for files, `PascalCase` for classes

```
authentication_data_source.dart          → AuthenticationDataSource
api_authentication_data_source.dart      → ApiAuthenticationDataSource
authentication_repository.dart           → AuthenticationRepository
user.dart                                → User
login_bloc.dart                          → LoginBloc
login_screen.dart                        → LoginScreen
authentication_module.dart               → AuthenticationModule
```

**Generated**: `*.g.dart`, `*.freezed.dart`, `*.config.dart`

---

## Adding New Feature

Follow this order

1. Create `lib/features/{feature}/`
2. Add models (freezed classes with JSON serialization)
3. Add domain layer (abstract DataSource + concrete Repository)
4. Add data layer (`Api*`/Local DataSources, plus `data/mock/` twin + `mock_<feature>_scenarios.dart`; see [mocking.md](./mocking.md))
5. Add DI module (`mockOrProd(mock:, prod:)` for twin vs `Api*`)
6. Add UI (BLoC, screens, widgets)
7. Register module in `lib/core/di/app_configurator.dart`
8. Add routes in `app_router.dart`

---

## Related Documentation

- [Architecture](./architecture.md) - Layer structure
- [Naming](../rules/naming.md) - Naming standards
- [Code Standards](../rules/code_standards.md) - Style guide
- [Testing](./testing.md) - Test strategies
- [Mocking](./mocking.md) - `data/mock/` twins
- [Deployment](./deployment.md) - CI/CD (`.github/workflows`, fastlane)
- [Networking](./networking.md) - Dio clients and interceptors
