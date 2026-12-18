# Changelog

All notable changes to starter_lints will be documented in this file.

## [3.4.0] - 2026-12-18

### Changed
- `avoid_getit_outside_ui` also reports the `sl` service locator, besides `getIt`, `GetIt.I` and `GetIt.instance`; the rule name is unchanged

## [3.3.0] - 2026-12-14

New architecture and style lints, and stricter versions of several existing ones. No rule was removed or renamed; code that passed 3.0.0 can now be reported.

### Added
- MIT `LICENSE`
- **Breaking:** four ERROR lints: `ui_skips_data_layer`, `avoid_getit_outside_ui`, `no_raw_http_calls`, `repository_data_source_roles`
- Six INFO lints: `no_manual_copy_with`, `avoid_abstract_name_prefix`, `bloc_inline_event_handler` (subscribing through `emit.forEach`/`emit.onEach` is allowed), `no_manual_bloc_hierarchy`, `match_file_name_to_class`, `prefer_named_parameters` (fires at 5 positional parameters)
- `blank_line_before_emit` (INFO)
- `StarterLintRule` base class, shared `layer_paths` helpers with tests, and a `lint_fixtures/` package with `// expect_lint:` cases

### Changed
- `avoid_widget_functions` also reports, under `lib/`, any private method and any private or local function that returns a widget or a list of widgets, including arrow bodies with no declared type
- `avoid_mutable_bloc_fields` resolves types, applies to any `BlocBase` subtype and reports `final` collections; `Completer` is no longer exempt, `StreamController` now is
- `bloc_no_bloc_dependency` resolves types instead of matching name suffixes, and checks constructor parameters as well as fields
- `no_flutter_in_data_domain` also covers `flutter_bloc`, `starter_uikit` and exports
- `no_hardcoded_colors` covers `CupertinoColors`, prefixed `Colors` and palette `AppColors`
- `bloc_listener_builder_usage` reports every Freezed pattern method in a listener or builder, including `BlocConsumer`
- `always_spread_in_collections` checks `else if` branches and `if` in set and map literals
- `max_widget_nesting` also measures `buildWithChild`
- Folder-based rules look only at folders below `lib/` and `test/`, not the whole path

### Fixed
- `// ignore_for_file: <rule> — reason` is honoured by every rule (custom_lint read it as one unknown rule name, so four suppressions in this repo were dead)

## [3.0.0] - 2026-07-08

### Changed
- **Breaking**: SDK `^3.12.0`; migrated to analyzer 8 / custom_lint_builder 0.8 APIs

## [2.1.0] - 2026-05-14

### Added
- Additional lint coverage used by the template’s stricter 2.1 release workflow
- Ported advisory rules from the parallel `release/2.1.0` line: `avoid_naming_antipatterns`,
  `bloc_listener_builder_usage`, `class_size_warning`, `max_widget_nesting`,
  `multi_line_ternary`, `theme_in_build_only` (all INFO severity)

### Changed
- Updated package version to align with the main app `2.1.0` release

## [2.0.0] - 2025-02-01

### Added
- Initial release with custom lint rules
- **Available Lints:**
  - `avoid_widget_functions` - Prohibit `_build*` functions returning Widget
  - `prefer_arrow_except_build` - Arrow for callbacks, block for `build()` only
  - `always_spread_in_collections` - Require spread operator in collections
  - `bloc_no_bloc_dependency` - BLoCs cannot inject other BLoCs
  - `blank_line_before_return` - Require blank line before return
  - `sort_constructor_params` - Order: required → defaults → optional → super

### Notes
- Integrated with `custom_lint` plugin in `analysis_options.yaml`
- Works with current freezed version (2.x)
