# Starter Lints

Custom lint rules for flutter_starter project.

## Status

**Active** - Enabled in `analysis_options.yaml` with `custom_lint` plugin.

## Available Lints

| Lint | Severity | Description |
|------|----------|-------------|
| `avoid_widget_functions` | WARNING | Prohibit helper functions and methods returning widgets |
| `prefer_arrow_except_build` | WARNING/INFO | Arrow for callbacks, block for `build()` only |
| `always_spread_in_collections` | INFO | Require `if (cond) ...[Widget()]` |
| `bloc_no_bloc_dependency` | WARNING | BLoCs cannot inject other BLoCs |
| `blank_line_before_return` | INFO | Require blank line before return |
| `blank_line_before_emit` | INFO | Require blank line before `emit(...)` |
| `sort_constructor_params` | INFO | Order: required → defaults → optional → super |
| `no_flutter_in_data_domain` | ERROR | No Flutter, `flutter_bloc`, `starter_uikit` or `dart:ui` imports or exports under `data/` or `domain/` |
| `braces_in_flow_control` | WARNING | `for`/`while`/`do` always braced; multi-line `if` braced |
| `no_hardcoded_colors` | WARNING | No `Color(...)` / `Colors.X` / `AppColors.X` outside theme/constants/tokens/converters |
| `avoid_build_context_field` | WARNING | Don't store `BuildContext` as a field |
| `avoid_mutable_bloc_fields` | WARNING | BLoC/Cubit instance fields must be final and not collections (subscriptions, controllers, timers, cancel tokens exempt) |
| `prefer_map_or_null` | INFO | `mapOrNull`/`whenOrNull` over `maybeMap`/`maybeWhen` with empty `orElse` (Freezed pattern methods only) |
| `prefer_bool_default` | INFO | Avoid `bool?` parameters — use a default value |
| `avoid_naming_antipatterns` | WARNING/INFO | No `Impl` suffix or `Module` in `*Repository`/`*DataSource`/`*Bloc`/`*Service` names (WARNING); no `Model` suffix on classes under `model/` (INFO) |
| `bloc_listener_builder_usage` | INFO | No Freezed 2 pattern methods in a `BlocListener`/`BlocBuilder`/`BlocConsumer` (legacy code only) |
| `class_size_warning` | INFO | Class exceeds 100 lines — consider splitting for SRP (generated, `example/`, `external/` and `l10n/` files skipped) |
| `max_widget_nesting` | INFO | `build()` widget nesting exceeds 8 levels — extract subtrees |
| `multi_line_ternary` | INFO | Ternary over 10 lines (or 5+ lines when nested) — use if/else with early return |
| `theme_in_build_only` | WARNING | Don't store `AppTheme`/`AppTextStyles`/`ThemeData` as fields or constructor params — read in `build()` |
| `no_manual_copy_with` | INFO | No hand-written `copyWith` in a non-`@freezed` `*State` class under `ui/**/bloc/` |
| `avoid_abstract_name_prefix` | INFO | No `I`/`Abstract` prefix on abstract, sealed, interface or mixin types (`IOSSettings`-style acronyms pass) |
| `bloc_inline_event_handler` | INFO | `on<Event>(...)` in a BLoC takes a tear-off `_onX` or a closure that only calls one own method |
| `no_manual_bloc_hierarchy` | INFO | Events/states in bloc folders or `*_bloc`/`*_cubit` files are `@freezed`, not hand-written subclasses |
| `match_file_name_to_class` | INFO | A file under `lib/` is named after one of its public classes, enums or mixins |
| `prefer_named_parameters` | INFO | 5+ positional parameters → named parameters (`@override` methods skipped) |
| `ui_skips_data_layer` | ERROR | A `ui/` file never imports or exports a `data/` file (shared `starter_toolkit/data/exceptions/` exempt) |
| `avoid_getit_outside_ui` | ERROR | No `sl`/`getIt`/`GetIt.I`/`GetIt.instance` in `data/`, `domain/`, `model/` or inside a BLoC/Cubit (`configs/`, `di/` exempt) |
| `no_raw_http_calls` | ERROR | No request call on a `package:dio` `Dio` outside `starter_toolkit/lib/data/{client,interceptor}/`, `lib/core/data/` and mock twins — use `ApiClient` |
| `repository_data_source_roles` | ERROR | `*Repository` is concrete; `*DataSource` is abstract in `domain/` and concrete in `data/` (mock twins skipped) |

> **Note on legacy Freezed rules:** `prefer_map_or_null` and `bloc_listener_builder_usage` target the generated Freezed 2 pattern-matching methods (`when`/`map`/`maybeMap`/`mapOrNull` families). This project does not call them, so these rules only fire on code that does. New code should use Dart `switch` expressions and `if-case` pattern matching on the sealed state classes.

