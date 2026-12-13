# Flutter Starter Template

> **Version 3.3.0** - [View Changelog](CHANGELOG.md)

A production-ready Flutter template for building small to medium-sized applications.

### Why Separate UIKit and Toolkit?

It's common for a template like this to grow into **multiple apps sharing the same backend or design system** (e.g., customer app + admin app). By separating the UIKit and Toolkit into independent packages:

- **Toolkit** (shared utilities package): Share business logic, API clients, and utilities across apps
- **UIKit** (Flutter widgets): Reuse UI components while allowing customization per app

This modular approach reduces development time and improves code consistency when building an app family from this template.

---

## What You Get

This template provides a complete, production-ready foundation with:

### Architecture & Patterns
- **Clean three-layer architecture** (Presentation → Domain → Data)
- **BLoC state management** with Freezed
- **Repository pattern** with abstract DataSources
- **Dependency injection** with GetIt (modular configuration)
- **Repository executors** with decorator pattern (retry, error handling), plus a `RepositoryCache` collaborator
- **Two-layer exception handling** (domain exceptions + UI models)

### Features
- **Authentication flow** (phone login with OTP, registration, token management); the native splash stays until the first screen is known
- **Account** (user profile, theme and language settings)
- **Task management** with calendar (the basic example feature)
- **Notebook** with five note kinds, search, filters and file uploads (the polymorphism example)
- **Patterns** (dev builds): a "Why is this built this way?" button on each screen, plus a list of all patterns
- **Offline banner** when the device loses its connection
- **Dev menu** (environment, theme, language, text scale, floating log pill, request log, UI Kit examples, Patterns), opened by tapping the login screen 7 times
- **Flat navy design system** (light/dark mode, role-token theme, bordered surfaces)
- **Localization** (English & Russian)
- **Environment configuration** (mock, dev, prod); non-prod builds float an environment pill over the screen that toggles an in-app HTTP request log
- **Offline mock environment** (`Mock*DataSource` twins with configurable latency/failures)
- **Crash reporting** (Crashlytics, off by default behind `FirebaseConfig`)
- **CI/CD** to TestFlight and Firebase App Distribution

### Code Quality
- **Tests** for BLoCs, repositories, data sources and full-stack flows
- **Architecture specs** that fail the build on a broken layer or feature boundary
- **Zero analyzer warnings**
- **Custom lint rules** (starter_lints package)
- **Extensive documentation** (CLAUDE.md + /docs)

### Developer Experience
- **Type-safe API client** with response-based methods
- **Code generation** for routes, models, exceptions
- **UIKit example app** showcasing all components
- **Theme-aware flat widgets** (cards, grouped rows, pills, forms) built only from theme tokens
- **Complete localization setup**
- **AI-friendly documentation** (optimized for Codex and Claude Code)

---

