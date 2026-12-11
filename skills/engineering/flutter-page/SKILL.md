---
name: flutter-page
description: Create a routed Flutter Page that composes modules and coordinates them through its Page Controller — factory function, lifecycle, wide/narrow list and detail, selection in the URL, PageData/PageResultData with a ResultHolder, its AppNavigator methods, and Page tests — by copying the flutter-architecture reference app; also a bottom-sheet shell that hosts a module and the Page that opens it. Use when adding a screen or route, combining list and detail (master-detail) for wide and narrow layouts, opening a page that returns a result, showing a module in a bottom sheet, or wiring modules together. Build the modules first with /flutter-module. Requires an app shell (/flutter-bootstrap if missing).
---

# Create Flutter Page

A **Page** is a route entry. It places modules and does only what needs a `BuildContext`: layout, navigation, Loading and dialogs, lifecycle. Everything else, including coordinating modules, is in a Controller (R-PAGE-1, R-PAGE-2).

Run `/flutter-architecture` first (sections 9 and 10). Build each module with `/flutter-module`, and a Page BLoC with `/flutter-bloc`.

## Steps

### 1. Pick the reference Page

| The Page | Copy |
|---|---|
| Composes several modules (list and detail, wide and narrow, a refresh across them) | [page/sample/](../flutter-architecture/reference/lib/page/sample/) |
| Has one module and returns a result on an action (save) | [sample_edit_page.dart](../flutter-architecture/reference/lib/page/sample_edit/sample_edit_page.dart) |
| Returns its current value on any back | [sample_counter_page.dart](../flutter-architecture/reference/lib/page/sample_counter/sample_counter_page.dart) |
| A tab root with one module, no PageData, no result | [page/sample_invite/](../flutter-architecture/reference/lib/page/sample_invite/) |
| Switches between two modules; a full-screen modal over the TabBar that returns a typed result or `closed` | [page/sample_invite_code/](../flutter-architecture/reference/lib/page/sample_invite_code/) |
| Constructs nothing | [setting_page.dart](../flutter-architecture/reference/lib/page/setting/setting_page.dart) |
| Not a Page: a module in a bottom sheet | see [Bottom-sheet shell](#bottom-sheet-shell) |

Decide where it goes: drill-down inside a tab stays on the Page's own Navigator and keeps the TabBar; an independent flow (editor, login, checkout) goes on the root Navigator with its own top-level path; one the design shows as a modal (slides up, a close X) is a full-screen dialog route there (R-NAV-4).

**Done when:** one reference Page is chosen and the navigator is decided.

### 2. PageData and PageResultData

Only for a Page opened with input or returning a result. Both go in the feature's `domain/model/`, never under `lib/page/` (R-LAY-3); copy [sample_edit_page_data.dart](../flutter-architecture/reference/lib/feature/sample/domain/model/sample_edit_page_data.dart) and [sample_edit_page_result_data.dart](../flutter-architecture/reference/lib/feature/sample/domain/model/sample_edit_page_result_data.dart). PageData carries the `ResultHolder` and goes through `toJson` / `fromJson`; `fromJson` gives a cold deep link a fresh holder (R-NAV-8). PageResultData declares the value for a plain back (`unchanged()`), so the caller never gets `null`.

A selected id in a list-and-detail Page is a route parameter, not PageData (R-NAV-3).

**Done when:** the caller can tell every outcome from the PageResultData type alone.

### 3. Factory and Page Controller

* `<page>_page_factory.dart`: one top-level function, `createXxxPageController(AppDependencies deps)` (plus app state the Page needs, such as `{required String userId}`), building UseCases → BLoCs → Controllers. It is the only place they are constructed (R-COMP-2). A Page that constructs nothing has no factory.
* A Page with one module uses that module's Controller directly.
* A Page with several modules, or state shared by them, gets `<page>_page_controller.dart` (plus `bloc/`): it holds the module Controllers, covers their `init` / `dispose`, and has one method per coordination (`select(id)`, `refresh()` merging results into one `ActionResult`), like [sample_page_controller.dart](../flutter-architecture/reference/lib/page/sample/sample_page_controller.dart) (R-PAGE-2). Test it without widgets, like [sample_page_controller_test.dart](../flutter-architecture/reference/test/page/sample/sample_page_controller_test.dart).
* Two modules shown one at a time (the user's code, or the reader): the Page Controller holds both, a Page BLoC holds `mode`, and each module's switch button is an output callback that calls `showXxx()`. When the flow wants a module refreshed as it shows again, the same `showXxx()` calls that module's input method, and the module keeps its old content on screen meanwhile. Copy [sample_invite_code_page_controller.dart](../flutter-architecture/reference/lib/page/sample_invite_code/sample_invite_code_page_controller.dart) (R-PAGE-6).
* One module's result feeding another (a list's count shown in a filter bar): the Page Controller awaits the first module's intent, then reads its state and calls the other's input method (R-CTRL-7). Never a state listener.

**Done when:** no other file constructs a UseCase, BLoC or Controller for this Page.

### 4. Page widget (`<page>_page.dart`)

* A `StatefulWidget` taking `create` (and PageData or a route id). `late final controller = widget.create();`, `init()` in `initState`, `dispose()` in `dispose`, no `setState` (R-PAGE-4, R-PAGE-5).
* `build` passes the module Controllers and output callbacks to the Views. Each callback calls one Page Controller method, plus any navigation or dialog.
* When a Page it opened returns saved, or a sheet returns changed, the Page reloads the affected modules from the server (`controller.refresh()`), with no Loading, no error dialog and no local patch; the modules keep their data on screen meanwhile (`_onEditTap` in [sample_page.dart](../flutter-architecture/reference/lib/page/sample/sample_page.dart), R-FLOW-3, R-VIEW-6).
* A child Page reports only what happened; the calling Page acts on each result: a confirm dialog (`AppAwaitConfirmDialog`), then its own module's existing write, the shared notice and a reload; a different shell (a bottom sheet) for another result; or nothing, for `closed`. Copy `_onCodeTap` in [sample_invite_page.dart](../flutter-architecture/reference/lib/page/sample_invite/sample_invite_page.dart) (R-FLOW-2, R-FLOW-3).
* A Page that switches between two modules reads `mode` in a `BlocBuilder` on the Page BLoC; the close X is the Page's, in its AppBar (R-PAGE-6).
* A write the Page starts (a refresh in its AppBar) follows `_onRefreshTap` in [sample_page.dart](../flutter-architecture/reference/lib/page/sample/sample_page.dart): Loading → await → close → one error dialog (R-FLOW-2).
* Returning a result: on an action, write the holder first in the output callback, then do what the design says follows (stay with a notice, a success dialog, leave through `AppNavigator.closeXxx`) (R-FLOW-1, R-NAV-5). A button that leaves later (Done) closes with `holder.value ?? declared back value`, the same result back would return. A current value is written in `PopScope(onPopInvokedWithResult:)` with `canPop` left `true`. Nothing blocks back (R-NAV-6).
* Modules side by side (wide) vs stacked (narrow): the Page picks `Row` or `Column` from `AppLayout.isWide`; the Controllers stay the same (R-RESP-2).
* List and detail: copy SamplePage's layout (not its sample-only AppBar actions): wide `Row`; narrow its own `Navigator` under `NavigatorPopHandler`, clearing the selection in `onDidRemovePage` and the detail after `RouteExitListener` (R-RESP-2, R-RESP-3). It owns the selection, keeps the URL in step, and applies an outside URL change in `didUpdateWidget` (R-NAV-3).
* The Page's own parts (AppBar, its buttons, how modules are arranged, a modal's close X) and every dialog it shows look and read as the design draws them; the reference Page gives the structure only. Where the design shows nothing, keep the reference look and say so; where its notes and its frames disagree, list the conflict and ask instead of choosing (if nobody can be asked in time, build one, mark it provisional in a comment, and put the question in the hand-off).
* Page text is `'key'.tr(context)`, in every string table (R-I18N-1, R-I18N-2).