## Usage

The lints are already configured in the project:

1. **Dependencies** in root `pubspec.yaml`:
```yaml
dev_dependencies:
  custom_lint: ^0.8.1
  starter_lints:
    path: ./packages/starter_lints
```

2. **Enabled** in `analysis_options.yaml`:
```yaml
analyzer:
  plugins:
    - custom_lint
```

3. **Run manually** (optional):
```bash
fvm dart run custom_lint
```

## Suppressing a rule

Fix the code first. If the code is right as it is, ignore the rule for the whole file and say why:

```dart
// ignore_for_file: class_size_warning — one screen's layout reads best in one place
```

- Every starter lint reads this form. Several codes go comma-separated, then the reason. `type=lint` silences them all.
- custom_lint on its own would read `rule — reason` as one unknown code; the shared `StarterLintRule` base fixes that.
- A line-level `// ignore: <rule>` is custom_lint's own handling and takes no `—` reason on the same line. Put the
  reason on the line above.

## Testing the rules

`lint_fixtures/` is a standalone package with one folder per covered rule. A bad case carries
`// expect_lint: <rule>`, so a rule that stops firing, or starts firing on a clean case, fails the run.

```bash
cd packages/starter_lints/lint_fixtures && fvm dart pub get && fvm dart run custom_lint
```

Add a folder there when you add or change a rule. The path helpers in `lib/src/layer_paths.dart` have unit tests:

```bash
cd packages/starter_lints && fvm dart test
```

## Lint Details

### avoid_widget_functions

Detects helpers that return a widget, a nullable widget or a `List`/`Iterable` of widgets. An arrow body with no
declared return type counts too.

- Any `_build*` method or function is reported.
- Under `lib/`, so is any private method and any private or local function, whatever its name.
- A builder callback (a function whose first parameter is a `BuildContext`) is exempt unless it is named `_build*`.
- `@override` methods and files under an `external/` folder are skipped.

```dart
// Bad
Widget _buildHeader() => Container();
List<Widget> _rows() => [const Divider()];

// Good
class HeaderWidget extends StatelessWidget { ... }
```

### prefer_arrow_except_build

Enforces arrow syntax for callbacks, except `build()` method.

```dart
// Good - arrow for callbacks
onPressed: () => _submit(),
builder: (context, state) => Text(state.value),

// Bad - unnecessary block body
onPressed: () {
  return _submit();
},

// Bad - arrow in build
Widget build(BuildContext context) => Container();

// Good - block in build
Widget build(BuildContext context) {
  return Container();
}
```

### always_spread_in_collections

Enforces the spread operator after `if`/`else` in list, set and map literals, and after `for` in lists.

```dart
// Bad
children: [
  if (show) Widget(),
]

// Good
children: [
  if (show) ...[
    Widget(),
  ],
]
```

### bloc_no_bloc_dependency

Prevents BLoCs from depending on other BLoCs: a class extending `BlocBase` may not have a field or constructor parameter whose type is one too.

```dart
// Bad
class MyBloc extends Bloc<E, S> {
  final OtherBloc _otherBloc;  // Violation
}

// Good - Use UI layer for coordination
MultiBlocListener(...)
```

### blank_line_before_return

Requires a blank line before return statements for readability.

```dart
// Bad
final result = calculate();
return result;

// Good
final result = calculate();

return result;
```

### blank_line_before_emit

Requires a blank line before an `emit(...)` statement (also `await emit(...)`) that follows another statement in the
same block. A comment right above the call belongs to it, so the blank line goes above the comment. `return emit(...)`
is covered by `blank_line_before_return`.

```dart
// Bad
final data = PaginatedData.fromApi(firstPage);
emit(state.copyWith(data: data));

// Good
final data = PaginatedData.fromApi(firstPage);

emit(state.copyWith(data: data));
```

### sort_constructor_params

Enforces constructor parameter ordering for consistency.

**Order:** required → defaults → optional → super (named parameters only)

```dart
// Bad
const MyWidget({
  super.key,              // super should be last
  this.title,             // optional before required
  required this.onTap,
});

// Good
const MyWidget({
  required this.onTap,    // 1. required
  this.color = Colors.blue, // 2. with default
  this.title,             // 3. optional (nullable)
  super.key,              // 4. super last
});
```

### no_flutter_in_data_domain