## Quick Start

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test --concurrency 4
fvm flutter run
```

### First 10-Minute Bootstrap Checklist

1. Update API base URLs in `lib/core/global/core_consts.dart` (while a host is still the `example.com` placeholder, every build refuses a dev-menu switch to that environment; a debug-only assert also catches a stored one at startup)
2. Update store URLs in `lib/core/global/core_consts.dart`
3. Confirm environment defaults (`mock`, `dev`, `prod`) in `lib/core/environment/model/app_environment.dart`
4. Set your app version in `pubspec.yaml` and keep `CoreConsts.appVersion` in sync
5. Run code generation if you changed models/routes/localization:
   - `fvm flutter pub run build_runner build --delete-conflicting-outputs`
   - `fvm flutter --no-color pub global run intl_utils:generate`

## CI

The workflows ship disabled, so nothing runs until you turn one on. Rename
`.github/workflows/ci.yml.example` to `ci.yml` and uncomment it. It then runs:

1. `flutter pub get`
2. `dart run custom_lint --no-fatal-infos --no-fatal-warnings`
3. `flutter analyze --no-pub --no-fatal-warnings --no-fatal-infos`
4. `flutter test`, one parallel job per package, then a slowest-tests report
5. The `starter_lints` fixtures and unit tests

For a strict lint gate, use **Run workflow** (`workflow_dispatch`) with `strict_lint = true`: warnings become
fatal and infos are reported.

`release.yml.example` ships an iOS build to TestFlight and an Android build to Firebase App Distribution
(fastlane) once CI is green on `main`. Setup, secrets and runner choice:
[docs/guides/deployment.md](docs/guides/deployment.md).

---

## Project Structure

```
flutter_starter/
├── lib/
│   ├── core/              # App-wide code, not tied to one feature
│   │   ├── connectivity/  # Offline banner
│   │   ├── data/          # Dio setup
│   │   ├── dev_tools/     # Dev menu
│   │   ├── di/            # Dependency injection modules
│   │   ├── environment/   # mock / dev / prod and the switcher
│   │   ├── global/        # Constants (API URLs, etc.), DI globals
│   │   ├── notifications/ # Push notifications
│   │   ├── preferences/   # Theme and language choice
│   │   ├── remote_config/ # Remote config (Firebase or asset-backed)
│   │   ├── router/        # Navigation (auto_route)
│   │   └── teaching/      # Pattern catalog, "Why" sheet, Patterns screen
│   │
│   ├── features/          # Feature modules
│   │   ├── account/       # User profile and settings
│   │   ├── application/   # App shell: composes the other features
│   │   ├── auth/          # Authentication (login, registration, session)
│   │   ├── note/          # Notebook: polymorphism example
│   │   └── task/          # Basic example feature (task management)
│   │
│   ├── l10n/              # Localization files
│   ├── resources/         # Generated asset references (spider)
│   └── main.dart          # App entry point
│
├── packages/
│   ├── starter_toolkit/   # Shared utilities and data infrastructure
│   │   ├── lib/data/      # API client, exceptions, executors, cache, mock behavior
│   │   ├── lib/utils/     # Helpers, validators, formatters, crash reporter
│   │   └── README.md
│   │
│   ├── starter_uikit/     # Flutter UI components
│   │   ├── lib/widgets/   # Reusable widgets
│   │   ├── lib/theme/     # AppColors, AppTheme tokens, AppRadii, text styles
│   │   ├── lib/example/   # Demo app (widget gallery)
│   │   └── README.md
│   │
│   ├── request_logger/    # In-app HTTP request logger (Dio interceptor + UI)
│   │   └── README.md
│   │
│   ├── starter_lints/     # Custom lint rules
│   │   ├── lib/src/lints/ # Lint implementations
│   │   ├── lint_fixtures/ # Cases the rules must and must not report
│   │   └── README.md
│   │
│   └── starter_test_support/ # Shared test helpers
│
├── test/                  # App tests, including test/architecture/
├── assets/                # App images, icons, remote config defaults
├── utils/                 # deploy/, generators/, lint_report/, testing/ (coverage, slow tests)
├── docs/                  # Documentation
├── AGENTS.md              # AI assistant guide (canonical rules, tool-agnostic)
├── CLAUDE.md              # Claude Code-specific pointer to AGENTS.md
└── README.md              # This file
```

### Feature Structure

Each feature follows a consistent pattern:

```
features/feature_name/
├── data/                  # DataSource implementations
│   ├── api_x_data_source.dart
│   ├── local_x_data_source.dart
│   └── mock/              # Offline twins + canned data
│       ├── mock_x_data_source.dart
│       └── mock_x_scenarios.dart
│
├── domain/                # Repository + abstract DataSource
│   ├── x_repository.dart
│   └── x_data_source.dart
│
├── model/                 # Data models
│   └── x_model.dart
│
├── configs/               # DI module
│   └── x_module.dart
│
└── ui/                    # Presentation layer: subfeature folders only
    ├── common/            # Widgets and BLoCs that several subfeatures share
    └── {subfeature}/
        ├── bloc/          # BLoC (state management)
        ├── model/         # UI models
        ├── screen/        # UI screens
        └── widget/        # UI widgets
```

The module picks the twin or the `Api*` implementation with `mockOrProd(...)` — see
[docs/guides/mocking.md](docs/guides/mocking.md).

---

## Key Features Explained

### 1. API Client (Toolkit)

Type-safe HTTP client with response-based methods:

```dart
// Clear intent - returns User object
final user = await client.requestJson<User>(
  method: HttpMethod.get,
  path: '/users/123',
  fromJson: User.fromJson,
);

// Clear intent - returns void
await client.requestVoid(
  method: HttpMethod.delete,
  path: '/users/123',
);
```

### 2. Exception Handling

Two-layer architecture with sealed classes:

```dart
// In BLoC - store domain exception
try {
final data = await _repository.getData();
return emit(State.success(data));
} on AppException catch (e) {
return emit(State.failure(e));
}

// In UI - FailureWidget maps to a localized model internally
FailureWidget.large(exception: exception, onRetry: _retry);
```

### 3. Repository Executors

Decorator pattern for cross-cutting concerns, composed in DI modules from a
single local `base` and injected into repositories via constructor params:

```dart
// In the repository's registration closure:
final base = const RawRepositoryExecutor()
        .withErrorHandling()  // Convert exceptions (innermost)
        .withRetry();         // 3 attempts, linear backoff

// In the repository:
Future<List<User>> getUsers() {
   return _executor.execute(() => _dataSource.getUsers());
}
```

Caching is a `RepositoryCache` collaborator, not a decorator. See
[docs/guides/repository_executor.md](docs/guides/repository_executor.md).

### 4. Theme System (UIKit)

Centralized, flat theme (no shadows or elevation — surfaces are separated by borders). Widgets read semantic role
tokens, never raw colors:

```dart
final theme = ThemeProvider.of(context).theme;
final textStyles = ThemeProvider.of(context).textStyles;

