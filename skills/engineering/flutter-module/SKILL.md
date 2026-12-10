---
name: flutter-module
description: Create a Flutter module — a StatelessWidget View plus its Controller on top of an existing BLoC — with View tests, by copying the flutter-architecture reference app. Use when adding one independently operable piece of UI (a list, a detail panel, a filter bar, a form) inside a feature, or wiring a BLoC to UI. A module never navigates or knows where it is placed; composing modules into a routed screen is /flutter-page.
---

# Create Flutter Module

A **module** is one View + one Controller + one BLoC (R-LAY-2). It does one job and does not know where it is placed: the same module runs in a Page or a bottom sheet, with no "in a sheet" input or check (R-SHEET-1). Its shell (the Page or the sheet) calls its Controller's input methods; the View reports out through callbacks.

Run `/flutter-architecture` first (sections 6 and 7). The BLoC comes from `/flutter-bloc`. Copy the closest reference module:

| Writing | Copy |
|---|---|
| Loads and shows data, retry on error | [sample_list/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_list/) |
| Loads by an id the Page gives it | [sample_detail/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_detail/) |
| A list whose items have write actions (accept with Loading; decline through a confirm dialog that awaits the write) | [sample_invite_list/](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_list/) |
| A form that loads by id and saves (hosted by a Page and by a sheet) | [sample_edit/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_edit/) |
| A search box that drives several modules, its text cleared from outside | [sample_search/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_search/) |
| Only sync events | [sample_counter/](../flutter-architecture/reference/lib/feature/sample_counter/presentation/sample_counter/) |

## Steps

### 1. Check the scope

Say what the module does in one sentence. If it needs "and" to join two things that each work alone (filter **and** list), make two modules (R-MOD-1). Loading, error and empty states of the same data stay in one module. What belongs is decided by what works together as one piece; every way out to another screen is an output (R-MOD-1, R-VIEW-3). A search over the list's own data, whose results replace the list and whose actions change it, belongs to the list module: one module, the query in its BLoC, a search status of its own (inline spinner; failure keeps the screen; "no results" only after a search ran, R-BLOC-3). Use a separate search module only when the field drives several modules. Do not add tap-outside-to-close-keyboard per screen: the app shell does it.

List its **inputs** (Controller methods the Page calls: `load(id)`, `setSelected(id)`) and **outputs** (View callbacks: `onItemTap(id)`, `onSaved()`).

**Done when:** the sentence passes, and inputs and outputs are listed.

### 2. Controller (`<module>_controller.dart`)

A plain class taking its BLoC (and the error converter, when it reports errors) through the constructor (R-CTRL-1). One method per intent, in one of three shapes (R-CTRL-2/3/4):

* **Awaitable** (a save): Completer → `bloc.add` → await → return `ActionResult`, with `errorKey` from `converter.message`. See `save()` in [sample_edit_controller.dart](../flutter-architecture/reference/lib/feature/sample/presentation/sample_edit/sample_edit_controller.dart).
* **Fire-and-forget** (`init()` loading, retry, `load(id)`): add the event with a Completer and don't await it; the outcome shows through state. If retrying needs input the Page owns (a filtered list's query), make retry an output callback (`onRetry`) instead; the Page Controller repeats the query (R-CTRL-3). A `reload()` the Page may await returns `Future<ActionResult>` like [sample_list_controller.dart](../flutter-architecture/reference/lib/feature/sample/presentation/sample_list/sample_list_controller.dart).
* **Sync** (`setSelected`, a toggle): `void`, one `bloc.add`.

A module that needs an id loads nothing in `init()`: its shell calls `load(id)`, the BLoC keeps the id so Retry repeats it, and writes take no id but act on the loaded item (R-CTRL-6). Fixed context such as the signed-in `userId` comes through the Controller's constructor and goes into each event; that module may load in `init()`. An error kept in state is shown through `errorKey(state.error)` (R-CTRL-5). Don't read a getter back right after an intent in the same method (R-CTRL-7).

**Done when:** every intent the View and the Page need exists, and nothing outside the Controller calls `bloc.add` (R-LAYER-1).

### 3. View (`<module>_view.dart`)

A `StatelessWidget` taking the Controller and the output callbacks; it rebuilds only through `BlocBuilder(bloc: controller.bloc, …)`, never navigates, never calls `init()` / `dispose()` (R-VIEW-1, R-VIEW-3). No `BlocListener` / `BlocConsumer` (R-VIEW-2). Render each `LoadStatus` and the empty state. Show the spinner only while nothing has loaded yet, so a reload the Page starts keeps the data on screen (R-VIEW-6).

For a write the View owns, copy `_onSaveTap` in [sample_edit_view.dart](../flutter-architecture/reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart): `showLoadingDialog` → await the Controller → `closeLoadingDialog` → `AppErrorDialog` on failure, or the output callback on success (R-FLOW-1). The Loading dialog is what stops the user leaving mid-save; add no `PopScope` (R-NAV-6). An action that needs confirming shows its confirm dialog in the View; cancelling does nothing. If the design closes the confirm dialog before the write, use `AppConfirmDialog` and then the Loading flow; if it keeps the dialog open with a spinner, use `AppAwaitConfirmDialog` and handle the returned `ActionResult` (`_onDeclineTap` in [sample_invite_list_view.dart](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart)). Show failures the way the app shows them everywhere (R-FLOW-1). Buttons the design pins to the bottom go in `BottomActionBar`, under an `Expanded` content area (R-VIEW-7).

Text: `'key'.tr(context)` with snake_case keys, added to **every** `assets/i18n/*.json` (R-I18N-1, R-I18N-2). The View shows `errorKey.tr(context)` and never sees an error enum (R-I18N-3). Arrangement-only responsiveness uses `AppLayout` (R-VIEW-5). Colours and button looks come from the theme; use `ColorStyle.xxx` only for a colour the theme does not cover, never a `Color` literal (R-THEME-1).

**Done when:** the View has no `setState`, no navigation, and no user-visible literal.

### 4. Leaf widgets (`widget/`)

Local UI state (`setState`, expand/collapse) lives only in leaf widgets that hold no Controller (R-LOCAL-1, R-LOCAL-2). A value that is saved, shared or tested belongs in the BLoC. `TextEditingController`, `FocusNode` and `ScrollController` belong to the module Controller (created with it, disposed in `dispose()`); the View hands them to the field, which forwards each change to a Controller intent, like [sample_search_controller.dart](../flutter-architecture/reference/lib/feature/sample/presentation/sample_search/sample_search_controller.dart) and [sample_edit_title_field.dart](../flutter-architecture/reference/lib/feature/sample/presentation/sample_edit/widget/sample_edit_title_field.dart) (R-CTRL-8, R-LOCAL-3).

**Done when:** every local value passes that test.

### 5. View tests

Copy [sample_list_view_test.dart](../flutter-architecture/reference/test/feature/sample/presentation/sample_list/sample_list_view_test.dart) and, for a write, [sample_edit_view_test.dart](../flutter-architecture/reference/test/feature/sample/presentation/sample_edit/sample_edit_view_test.dart). Pump with `localizedApp`, build the BLoC inside the test body on the shared repository fake, and cover: each `LoadStatus` renders; each control reaches the Controller or callback; a write's Loading → await → close → callback order, holding the save with the fake's `Completer` (R-TEST-1, R-TEST-2).

**Done when:** `flutter test` passes for this file.

Next: `/flutter-page` places this module in a routed Page and wires its inputs and outputs.