Forbids importing or exporting `package:flutter/`, `package:flutter_bloc/`, `package:starter_uikit/` or `dart:ui` in a file under a `data/` or `domain/` folder below `lib/`. Folders above the last `lib/` do not count, so a checkout inside a directory named `data` changes nothing. Only the presentation layer may depend on Flutter — keeping the lower layers Flutter-free makes them reusable and easy to unit-test.

```dart
// File: lib/features/user/data/api_user_data_source.dart
// Bad
import 'package:flutter/foundation.dart';

// Good — pure-Dart alternative
import 'package:meta/meta.dart';
```

### braces_in_flow_control

`for`, `while`, and `do` always require braces. An `if` needs them when its body is on a different line than the condition; a single-line `if (cond) doIt();` is fine. An `else` body always needs braces (`else if` chains are fine).

```dart
// Bad
for (final item in items)
  process(item);

if (ready)
  emit(MyState.ready());

// Good
for (final item in items) {
  process(item);
}

if (ready) emit(MyState.ready());          // single-line is allowed
if (ready) {
  emit(MyState.ready());                   // multi-line needs braces
}
```

### no_hardcoded_colors

No raw `Color(0xFF...)`, `Colors.X`, `CupertinoColors.X` or palette `AppColors.X` references outside `**/theme/**`, `**/constants/**`, `**/tokens/**`, or `**/converters/**` (folders below `lib/` or `test/`). The one palette constant allowed anywhere is `AppColors.transparent`. UI must consume colors via `ThemeProvider` so the design system stays the source of truth.

```dart
// Bad — anywhere outside theme/constants/tokens
Container(color: Color(0xFF0066CC))
Container(color: Colors.blue)
Container(color: AppColors.navy700)

// Good
final theme = ThemeProvider.of(context).theme;
Container(color: theme.primary)
```

### avoid_build_context_field

Storing `BuildContext` as a field invites use-after-dispose bugs because `BuildContext` becomes invalid after rebuilds and unmounts.

```dart
// Bad
class MyService {
  MyService(this._context);
  final BuildContext _context;
}

// Good — pass context to the methods that need it
class MyService {
  void show(BuildContext context) { ... }
}
```

### avoid_mutable_bloc_fields

BLoC/Cubit subclasses (anything extending `BlocBase`) must keep instance fields `final`, and a `final` `List`, `Map` or `Set` field is reported too: mutable data lives in the Freezed state. `StreamSubscription`, `StreamController`, `Timer` and `CancelToken`, alone or inside a collection, are exempt because they are infrastructure, not state. `static` and `const` fields are skipped.

```dart
// Bad
class UserBloc extends Bloc<UserEvent, UserState> {
  int _retries = 0;          // mutable instance field
  String _query = '';
}

// Good — keep state in the Freezed class
@freezed
abstract class UserState with _$UserState {
  const factory UserState({
    required int retries,
    required String query,
  }) = _UserState;
}

class UserBloc extends Bloc<UserEvent, UserState> {
  late final StreamSubscription<User> _subscription;  // exempt
  Timer? _debounce;                                    // exempt
}
```

### prefer_map_or_null

When `maybeMap` / `maybeWhen` carries an empty `orElse: () {}`, the call is doing nothing for the unhandled cases — `mapOrNull` / `whenOrNull` says that more directly.

**Note:** this rule applies to code that calls the generated `maybeMap`/`maybeWhen` methods. New code should use Dart `if-case` / `switch` pattern matching on the sealed state classes.

```dart
// Bad
state.maybeMap(
  failure: (s) => showError(s.exception),
  orElse: () {},
);

// Good
state.mapOrNull(
  failure: (s) => showError(s.exception),
);
```

### prefer_bool_default

`bool?` parameters force callers and consumers to handle three states. Pick a sensible default and use a non-nullable `bool`. If the third state has meaning, model it as an enum.

```dart
// Bad
void configure({bool? loud}) { ... }

// Good
void configure({bool loud = false}) { ... }

// Or — when null is meaningful
enum LoudPolicy { off, on, system }
void configure({LoudPolicy loud = LoudPolicy.system}) { ... }
```

### avoid_naming_antipatterns

Flags class names that describe the mechanism instead of the thing. Severity differs per case.

- `Impl` suffix (WARNING): `TaskDataSourceImpl` → `ApiTaskDataSource`.
- `Module` inside a `*Repository`, `*DataSource`, `*Bloc` or `*Service` name (WARNING): `ModuleRepository` → `FeatureRepository`.
- `Model` suffix on a class in a `model/` or `models/` folder (INFO; `*UiModel` is exempt): `PaymentCategoryModel` → `PaymentCategory`.

### theme_in_build_only

