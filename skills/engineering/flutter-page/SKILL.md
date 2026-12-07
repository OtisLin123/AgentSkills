---
name: flutter-page
description: Create a routed Flutter Page that composes modules and coordinates them — factory, lifecycle, wide/narrow composition, ShellRoute drill-down, PageData/PageResult, its AppNavigator destination, and Page tests — per the flutter-architecture rulebook. Use when adding a screen or route, combining list and detail (master-detail) for wide and narrow layouts, opening a page that returns a result, or wiring modules together. Build the modules first with /flutter-module. Requires an app shell (/flutter-bootstrap if missing).
---

# Create Flutter Page

A **Page** is a route entry. It composes modules into a layout and **coordinates** them: it takes a module's output callback and calls another module's Controller input. It owns the lifecycle of every Controller it uses. When it holds state shared by several modules, it gets its own Controller + BLoC.

Run `/flutter-architecture` first. This skill implements its section 8 (Page, Navigation) and section 9 (Composition). Build each module with `/flutter-module`, and any Page BLoC with `/flutter-bloc`.

```
lib/page/<page>/
  <page>_page.dart
  <page>_page_factory.dart        # only when the Page constructs something
  <page>_page_scope.dart           # shell Page only (SHELL-PAGE.md)
  <page>_page_controller.dart      # only when the Page holds state
  bloc/                            # only when the Page holds state
  model/<page>_page_data.dart      # typed input
  model/<page>_page_result.dart    # typed output, when the Page returns something
lib/router/app_navigator.dart      # + one destination method
lib/router/go_router_config.dart   # + route(s)
test/page/<page>/<page>_page_test.dart
```

## Steps

### 1. Decide the shape

Answer these before writing anything. Each answer picks a branch below.

| Question | If yes |
|---|---|
| Is this a drill-down inside one feature (list → detail) that must stay under the TabBar and switch between wide and narrow? | **Shell Page**: follow [SHELL-PAGE.md](SHELL-PAGE.md) for steps 4–5 (R-NAV-1 – R-NAV-4) |
| Does the design place **different modules** in wide vs narrow? | Branch on `AppLayout.isWide` in `build` (R-RESP-2). Arrangement-only differences stay inside the Views. |
| Is it an independent flow (login, checkout, modal form)? | Route on the **root** navigator, covering the TabBar (R-NAV-4) |
| Do several modules read one value (a `selectedId`)? | Page Controller + Page BLoC via `/flutter-bloc` (R-PAGE-3) |
| Does it return something to its caller? | A PageResult and a ResultHolder (step 2, R-NAV-7) |

**Done when:** each question is answered.

### 2. PageData and PageResult (`model/`)

* **PageData**: the typed input (ids, initial values), plain class. A shell Page has none: its route id comes from the route (R-NAV-2, R-NAV-6).
* **PageResult** (only when the Page returns something): it covers every way of leaving, **including a plain back**. Declare that value explicitly, for example `AddressPickerPageResult.cancelled()` for a picker or `NewsEditPageResult.unchanged()` for an editor. When the Page returns a result, PageData also carries a `ResultHolder<XxxPageResult>`.

**Done when:** the caller can tell every outcome from the PageResult type alone.

### 3. Factory (`<page>_page_factory.dart`)

Skip this step for a static Page (nothing to construct): its route builder builds it directly. Otherwise, `static XxxPageControllers create(AppDependencies deps, …)` builds UseCases → BLoCs → Controllers for the Page and all its modules, and returns them as one bundle (or the single Controller, when there is only one). It is the only place they are constructed (R-COMP-2). It is **not** called from a go_router builder.

**Done when:** no other file constructs a UseCase, BLoC, or Controller for this Page.

### 4. Page (`<page>_page.dart`)