AppCard(child: Text('Hello', style: textStyles.mediumBody14.copyWith(color: theme.accent)))
```

### 5. Localization

Multi-package localization support:

```dart
// Main app
Localizer.of(context).login

// Toolkit (error messages)
ToolkitLocalizer.of(context).errorMessageNoConnection

// UIKit (widget labels)
UikitLocalizer.of(context).retry
```

---

## Testing

The template includes comprehensive tests:

```bash
# Run all tests
fvm flutter test --concurrency 4

# Logic coverage, with generated and wiring files left out
utils/testing/coverage.sh
open coverage/html/index.html
```

Each feature has BLoC, repository, data source and integration-flow tests under `test/features/`.
`test/architecture/` checks layer and feature boundaries. Smoke-test the running app with
[docs/guides/quick_regression.md](docs/guides/quick_regression.md).

---

## Code Generation

The template uses several code generators:

```bash
# Routes, JSON, Freezed models
fvm flutter pub run build_runner build --delete-conflicting-outputs

# Exception mappers (custom tool)
dart run utils/generators/generate_exception_mapper.dart

# Localization files
fvm flutter --no-color pub global run intl_utils:generate

# Asset references: the app (root spider.json) and the UIKit (its own spider.json)
spider build
cd packages/starter_uikit && spider build
```

App icons and the native splash screen are generated manually from
`assets/external/logo.png` — `flutter_launcher_icons`/`flutter_native_splash`
are not dependencies of this template.

---

## Available Packages

### Starter Toolkit (Shared Utilities)

**What it provides:**
- API client with type-safe methods
- Exception system with sealed classes
- Repository executors (retry, error handling) + `RepositoryCache` collaborator for keyed TTL caching
- `MockNetworkBehavior` (shared latency and random failures for mock data sources)
- `CrashReporter` interface (Firebase Crashlytics or no-op)
- Date/time helpers and extensions
- Form validators and formatters
- BLoC utilities

**Use it for:** Shared business logic across multiple apps

[📖 Toolkit Documentation](packages/starter_toolkit/README.md)

### Starter UIKit (Flutter Widgets)

**What it provides:**
- Status widgets (loading, empty, error states, `AppStatusScreen`)
- App bars (title, base, transparent)
- Buttons (elevated, outlined with loading)
- Form components (text fields, dropdowns, date pickers)
- Surfaces (`AppCard`, `GroupedRowsCard`, `AppListTile`, `StatusPill`) and the accessible tap target `AppTapArea`
- Notifications (snackbar)
- Flat navy theme system (light/dark mode; `AppColors` palette, `AppTheme` role tokens, `AppRadii`)
- Exception UI mapper
- Interactive example app

**Use it for:** Consistent UI across apps sharing design

[📖 UIKit Documentation](packages/starter_uikit/README.md)

### Request Logger (In-App HTTP Logger)

**What it provides:**
- `RequestLogger.dioInterceptor()` capturing requests, responses and errors (last 100 calls, in memory)
- Redaction of credential headers, token and password fields and OTP codes before anything is stored
- Log list and details screens with search, filters, a JSON viewer and "Copy cURL"
- Toggled by the environment pill or the optional floating pill; also opened from the dev menu
- In the app, a settings action in the log's top bar opens the dev menu

Wired into Dio and the environment pill only in environments with `showBanner` (`dev`, `mock`), never in `prod`.

**Use it for:** Inspecting backend traffic on a test build without a proxy

[📖 Request Logger Documentation](packages/request_logger/README.md)

### Starter Lints (Custom Lint Rules)

**What it provides:** custom `custom_lint` rules covering widget structure,
BLoC discipline, layer boundaries, naming, formatting and theming — see
[packages/starter_lints/README.md](packages/starter_lints/README.md) for the
full list with examples.

**Use it for:** Enforcing consistent code style across the project

[📖 Lints Documentation](packages/starter_lints/README.md)

### Starter Test Support

`packages/starter_test_support` holds test helpers the app and the packages share: `MockJsonApi`, `settle`,
`FieldEditor`, `dispatchTwiceWhileHeld` and a fake Dio adapter.

---

## Documentation

The template includes extensive documentation:

- **[AGENTS.md](AGENTS.md)** - Comprehensive guide for Codex and agentic coding assistants
- **[CLAUDE.md](CLAUDE.md)** - Companion guide for Claude Code workflows
- **[AI Context](docs/ai-context/)** - Concise AI-friendly cheat-sheets per topic
- **[Architecture Guide](docs/guides/architecture.md)** - Three-layer architecture, dependency inversion
- **[BLoC Rules](docs/rules/bloc.md)** - Freezed states/events, state shapes, handler rules, UI integration
- **[Code Review Guide](docs/guides/code_review.md)** - Severity-based review checklist
- **[Common Problems](docs/guides/common_problems.md)** - Recipes: sign-out, stale data across screens, form errors, large text
- **[Deployment Guide](docs/guides/deployment.md)** - TestFlight & Firebase App Distribution CI/CD, fastlane, secrets
- **[Estimation Guide](docs/guides/estimation.md)** - Story-point estimation method
- **[Mocking Guide](docs/guides/mocking.md)** - `Mock*DataSource` twins, scenarios, `MockNetworkBehavior`
- **[Networking Guide](docs/guides/networking.md)** - The two Dio clients, interceptor order, proxy
- **[Pagination Guide](docs/guides/pagination.md)** - `PaginatedData`, load-more, refresh
- **[Polymorphism Guide](docs/guides/polymorphism.md)** - Sealed/UI-model patterns instead of repeated enum switches
- **[Quick Regression](docs/guides/quick_regression.md)** - Manual smoke pass over the running app
- **[Repository Executor Guide](docs/guides/repository_executor.md)** - Error handling, retry, caching composition
- **[Exception Handling](docs/guides/exception_handling.md)** - Two-layer exception system, code generation
- **[Structure Guide](docs/guides/structure.md)** - File organization, feature layout
- **[Testing Guide](docs/guides/testing.md)** - Testing strategies, patterns, best practices
- **[Code Standards](docs/rules/code_standards.md)** - Objective, tool-enforced, and architecture rules + lint mapping
- **[Code Preferences](docs/rules/code_preferences.md)** - Personal/AI-session stylistic conventions
- **[Git Workflow](docs/rules/git_workflow.md)** - Branch / commit / PR naming
- **[Naming Conventions](docs/rules/naming.md)** - Consistent naming patterns
- **[UIKit Rules](docs/rules/uikit.md)** - Token-only theming, widget folder layout, gallery + test per widget

---

## Customization Guide

### Add New Features

1. Create feature directory: `lib/features/my_feature/`
2. Follow the feature structure pattern (data, domain, model, ui, configs)
3. Create DI module extending `AppModule` (see `AccountModule` in `lib/features/account/configs/`)
4. Register module in `lib/core/di/app_configurator.dart`
5. Add routes to `lib/core/router/app_router.dart`
6. Write tests in `test/features/my_feature/`

### Customize Theme

Edit theme files in `packages/starter_uikit/lib/theme/`:
- `app_colors.dart` - Raw palette (navy brand, slate/ink neutrals)
- `app_theme.dart` - Semantic role tokens per brightness (`AppTheme.light()` / `.dark()`)
- `app_radii.dart` - Corner-radius scale
- `app_text_styles.dart` - Typography

Preview changes in the UIKit example app (gallery). Widgets must read `AppTheme` tokens only — see [docs/rules/uikit.md](docs/rules/uikit.md).

### Add Localizations

1. Create `lib/l10n/intl_[lang].arb`
2. Run: `fvm flutter --no-color pub global run intl_utils:generate`
3. Repeat in `packages/starter_toolkit` and `packages/starter_uikit`
4. Add the language to `languageOptionsAvailable` (`lib/core/preferences/model/language_option.dart`)

---

## Common Tasks

### Add New Exception Type

1. Create exception class with `@ExceptionUiConfig`:
   ```dart
   @ExceptionUiConfig(
     titleKey: 'errorTitle',
     descriptionKey: 'errorDescription',
     snackbarKey: 'errorSnackbar',
   )
   final class MyException extends AppException {
     const MyException();
     // ...
   }
   ```

2. Run generator:
   ```bash
   dart run utils/generators/generate_exception_mapper.dart
   ```

3. Add localization keys to ARB files

### Change Main Locale

1. Update `pubspec.yaml` in all packages: `main_locale: [code]`
2. Create main ARB file: `lib/l10n/intl_[code].arb`
3. Regenerate: `fvm flutter --no-color pub global run intl_utils:generate`

---

## Tech Stack

**Core:**
- Flutter 3.44.5 (managed via FVM)
- Dart SDK ^3.12.0

**State Management:**
- flutter_bloc 9.1.1
- freezed 3.2.3

**Navigation:**
- auto_route 11.1.0

**Dependency Injection:**
- get_it 9.2.1

**Networking:**
- dio 5.10.0

**Storage:**
- flutter_secure_storage 10.3.1

**Forms:**
- flutter_form_builder 10.3.0

**Localization:**
- intl 0.20.2
- intl_utils 2.8.14

**Testing:**
- bloc_test
- mocktail

---

## License

No license file is currently included — treat this repository as all-rights-reserved
until one is added. Add a `LICENSE` file matching your intended terms (e.g. MIT)
before relying on others being able to freely use or fork this template.
