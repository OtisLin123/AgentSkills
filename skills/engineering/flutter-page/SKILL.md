---
name: flutter-page
description: Create a routed Flutter Page that composes modules and coordinates them through its Page Controller — factory function, lifecycle, wide/narrow list and detail, selection in the URL, PageData/PageResultData with a ResultHolder, its AppNavigator methods, and Page tests — by copying the flutter-architecture reference app. Use when adding a screen or route, combining list and detail (master-detail) for wide and narrow layouts, opening a page that returns a result, or wiring modules together. Build the modules first with /flutter-module. Requires an app shell (/flutter-bootstrap if missing).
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
| Constructs nothing | [setting_page.dart](../flutter-architecture/reference/lib/page/setting/setting_page.dart) |

Decide where it goes: drill-down inside a tab stays on the Page's own Navigator and keeps the TabBar; an independent flow (editor, login, checkout) goes on the root Navigator with its own top-level path (R-NAV-4).

**Done when:** one reference Page is chosen and the navigator is decided.

### 2. PageData and PageResultData

Only for a Page opened with input or returning a result. Both go in the feature's `domain/model/`, never under `lib/page/` (R-LAY-3); copy [sample_edit_page_data.dart](../flutter-architecture/reference/lib/feature/sample/domain/model/sample_edit_page_data.dart) and [sample_edit_page_result_data.dart](../flutter-architecture/reference/lib/feature/sample/domain/model/sample_edit_page_result_data.dart). PageData carries the `ResultHolder` and goes through `toJson` / `fromJson`; `fromJson` gives a cold deep link a fresh holder (R-NAV-8). PageResultData declares the value for a plain back (`unchanged()`), so the caller never gets `null`.

A selected id in a list-and-detail Page is a route parameter, not PageData (R-NAV-3).

**Done when:** the caller can tell every outcome from the PageResultData type alone.

### 3. Factory and Page Controller

* `<page>_page_factory.dart`: one top-level function, `createXxxPageController(AppDependencies deps)` (plus app state the Page needs, such as `{required String userId}`), building UseCases → BLoCs → Controllers. It is the only place they are constructed (R-COMP-2). A Page that constructs nothing has no factory.
* A Page with one module uses that module's Controller directly.
* A Page with several modules, or state shared by them, gets `<page>_page_controller.dart` (plus `bloc/`): it holds the module Controllers, covers their `init` / `dispose`, and has one method per coordination (`select(id)`, `refresh()` merging results into one `ActionResult`), like [sample_page_controller.dart](../flutter-architecture/reference/lib/page/sample/sample_page_controller.dart) (R-PAGE-2). Test it without widgets, like [sample_page_controller_test.dart](../flutter-architecture/reference/test/page/sample/sample_page_controller_test.dart).
* One module's result feeding another (a list's count shown in a filter bar): the Page Controller awaits the first module's intent, then reads its state and calls the other's input method (R-CTRL-7). Never a state listener.

**Done when:** no other file constructs a UseCase, BLoC or Controller for this Page.

### 4. Page widget (`<page>_page.dart`)

* A `StatefulWidget` taking `create` (and PageData or a route id). `late final controller = widget.create();`, `init()` in `initState`, `dispose()` in `dispose`, no `setState` (R-PAGE-4, R-PAGE-5).
* `build` passes the module Controllers and output callbacks to the Views. Each callback calls one Page Controller method, plus any navigation or dialog.
* A write the Page starts (a refresh in its AppBar) follows `_onRefreshTap` in [sample_page.dart](../flutter-architecture/reference/lib/page/sample/sample_page.dart): Loading → await → close → one error dialog (R-FLOW-2).
* Returning a result: on an action, write the holder first in the output callback, then decide what follows and leave through `AppNavigator.closeXxx` (R-FLOW-1, R-NAV-5). A current value is written in `PopScope(onPopInvokedWithResult:)` with `canPop` left `true`. Nothing blocks back (R-NAV-6).
* Modules side by side (wide) vs stacked (narrow): the Page picks `Row` or `Column` from `AppLayout.isWide`; the Controllers stay the same (R-RESP-2).
* List and detail: copy SamplePage's layout (not its sample-only AppBar actions): wide `Row`; narrow its own `Navigator` under `NavigatorPopHandler`, clearing the selection in `onDidRemovePage` and the detail after `RouteExitListener` (R-RESP-2, R-RESP-3). It owns the selection, keeps the URL in step, and applies an outside URL change in `didUpdateWidget` (R-NAV-3).
* Page text is `'key'.tr(context)`, in every string table (R-I18N-1, R-I18N-2).

**Done when:** the Page holds no logic beyond context work, and every Controller it creates is disposed.

### 5. Route and AppNavigator

* Add the name and path to [go_router_page.dart](../flutter-architecture/reference/lib/router/go_router_page.dart), and the route to [go_router_config.dart](../flutter-architecture/reference/lib/router/go_router_config.dart). The builder passes `create: () => createXxxPageController(deps)`, app state read from `AppController` (`userId: AppController.instance.userId`, R-PAGE-3), and PageData from `extra` or the path parameters; it constructs nothing (R-COMP-3). A list-and-detail Page uses sibling routes `/x` and `/x/:id` sharing one page key, like `_samplePage` (R-NAV-3).
* Add typed methods to [app_navigator.dart](../flutter-architecture/reference/lib/router/app_navigator.dart): `openXxx` returns `popped ?? holder.value ?? declared back value`; `closeXxx` pops, or goes to the natural parent on a cold deep link (R-NAV-1, R-NAV-2, R-NAV-5). Only Pages call `AppNavigator`.

**Done when:** the Page opens from the caller and from a cold deep link, and callers never receive `null`.

### 6. Page tests

Copy the matching file in [test/page/](../flutter-architecture/reference/test/page/). Boot the real app with `bootApp` on the repository fake, and cover: wide vs narrow (which Views appear); each coordination (tap a list item → detail shows it, URL changes); every way of leaving (AppBar back, Android back, iOS swipe under `TargetPlatformVariant.only(TargetPlatform.iOS)`), asserting the exact result from the `AppNavigator.openXxx` Future (R-TEST-1).

**Done when:** `flutter test` passes for this file.

Next: `/flutter-code-review` checks the whole change against the rulebook.
