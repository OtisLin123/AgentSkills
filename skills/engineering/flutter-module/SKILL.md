---
name: flutter-module
description: Create a Flutter module — a StatelessWidget View plus its Controller on top of an existing BLoC — with View tests, per the flutter-architecture rulebook. Use when adding one independently operable piece of UI (a list, a detail panel, a filter bar, a form) inside a feature, or wiring a BLoC to UI. A module never navigates or knows where it is placed; composing modules into a routed screen is /flutter-page.
---

# Create Flutter Module

A **module** is one View + one Controller + one BLoC (R-LAY-2). It does one independently operable job and knows nothing about where it is placed. Intents come in through Controller methods; outputs leave through View callbacks.

Run `/flutter-architecture` first. This skill implements its sections 5 (Modules, View, Local UI state) and 6 (Controller). The BLoC comes from `/flutter-bloc`.

```
lib/feature/<feature>/presentation/<module>/
  <module>_view.dart
  <module>_controller.dart
  bloc/                      # from /flutter-bloc
  widget/                    # leaf widgets (the only place for local UI state)
test/feature/<feature>/presentation/<module>/<module>_view_test.dart
```

## Steps

### 1. Scope check

Describe the module's responsibility in one sentence. If the sentence needs "and" to join two things that can each be operated on their own (filter **and** list), make two modules (R-MOD-1). Do not split loading/error/empty states, pagination, or refresh of the same data.

List the module's interface:

* **inputs**: public Controller methods its Page will call (`load(id)`, `setSelected(id)`)
* **outputs**: View callbacks (`onNewsSelected(id)`)

**Done when:** the sentence passes, and inputs and outputs are listed.

### 2. Controller (`<module>_controller.dart`)

A plain class (R-CTRL-1). It takes the BLoC through its constructor and exposes it as `bloc`.

* `init()`: fires the first load event, without awaiting it. A module that needs a parameter (detail by id) does nothing here and waits for its input method (R-CTRL-4, R-CTRL-7).
* Input methods: the API listed in step 1 (R-CTRL-6).
* Awaitable intent: create a `Completer`, `bloc.add(Event(onDone: c))`, await it, and return a View-facing result (often `bool`). The View never sees `Either` or error enums (R-CTRL-2).
* Sync intent: `void`, only `bloc.add` (R-CTRL-3).
* Reload intent (retry, `reload()` after an edit, `load(id)` called by the Page): `void`, adds the event with a Completer nobody awaits; the outcome shows through state (R-CTRL-4).
* Read methods over current state are allowed (R-CTRL-5).
* `dispose()` closes the BLoC (R-CTRL-8).

**Done when:** every intent the View needs exists, and nothing else calls `bloc.add`.

### 3. View (`<module>_view.dart`)

* `StatelessWidget` (R-VIEW-1). Its constructor takes the Controller plus the output callbacks (R-VIEW-5).
* Rebuild only with `BlocBuilder<XxxBloc, XxxState>(bloc: controller.bloc, …)` (R-VIEW-3). Never use `BlocListener`, `BlocConsumer`, or `context.read` (R-VIEW-4).
* Render each `LoadStatus` and the empty state explicitly.
* Gestures call Controller methods or output callbacks, nothing else. No router calls (R-VIEW-6). Never call `init()` or `dispose()` (R-VIEW-2).
* After awaiting a Controller result, module-local feedback (a snackbar) is allowed; check `context.mounted` first (R-VIEW-7).
* While this module's write is in flight (a save), the user cannot leave: a control that leaves the Page (Done next to Save) is an output callback (`onDone`) disabled while saving, and the View wraps its content in `PopScope(canPop: !state.isSaving)` to block back and iOS swipe-back too (R-PAGE-7). That is the only `PopScope` allowed (R-NAV-8). Don't add a BLoC event that only waits.
* Arrangement-only responsiveness uses `AppLayout` (R-VIEW-8).
* Every label, button, hint, snackbar, and placeholder is `context.tr('<feature>.<module>.<meaning>')`, never a literal or a `static const` holding one (R-I18N-1). Add each key to **both** `assets/i18n/en.json` and `assets/i18n/zh_TW.json` (R-I18N-2). Error and status enums from state become keys in the View with a `switch`; state never holds display text (R-I18N-3).

**Done when:** the View has no `setState`, no navigation, no lifecycle calls, and no user-visible string literal.

### 4. Leaf widgets (`widget/`)

Leaf widgets follow the same text rule as the View: `context.tr`, no literals (R-I18N-1).

Local UI state (`setState`, `ValueNotifier`, `TextEditingController`, `FocusNode`, `AnimationController`, password visibility, expand/collapse) lives only in leaf widgets that hold neither a Controller nor a `BlocBuilder` (R-LOCAL-1). A value that is submitted, carried out of the page, shared between widgets, or tested belongs in the BLoC instead (R-LOCAL-2, R-LOCAL-3). A text field is the usual case of both: the leaf widget owns the `TextEditingController`, and forwards each change through `onChanged` to a Controller intent that writes the value into the BLoC (R-LOCAL-3's text-input exception).

**Done when:** every local value passes that test.

### 5. View tests

Pump the View inside `localizedApp(view, locale: …)` from `test/helpers/localized_app.dart`, then `pump()` once more so the string tables load. Use `pumpAndSettle` only for states without an indeterminate spinner: a `CircularProgressIndicator` animates forever, so `pumpAndSettle` times out. Find text by its translated value in that locale.

* Seed the BLoC with each state (`inProgress`, `failed`, `succeed` with data, empty) and assert what renders.
* Use a fake Controller (`class FakeXxxController implements XxxController`) that records calls. Tap each control and assert the right method or callback was invoked, with the right arguments.

**Done when:** `flutter test` passes for this file.

Next: `/flutter-page` composes this module into a routed Page and wires its inputs and outputs.