Theme types (`AppTheme`, `AppTextStyles`, `ThemeData`) must not be stored in instance fields or passed as constructor parameters. Each widget reads `ThemeProvider.of(context)` inside `build()`. Files under `/theme/` are exempt.

```dart
// Bad
class Card extends StatelessWidget {
  const Card({required this.theme, super.key});
  final AppTheme theme;
}

// Good
Widget build(BuildContext context) {
  final theme = ThemeProvider.of(context).theme;
  ...
}
```

### class_size_warning

Reports a class longer than 100 lines as a guideline, not a hard rule (suppress with `// ignore_for_file: class_size_warning — <why>` when a class is cohesive). Skipped: `*.g.dart`, `*.freezed.dart`, `*.config.dart`, and files under an `example/`, `external/` or `l10n/` folder below `lib/` or `test/`.

### max_widget_nesting

Reports a `build()` or `buildWithChild()` method whose widget tree is nested deeper than 8 levels — extract subtrees into widget classes.

### multi_line_ternary

Reports a ternary spanning more than 10 lines, or 5 or more lines when it contains a nested ternary — rewrite as `if`/`else` with an early return.

### bloc_listener_builder_usage

Legacy Freezed 2 only: reports `when`, `maybeWhen`, `whenOrNull`, `maybeMap` or `mapOrNull` anywhere in the `listener` or `builder` of a `BlocListener`, `BlocBuilder` or `BlocConsumer`. A listener uses `if-case` / `is`, a builder an exhaustive `switch` over the sealed state. This project does not call those methods, so the rule does not fire on its code.

### no_manual_copy_with

A `*State` class under `ui/**/bloc/` with a hand-written `copyWith` and no `@freezed` — make the state `@freezed` and use the generated `copyWith`.

### avoid_abstract_name_prefix

Abstract types carry the plain name: `ITaskDataSource` → `TaskDataSource`, `AbstractLogger` → `Logger`. `I` must be followed by an upper and a lower letter, so acronyms such as `IOSSettings` pass.

### bloc_inline_event_handler

A closure that only subscribes with `emit.forEach` or `emit.onEach` is allowed too.

```dart
// Bad
on<_RefreshedEvent>((event, emit) => emit(state.copyWith(isLoading: true)));

// Good
on<_RefreshedEvent>(_onRefreshed);
on<_RefreshedEvent>((event, emit) => _onRefreshed(event, emit));
```

### no_manual_bloc_hierarchy

In a `bloc/`, `blocs/`, `cubit/`, `*_bloc/` or `*_cubit/` folder, or a `*_bloc.dart`/`*_cubit.dart` file, a `*Event`/`*State` class that is sealed/abstract, extends or implements another class without `@freezed` is reported. Flutter `State<T>` and `*Widget` subclasses are skipped.

### match_file_name_to_class

`TaskRepository` lives in `task_repository.dart`. One matching public class, enum or mixin is enough; extension-only, function-only and part files, and files outside `lib/` (scripts) are skipped.

### prefer_named_parameters

A function, method or constructor with 5 or more positional parameters is reported on its parameter list. `@override` methods are skipped — the supertype owns the signature.

## Architecture lints (ERROR)

Generated files, `*_test.dart` files and files outside `lib/` are skipped by all four.

### ui_skips_data_layer

A file under `ui/` goes through a BLoC and a domain repository. Importing or exporting anything under a `data/` folder — a relative path that climbs into `data/`, or a `package:` path with a `data` segment, mock twins included — is an error. `package:starter_toolkit/data/exceptions/` is exempt: `AppException` is the error type every layer catches.

### avoid_getit_outside_ui

`sl`, `getIt`, `GetIt.I` and `GetIt.instance` are reported in `data/`, `domain/` and `model/` folders and inside a class extending `*Bloc`/`*Cubit`: take the dependency through the constructor there. `configs/` and `di/` modules are exempt.

### no_raw_http_calls

A request method (`get`, `post`, `put`, `patch`, `delete`, `head`, `request`, `fetch`, `download` and their `*Uri` forms) on a value whose type is `package:dio`'s `Dio` is an error. Declare the call on a DataSource that uses `ApiClient`. Exempt: `starter_toolkit/lib/data/client/` and `starter_toolkit/lib/data/interceptor/` (the client and the interceptors that replay requests), the app's `lib/core/data/`, and mock twins (`mock/` folder, `mock_*`/`fake_*` files).

### repository_data_source_roles

The class name tells the role: a `*Repository` is concrete (A1); a `*DataSource` is abstract in `domain/` and implemented in `data/` (A2). `abstract`, `interface` and `sealed` count as abstract. Mock twins and `Mock*`/`Fake*` classes are skipped.

## License

[MIT](./LICENSE).
