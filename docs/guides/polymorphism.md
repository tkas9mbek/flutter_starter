# Polymorphism Guide

How to replace repeated `switch`/`if` chains, duplicated algorithms, flag parameters and scattered
null checks with a type that carries its own behavior — and when *not* to, because Dart 3 `sealed`
types with an exhaustive `switch` often solve it in one place.

Detail source for [`../rules/code_preferences.md` § 14](../rules/code_preferences.md#prefer-polymorphism-over-a-repeated-switch-openclosed).
Rule IDs `POLY-*`: [`../ai-context/polymorphism.md`](../ai-context/polymorphism.md).

Related: BLoC state variants → [`bloc.md`](../rules/bloc.md) (states are not UI models);
retry/error decorators → [`repository_executor.md`](./repository_executor.md); reviewing a repeated
switch → [`../ai-context/code_review.md`](../ai-context/code_review.md) `REUSE-*`.

> **Where to look.** The Notebook feature (`lib/features/note/`) has a live case for most rungs. Code blocks
> are abridged from it unless marked **Illustrative**. In a dev build, "Patterns" (Settings → About) lists each
> pattern with its file and a live example.

---

## The one rule

**Every enum or sealed type gets one `switch` per concern, and that switch lives in one place.**

The *N-th copy* of a `switch` is the problem, not the switch. Adding a variant should mean one new
case in one file (plus a compiler error at every exhaustive switch that forgot it).

The repo already does this for exceptions: `AppException` is a sealed hierarchy
(`packages/starter_toolkit/lib/data/exceptions/app_exception.dart`), the single switch is
`ExceptionUiMapper.map` (`packages/starter_uikit/lib/utils/mappers/exception_ui_mapper.dart`), and
`FailureWidget` / `NotificationSnackBar` read `uiModel.description` / `canRetry` without switching
on the exception.

---

## Decision ladder

Climb only as far as the variation forces you.

| Variation looks like | Use | Real example |
|---|---|---|
| 1–2 simple values; each site tweaks one style | Inline `if` / ternary | `task.isCompleted` in `lib/features/task/ui/calendar/widget/task_timeline_item_card.dart` |
| Closed set; rendering only; **one** consumer | `sealed` + exhaustive `switch` there | `CalendarStatusBody` over `CalendarStatus` (`lib/features/task/ui/calendar/widget/calendar_status_body.dart`) |
| Same type switched in **3+ places**; differences are **data** | Value-variant UI model — `from()` holds the only switch | `NoteKindUiModel` (`lib/features/note/ui/feed/model/note_kind_ui_model.dart`) |
| 3+ values with differing **behavior** (event, fields, validation) | Behavior-variant UI model — `sealed` base, private `final` subclass per value | `NoteActionUiModel`, `NoteEditorUiModel` |
| Variant *derived* from domain data, carries payload, one widget renders it | `@freezed sealed` union with `from()` | `NoteRowUiModel` ([Payload variant](#payload-variant)) |
| Behavior varies by **caller or environment** | Strategy — inject abstract type, choose in DI | `AttachmentPickerDataSource` + `mockOrProd` (`lib/core/di/mock_or_prod.dart`) |
| Same skeleton, different steps | Template Method (subclasses) or private shared method (one class) | `NoteEditorUiModel.fields`; `TasksListBloc._load` |
| Stacking optional behaviors | Decorator / mixin / collaborator — never 3-deep inheritance | `withErrorHandling().withRetry()`; `RefreshableBloc` |
| Collaborator that may be "absent" | Null Object | `MockNetworkBehavior.instant()` |

Threshold: UI model when 3+ values drive differing labels/icons/actions or the switch is already in
3+ files (`REUSE-1`).

---

## Code smells

### Smell 1: the same conditional in many widgets

**Real — below the threshold today.** The task screens branch on the `bool task.isCompleted`. The label and color
live once, in `TaskStatusPill` (`lib/features/task/ui/common/widget/task_status_pill.dart`), and the timeline card
adds one color ternary. Leave it alone. The day `isCompleted` becomes `status: TODO | IN_PROGRESS | DONE`, each
site becomes a `switch (task.status)`; the next status means several edits, or a `_ =>` arm that silently renders
it as `todo`. Fix: [UI Model Pattern](#ui-model-pattern).

### Smell 2: the same algorithm with small differences

**Real, both sides.** `TasksListBloc._load(emit)` holds the load-emit-catch sequence, called by
`_onRequested` and `_onRefreshed`. `CalendarBloc` still repeats the same
`try { … } on AppException catch` body in `_onDateSelected` and `_onRefreshed`, differing only in
which date it reads — a `REUSE-2` finding: extract and parameterize.

### Smell 3: boolean flags and long parameter lists

Flags that describe a variant without naming it — `TaskTile(showTimeRange:, showDescription:,
dismissible:, compact:)` (illustrative) makes the caller know which combination is "timeline card".
**Real fix shape:** `FailureWidget` is abstract; `const factory FailureWidget.large` / `.small`
redirect to private subclasses that each own their layout. The call site names the variant.

### Smell 4: null checks everywhere

An optional collaborator leaks `await _network?.simulate()` into every mock method. **Real fix:**
twins hold a non-nullable `MockNetworkBehavior`; tests pass `.instant()` — see
[Null Object](#null-object).

---

## Dart 3 first: sealed types and exhaustive switch

Before adding a class, check whether a `sealed` type with **one** exhaustive `switch` suffices.

**Real.** `CalendarStatus` (`@freezed sealed`) is mapped by exactly one `switch` in
`CalendarStatusBody` (`lib/features/task/ui/calendar/widget/calendar_status_body.dart`) — rendering
only, one consumer, no UI model. `AppException` → `ExceptionUiMapper.map` → `ExceptionUiModel` →
`FailureWidget` / `NotificationSnackBar` is a value-variant UI model already shipped.

- Never write `default:` / `_ =>` over an enum or sealed type you own — the non-exhaustive
  error is the feature. (`AppException.fromDioResponse` defaults on an `int?` status code, an open
  set — the legitimate use.)
- When a second widget needs the same switch, move it into a `from()` factory. Three is the review
  threshold; two is the smell.

---

## UI Model Pattern

**When:** a domain enum/sealed type renders differently per value (labels, icons, actions) with 3+
values or 3+ call sites. **How:** one presentation type whose `from(…)` factory holds the *only*
switch; widgets resolve it once and read fields; BLoCs never see it.

| Concern | Rule |
|---|---|
| Folder | `ui/{subfeature}/model/`; shared by two subfeatures → `ui/common/model/`; feature-agnostic → `packages/starter_uikit/lib/models/` (`ExceptionUiModel`) |
| Name | `<Feature><Thing>UiModel`. `NAME-2` forbids a `Model` suffix on *domain* types; the `avoid_naming_antipatterns` lint exempts `UiModel`. `*Helper` / `*Mapper` / `*Model` are wrong here |
| Domain enum | Pure Dart in `model/`, wire mapping only — no `Localizer`, no `UiSvgIcons` (`ARCH-1`) |
| BLoC state/event | Holds the domain enum/model, never the UI model (`BLOC-5`); the widget maps at render time |

### Value variant — data-only differences

One class, `from()` holds the switch. The filter chips, the kind picker and the details header read its fields.

```dart
// lib/features/note/ui/feed/model/note_kind_ui_model.dart (abridged)
class NoteKindUiModel {
  const NoteKindUiModel({required this.label, required this.icon});

  factory NoteKindUiModel.from(NoteKind kind, Localizer localizer) => switch (kind) {
    NoteKind.task => NoteKindUiModel(label: localizer.noteKindTask, icon: UiSvgIcons.checkMark),
    NoteKind.event => NoteKindUiModel(label: localizer.noteKindEvent, icon: UiSvgIcons.calendarDates),
    // memory, checklist, link likewise
  };

  final String label;
  final String icon; // asset path from UiSvgIcons
}

// Widget: resolve once, then read fields.
final kindUi = NoteKindUiModel.from(kind, Localizer.of(context));
```

- Pass `Localizer` / `AppTheme` into `from()`; never store a `BuildContext`.
- A getter on the enum is enough when the value needs no `Localizer` and lives outside `domain/`:
  `ThemeModeOption.themeMode` / `resolveTheme` (`lib/core/preferences/model/theme_mode_option.dart`).

### Behavior variant — values differ in behavior

Use it when a variant must do something different, such as dispatch another event or ask for confirmation. A value
variant would bring `if (action == …)` back to the call site.

```dart
// lib/features/note/ui/details/model/note_action_ui_model.dart (abridged)
sealed class NoteActionUiModel {
  const NoteActionUiModel({required this.action, required this.label, required this.icon});

  // The one switch on NoteAction.
  factory NoteActionUiModel.from(NoteAction action, Localizer localizer) => switch (action) {
    NoteAction.complete => _CompleteNoteActionUiModel(localizer),
    NoteAction.delete => _DeleteNoteActionUiModel(localizer),
    // reopen, refreshPreview likewise
  };

  final NoteAction action;
  final String label;
  final String icon;

  bool get needsConfirmation => false;

  NoteDetailsEvent toEvent(Note note); // the behavior that differs
}

// NoteActionsBar: no check of the action or the note kind.
context.read<NoteDetailsBloc>().add(action.toEvent(note));
```

- Subclasses stay **private** in the base class's file; promote one to its own file only when something must
  reference it.
- `sealed` keeps a later `switch` exhaustive. The model returns an **event** the widget `add`s; it never touches a
  BLoC, repository or `BuildContext` (`ARCH-4`, `ARCH-5`). Flows needing more than an event get a flag
  (`needsConfirmation`).

### Payload variant

Variant **computed** from several domain fields, carrying its own payload, rendered in one widget.

```dart
// lib/features/note/ui/feed/model/note_row_ui_model.dart (abridged)
@freezed
sealed class NoteRowUiModel with _$NoteRowUiModel {
  const factory NoteRowUiModel.task({required bool isDone, required bool isOverdue, DateTime? dueDate}) =
      TaskNoteRowUiModel;
  const factory NoteRowUiModel.checklist({required int done, required int total}) = ChecklistNoteRowUiModel;
  // one factory per kind

  factory NoteRowUiModel.from(Note note, {required DateTime now}) => switch (note) {
    TaskNote(:final isDone, :final dueDate) =>
      NoteRowUiModel.task(isDone: isDone, isOverdue: note.isOverdue(now), dueDate: dueDate),
    ChecklistNote(:final items) => NoteRowUiModel.checklist(done: note.doneCount, total: items.length),
    // …
  };
}
```

`NoteFeedTile` does one exhaustive `switch` over the row. If a second widget switches on it, add getters to the
union instead. Without a payload, prefer the value variant.

### Screen and route selection

An enum choosing which screen to push is one `switch` at the navigation call site. If 3+ places
choose, put the route on the model, as `Teaching.route` does. No widget-returning factory classes.

Rules: one switch in `from()`; resolve once at the top of `build` (never `from()` per field);
nothing in BLoC state; context passed in, not stored (`POLY-3`…`POLY-6`).

---

## Strategy

First ask what the behavior follows.

| Behavior follows… | Use | Real example |
|---|---|---|
| a **data value** (the note's kind, the picked file's type) | `from()` on that value (`POLY-3`, `POLY-4`) | `NoteEditorUiModel.from`, `NoteAttachmentStrategy.from` |
| the **environment or the caller** | inject an abstract type, choose in DI (`POLY-8`) | `AttachmentPickerDataSource`: mock or device |

**By environment.** The host holds one field of the abstract type and never asks which one it got. `NoteRepository`
depends on `AttachmentPickerDataSource`; `NoteModule` picks the implementation with `mockOrProd(mock: …, prod: …)`
(`lib/features/note/configs/note_module.dart`). Put the abstract type in `domain/`, implementations in `data/`, the
choice in `configs/`. **Don't** put `bool isMock` or a "which strategy am I holding" switch in the host.

**By data value.** `NoteAttachmentStrategy` (`lib/features/note/model/note_attachment_strategy.dart`) is a `sealed`
base with a private subclass per attachment kind: size check, MIME type, upload fields. It is pure Dart.

**Stateless, one method.** A function type beats a class: `NoteRule<R>` in `NoteRules`, composed into a list per
kind (`lib/features/note/model/note_rules.dart`). An empty list is the Null Object. So are `optionLabelBuilder:`
and `FormValidators.*`.

**A naming trap.** Other codebases call every variation point a `*Strategy`, let it take a `BuildContext` and have
it return widgets. Port the idea, not that shape: here a model returns data or an event, the widget draws it, and
`getIt` stays out of it (`POLY-6`, `ARCH-4`).

---

## Factory

Lightest that fits: (1) a **factory constructor holding the single switch** (`NoteKindUiModel.from`,
most uses); (2) a **static factory from an open input to a closed set** (`AppException.fromDioResponse`,
`AppEnvironment.fromName`); (3) **environment-dependent creation** — the DI module is the factory,
`mockOrProd` the only place that knows both implementations. An abstract-factory *class* is not
needed until several collaborating objects vary together; if it ever is, it lives in `configs/` so
`getIt` never leaks into BLoCs (`ARCH-4`).

---

## Template Method

Base class owns the sequence, subclasses override steps.

```dart
// lib/features/note/ui/editor/model/note_editor_ui_model.dart (abridged)
sealed class NoteEditorUiModel {
  @protected
  List<NoteEditorField> get kindFields; // step: each kind fills it in

  @protected
  bool get supportsAttachments => false; // optional step

  @nonVirtual // the sequence lives here only
  List<NoteEditorField> get fields => [
    NoteEditorField.title,
    ...kindFields,
    if (supportsAttachments) ...[NoteEditorField.attachments],
    NoteEditorField.text,
  ];
}
```

`AppModule.registerDependencies` is the same shape: it runs `unregisterCallbacks` then `register()`, and a feature
module overrides only those (`lib/core/di/app_module.dart`). Inside one class, the idiom is a private method
parameterized by what differs: `TasksListBloc._load` (Smell 2); `CalendarBloc` would use
`_load(DateTime date, Emitter<CalendarState> emit)`.

Mark the template method `@nonVirtual` (`package:meta`, re-exported by `package:flutter/foundation.dart`; a
pure-Dart `domain/` file imports `package:meta/meta.dart` and the package needs `meta` in its pubspec). Dart
still compiles an override, but the analyzer warns, and the analyzer must stay clean — so the order of the
steps is guarded by a tool, not by a comment.

**Don't** add a `BaseTaskBloc` to share a `_load`; share across BLoCs with a mixin
(`RefreshableBloc`, `packages/starter_toolkit/lib/utils/bloc/refreshable_bloc.dart`) or a
collaborator. A template method that `switch`es on `runtimeType` is the conditional again.

---

## Composition over inheritance

Inheritance depth is `abstract base → final concrete`; anything deeper becomes a decorator, mixin or
collaborator.

- **Decorators.** `ErrorHandlingExecutor` and `RetryExecutor` extend `RepositoryExecutorDecorator`,
  composed by `RawRepositoryExecutor().withErrorHandling().withRetry(maxAttempts: 3)`
  (`packages/starter_toolkit/lib/data/repository_executor/`). `TaskRepository` holds *one* executor.
- **Collaborator.** `RepositoryCache` is injected *beside* the executor: it needs a key per call and
  cross-call state `execute(fn)` cannot express.
- **Validators / mixin.** Each `FormValidators.*` checks one thing and call sites compose a list;
  `RefreshableBloc` adds a `refreshing` stream to any BLoC without taking its superclass.

---

## Null Object

A do-nothing implementation of the same interface, injected instead of `null`.

**Real.** `MockNetworkBehavior.instant()` (zero wait, zero failure rate) — every
`Mock*DataSource` holds a non-nullable `MockNetworkBehavior` and always awaits `simulate()`; tests
pass `.instant()` (`../ai-context/mocking.md` `M5`). `AppModule.unregisterCallbacks => const []`
is the null object for "nothing to unregister".

**Illustrative** — an optional cache becomes a `NoOpRepositoryCache extends RepositoryCache` whose
`getOrFetch` just calls `fetch()` and `invalidate` does nothing, not a `RepositoryCache?` with
`?.` at every call.

---

## Testing variants

A UI model, a rule and a strategy by data value are pure Dart: test them as one table of input to expected value
(`test/features/note/model/`). Behavior variants also assert `toEvent`. A strategy by environment is covered by the
feature-flow test (`T2`); add a test per implementation only when it has logic of its own.

`test/architecture/note_kinds_test.dart` keeps the rule honest: it lists the only files that may branch on a note
kind and fails on a `_ =>` arm there. Add a similar spec when a new union spreads across a feature.

---

## Review checklist

Keyed to [`../ai-context/polymorphism.md`](../ai-context/polymorphism.md):

- Same enum/sealed type switched in 3+ places → `REUSE-1`; fix is a `from()` factory (`POLY-1`, `POLY-3`).
- Same try/emit/catch or loop body repeated with one varying input → `REUSE-2` (`POLY-9`).
- `default:` / `_ =>` on a type the PR owns → `POLY-7`.
- UI model in a Freezed state or event → `BLOC-5` / `POLY-5`.
- `TaskStatusModel` / `Helper` / `Mapper` → `NAME-2` / `NAME-3`; it is `TaskStatusUiModel` (`POLY-4`).
- `bool isMock` or `switch (runtimeType)` beside an injected strategy → `POLY-8`.
- Nullable collaborator with `?.` at every call → `POLY-9`.

## See also

- [`../rules/code_preferences.md`](../rules/code_preferences.md) §§ 11, 14 · [`exception_handling.md`](./exception_handling.md) — the shipped `AppException` → `ExceptionUiModel` pipeline
- [`../rules/naming.md`](../rules/naming.md) — `*UiModel` is the presentation suffix