**Done when:** the Page holds no logic beyond context work, and every Controller it creates is disposed.

### 5. Route and AppNavigator

* Add the name and path to [go_router_page.dart](../flutter-architecture/reference/lib/router/go_router_page.dart), and the route to [go_router_config.dart](../flutter-architecture/reference/lib/router/go_router_config.dart). The builder passes `create: () => createXxxPageController(deps)`, app state read from `AppController` (`userId: AppController.instance.userId`, R-PAGE-3), and PageData from `extra` or the path parameters; it constructs nothing (R-COMP-3). A list-and-detail Page uses sibling routes `/x` and `/x/:id` sharing one page key, like `_samplePage` (R-NAV-3). A modal over the TabBar is a root route whose `pageBuilder` returns `MaterialPage(fullscreenDialog: true)`, like `sampleInviteCode` (R-NAV-4).
* Add typed methods to [app_navigator.dart](../flutter-architecture/reference/lib/router/app_navigator.dart): `openXxx` returns `popped ?? holder.value ?? declared back value`; `closeXxx` pops, or goes to the natural parent on a cold deep link (R-NAV-1, R-NAV-2, R-NAV-5). Only Pages call `AppNavigator`.

**Done when:** the Page opens from the caller and from a cold deep link, and callers never receive `null`.