* A `StatefulWidget` used **only for lifecycle**, with no `setState` (R-PAGE-5). Its constructor takes `AppDependencies` and PageData (and `child` for a shell).
* `late final c = XxxPageFactory.create(widget.deps)`. In `initState`, call `init()` on every Controller. In `dispose`, call `dispose()` on every Controller (R-PAGE-4, R-PAGE-6).
* `build` composes the module Views, passing Controllers and output callbacks. Coordination goes in small Page methods: `_onNewsSelected(id)` → Page Controller updates state → `detailController.load(id)` (R-PAGE-2).
* A Page that returns a result writes its current PageResult into the holder **every time it changes**. On an explicit action (save, select, done) it leaves through its `AppNavigator` close method, `AppNavigator.closeXxx(context, result)` (R-NAV-5). The Page itself never overrides the back button or uses `PopScope` (R-NAV-8).
* Only the Page calls `AppNavigator`; Views and Controllers never navigate (R-NAV-5).
* No leaving while a save runs (R-PAGE-7). The module View owns this, because it owns the state: Done is a View output (`onDone`), disabled while saving, and the View wraps its content in `PopScope(canPop: !state.isSaving)` so back and iOS swipe-back are blocked too. This is the one allowed `PopScope`, and it carries no result (R-NAV-8). The Page's `onDone` handler only closes. The Page never reads module state, and nothing adds a BLoC event that only waits.
* Page text (AppBar title, the action buttons the Page owns) is `context.tr('<page>.<meaning>')`, with the key in both string tables (R-I18N-1, R-I18N-2).

**Done when:** the Page holds no business logic, and every Controller it creates is disposed.

### 5. Route (`go_router_config.dart`)

The builder only builds the Page from route parameters (and the shell `child`). It constructs no Controllers (R-COMP-3). Place the route under its tab branch or on the root navigator, as decided in step 1. A root-navigator Page gets its own **top-level** path (`/news-edit/:newsId`), never one nested under a shell route (R-NAV-4). For a Page that returns a result, the builder uses `state.extra` as the PageData when present; on a deep link (no `extra`) it builds the PageData from the route parameters with a fresh `ResultHolder()` (R-COMP-3).

**Done when:** the route opens the Page from a cold start and from a deep link.

### 6. AppNavigator destination (`app_navigator.dart`)

Add one **static** typed method to `AppNavigator`, and a path to `AppRoutePath`. Its parameters are the PageData fields, and it returns `Future<XxxPageResult>` or `Future<void>` (R-NAV-6). For a result, add the open method and its close method:

```dart
static Future<NewsEditPageResult> openNewsEdit(BuildContext context, {required String newsId}) async {
  final holder = ResultHolder<NewsEditPageResult>();
  final raw = await AppGoRouter.push<NewsEditPageResult>(
    context, AppRoutePath.newsEdit(newsId),
    extra: NewsEditPageData(newsId: newsId, resultHolder: holder),
  );
  return raw ?? holder.value ?? const NewsEditPageResult.unchanged();
}

static void closeNewsEdit(BuildContext context, NewsEditPageResult result) {
  if (AppGoRouter.canPop(context)) {
    AppGoRouter.pop<NewsEditPageResult>(context, result);
  } else {
    AppGoRouter.go(context, AppRoutePath.news);   // opened by a cold deep link: nothing to pop to
  }
}
```

A shell Page's drill-down methods (`showNewsDetail(context, newsId: id)`) take the route id directly; it is not PageData (R-NAV-6).

A system back or swipe pops with `null`, and the holder recovers the exact result (R-NAV-7). The caller imports the target Page's `model/` for the PageResult type; that is the one import from another Page allowed (R-DEP-1).

**Done when:** callers never write `push<T>` and never receive `null`.

### 7. Page tests

Build `AppDependencies` with fake repositories, then pump the real app, `App(deps: …, initialLocation: '<route>')`, so the Page runs under its route (a shell Page needs the router). Set the locale with `tester.platformDispatcher.localesTestValue = [locale]` and find text by its translation. `localizedApp` is for View tests only.

* For a Page with a wide/narrow branch: set the surface size (or force `AppLayout`) and assert which module Views appear in each layout.
* For each coordination: trigger a module output (tap a list item) and assert the other module's effect (detail shows that item; narrow navigates to the child route).
* For a Page that returns a result: open it from the test by calling `AppNavigator.openXxx(tester.element(find.byType(CallerPage)), …)` and keep the Future, even when the caller is a shell Page. Leave by the explicit action **and** by system back (`tester.binding.handlePopRoute()`), and assert that Future's exact PageResult both times. When a save can be in flight, hold it in the fake repository (a `Completer`), try Done and system back during it and assert the Page is still there, then release it, leave, and assert the saved result.

**Done when:** `flutter test` passes for this file.

Next: `/flutter-code-review` checks the whole change against the rulebook.