### 6. Page tests

Copy the matching file in [test/page/](../flutter-architecture/reference/test/page/). Boot the real app with `bootApp` on the repository fake, and cover: wide vs narrow (which Views appear); each coordination (tap a list item → detail shows it, URL changes); every way of leaving (AppBar back, close X, Android back, iOS swipe under `TargetPlatformVariant.only(TargetPlatform.iOS)`, or that a full-screen modal has none), asserting the exact result from the `AppNavigator.openXxx` Future (R-TEST-1). A Page that switches modules tests each switch; a Page that acts on a child Page's result tests what it does with each result, including nothing, like the `invite code` group in [sample_invite_page_test.dart](../flutter-architecture/reference/test/page/sample_invite/sample_invite_page_test.dart).

**Done when:** `flutter test` passes for this file.

## Bottom-sheet shell

A bottom sheet is its own shell, never a Page: no route, no PageData, no `AppNavigator` method, no AppBar or page buttons (R-SHEET-1). It hosts the same module a Page would host, unchanged: the module never knows which shell it is in. A deep link to a sheet is not supported; when one is needed, a full-screen Page hosts the same module. Copy [sheet/sample_edit/](../flutter-architecture/reference/lib/sheet/sample_edit/), which hosts the module [sample_edit_page.dart](../flutter-architecture/reference/lib/page/sample_edit/sample_edit_page.dart) also hosts.

* **Files:** `lib/sheet/<s>/<s>_sheet.dart` and `<s>_sheet_factory.dart`, next to `lib/page/`. Only Pages and the router import `lib/sheet/` (R-DEP-1). The result type (`changed()` / `unchanged()`, `isChanged`) goes in the feature's `domain/model/`, like [sample_edit_sheet_result.dart](../flutter-architecture/reference/lib/feature/sample/domain/model/sample_edit_sheet_result.dart).
* **Look:** the sheet's height, handle, corners and background follow the design; the reference sheet gives the structure only.
* **Factory:** `createXxxSheetController(AppDependencies deps, …)` builds the module's Controller, once per opening (R-COMP-2).
* **`show`:** `static Future<XxxSheetResult> show(context, {required String id, required XxxController Function() create})` first closes the keyboard (`FocusManager.instance.primaryFocus?.unfocus()`), then calls `showModalBottomSheet` with `useRootNavigator`, `showDragHandle`, `useSafeArea`, `isScrollControlled`. It keeps a local that starts `unchanged`, each successful write sets it to `changed`, and it returns that local once the sheet is gone, so every way of closing returns the same thing. No `ResultHolder`, no `PopScope` (R-SHEET-2).
* **Inside:** a `StatefulWidget` for lifecycle only: `create()` once, `init()` then `load(id)` in `initState`, `dispose()` in `dispose`. It handles the module's outputs; success feedback (`AppNotice.show`) goes on the sheet's own transparent `Scaffold`, so it shows above the barrier, and the sheet stays. When the module has a `BottomActionBar`, pass `aboveBottomActionBar: true` so the notice does not cover its buttons (R-FLOW-1, R-VIEW-7).
* **Who builds it:** the opening Page's route builder binds `createXxxSheet: () => createXxxSheetController(deps)` next to the Page's own `create` and hands it to the Page (R-COMP-3, R-SHEET-3).
* **Who opens it:** the Page calls `XxxSheet.show(context, id: id, create: widget.createXxxSheet)` directly, the way it shows a dialog, and reloads on `isChanged` (`_onItemEditTap` in [sample_page.dart](../flutter-architecture/reference/lib/page/sample/sample_page.dart), R-FLOW-3).
* **Loading inside the sheet:** `closeLoadingDialog` closes dialog routes only (`RawDialogRoute` in `popAllDialog`). If the app's `app_go_router.dart` still pops `PopupRoute`s, fix it as in the reference: otherwise closing Loading closes the sheet too.
* **Tests:** copy [sample_edit_sheet_test.dart](../flutter-architecture/reference/test/sheet/sample_edit/sample_edit_sheet_test.dart): opening from the Page (the item loads, on the root Navigator); each write's feedback; the exact result on drag down, tap outside and back, and the Page's reload after `changed`; nothing changed and no reload when nothing was written; Loading blocks back and closing it leaves the sheet open; a failed write keeps the sheet; load failure with Retry; opened while the keyboard is up, the keyboard is hidden before the sheet rises and still hidden after it closes (R-TEST-1).

**Done when:** the Page opens the sheet, every way of closing returns the exact result, and the sheet tests pass.

Next: `/flutter-code-review` checks the whole change against the rulebook.
