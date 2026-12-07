# Flutter App Architecture

The single source of truth for how a Flutter app in this style is built. Every `flutter-*` skill produces code that satisfies this document; `flutter-code-review` checks against it; eval grading rules cite its rule IDs.

[FlutterSample](https://github.com/OtisLin123/FlutterSample) is **one implementation** of an earlier version of this standard. When the sample and this document disagree, **this document wins**. The sample predates the View / Page / factory split, so its feature folders are not a template for new code.

Each rule has an ID and a check type:

- **(script)** — decidable from file paths, imports, and source text alone.
- **(judge)** — needs a reader's judgement against the rule's wording and examples.

The navigation rules (section 8) were checked by a throwaway prototype; section 11 records what it showed.

---

## 1. Glossary

Use these terms exactly.

| Term | Meaning |
|---|---|
| **Feature** | A domain concept (`news`, `member`). A folder under `lib/feature/` holding that concept's shared domain and its modules. |
| **Module** | One independently operable piece of UI inside a feature: exactly one **View** + one **Controller** + one **BLoC**. Knows nothing about where it is placed. |
| **View** | The module's widget. `StatelessWidget`, renders from state, forwards intents to its Controller, reports outward through callbacks. |
| **Controller** | Plain Dart class owning a module's (or Page's) intents. Holds the BLoC; turns BLoC results into View-facing results. |
| **BLoC** | Holds one module's (or Page's) state. Calls UseCases. |
| **Page** | A route entry. Composes modules into a layout and coordinates them. May have its own Controller + BLoC when it holds state. |
| **Page factory** | The one place that constructs a Page and everything under it (UseCases, BLoCs, Controllers). |
| **PageData** | A Page's typed input: route payload and initial values. |
| **PageResult** | A Page's typed output when it returns something to its caller (a picked value, a list of changed ids). Each Page defines its own class, including what a plain back means. |
| **AppNavigator** | The router-layer entry point for all navigation: one typed method per destination. |
| **App dependencies** | The one place that chooses repository implementations (mock vs remote). |
| **Static widget** | A widget with no UseCase calls and no value that changes. Its inputs are parameters only (e.g. a confirm dialog). |
| **Leaf widget** | A small widget that holds neither a Controller nor a `BlocBuilder`. The only place local UI state may live. |
| **Intent** | Something the user asks for (tap, submit, toggle). Always enters through a Controller method. |
| **One-off effect** | Something that happens once rather than being displayed: navigation, dialog, snackbar, pop-with-result. |

---

## 2. Layout

```
lib/
  main.dart, configurations.dart
  app/
    app_dependencies.dart          # mock vs remote repositories (R-COMP-1)
    layout/app_layout.dart         # the only breakpoint definition (R-RESP-1)
    domain/core/load_status.dart
    ...                            # shell, locale, AppController
  service/
    api_service.dart, api_failure.dart, ...
    domain/enum/<name>_api_error.dart
    domain/usecase/<name>_api_error_convert_usecase.dart
  repository/
    domain/model/<name>_dto.dart
    i_<name>_repository.dart
    <name>_mock_repository.dart
    <name>_repository.dart
  domain/                          # cross-feature shared domain, created only on demand (R-XF)
    <concept>/entities/, usecase/, enum/
  feature/
    <feature>/
      domain/
        entities/<name>_entities.dart
        usecase/<name>_usecase.dart
        enum/<name>_enum.dart
      presentation/
        <module>/
          <module>_view.dart
          <module>_controller.dart
          bloc/<module>_bloc.dart, <module>_event.dart, <module>_state.dart
          widget/                  # leaf widgets of this module
  page/
    <page>/
      <page>_page.dart
      <page>_page_factory.dart     # only when the Page constructs something (section 12)
      <page>_page_scope.dart       # shell Page only: InheritedWidget for its child routes (R-COMP-5)
      <page>_page_controller.dart  # only when the Page holds state
      bloc/                        # only when the Page holds state
      model/<page>_page_data.dart  # route payload / initial values
      model/<page>_page_result.dart  # when the Page pops a result
  router/
    app_navigator.dart             # the only navigation entry point (R-NAV-5)
    result_holder.dart             # ResultHolder<T> handed to Pages that return results (R-NAV-7)
    go_router_config.dart, app_go_router.dart, go_router_page.dart
  widget/                          # app-wide static widgets (dialogs, buttons)
test/                              # mirrors lib/ (section 10)
  repository/fake_<name>_repository.dart   # shared repository fakes (R-TEST-2)
```

- **R-LAY-1 (script)** Files live at the paths above for their role.
- **R-LAY-2 (script)** A module folder contains exactly one `*_view.dart`, one `*_controller.dart`, and one `bloc/`.

---

## 3. Dependency rules

Allowed imports, by importing location:

| From | May import | Must not import |
|---|---|---|
| `lib/page/<p>/**` | its own page; another Page's `model/**` (the PageData and PageResult of a Page it opens); `lib/feature/**`, `lib/domain/**`, `lib/router/app_navigator.dart`, `lib/router/result_holder.dart`, `lib/router/route_exit_listener.dart`, `lib/app/**`, `lib/widget/**`, repository **interfaces and DTOs** | the rest of `lib/page/<other>/**` (its Page, factory, BLoC, scope); repository implementations; `app_go_router.dart` |
| `lib/router/**` | `lib/page/**` (pages, factories, PageData, PageResult), `lib/app/**` | `lib/feature/**` |
| `lib/feature/<a>/**` | its own feature; `lib/domain/**`; repository **interfaces and DTOs**; `lib/service/**` error enums and `ApiFailure`; `lib/app/**` core types; `lib/widget/**` | `lib/page/**`; `lib/feature/<b>/**`; repository implementations |
| `lib/feature/<a>/presentation/<m1>/**` | its own module; `lib/feature/<a>/domain/**` | `lib/feature/<a>/presentation/<m2>/**` |
| `lib/domain/**` | repository interfaces and DTOs; `lib/service/**` error enums and `ApiFailure` | `lib/feature/**`, `lib/page/**` |
| `lib/repository/**` | `lib/service/**` | `lib/feature/**`, `lib/page/**`, `lib/domain/**` |

- **R-DEP-1 (script)** No import violates the table above.
- **R-DEP-2 (script)** Repository implementations (`*_repository.dart` that are not `i_*`, and `*_mock_repository.dart`) are imported only by `lib/app/app_dependencies.dart`.

### Cross-feature needs (R-XF)

When code in feature A needs something from feature B, apply in order. The model decides; it does not stop to ask.

1. **Use A's own entity.** If A's API already returns the value (an order payload containing the member's name), add the field to A's entity. Nothing from B is touched.
2. **Move to `lib/domain/<concept>/`.** If A genuinely needs B's entity or UseCase behaviour, move exactly that piece to `lib/domain/<concept>/` and repoint both features' imports there.
3. **Move only what is shared.** Everything else stays in B.

`lib/domain/` is never created in advance.

---

## 4. Layer chain

```
Page ─▶ Controller ─▶ BLoC ─▶ UseCase ─▶ I…Repository ◀─ Repository | MockRepository ─▶ ApiService
```

- **R-LAYER-1 (script)** A View or Page never calls `bloc.add`; intents go through Controller methods.
- **R-LAYER-2 (script)** A BLoC's constructor takes UseCases only, never a repository.
- **R-LAYER-3 (script)** A UseCase's constructor takes repository **interfaces** only.
- **R-LAYER-4 (judge)** No layer is skipped, even for a pass-through UseCase. The only exemption is a **static widget**: it is a plain widget with no Controller and no BLoC. A static dialog returns its answer by popping a result; it never performs async work itself. The caller's Controller does the work (a "confirm delete" dialog returns `true`; the caller's Controller deletes).

---

## 5. Modules

### Splitting

A module owns **one independently operable piece of functionality**. Split into two modules when any of these hold:

| Signal | Example |
|---|---|
| One part's output is another part's input | filter → list; search box → results |
| The parts have different data sources or refresh timing | profile card vs notification list |
| One part may appear alone in another layout | news list vs news detail |

Do **not** split different states or operations of the same data: loading/error/empty states of one list; pagination and pull-to-refresh of one list; the fields and submit button of one form.

Self-check: describe the module's responsibility in one sentence. If it needs "and" to join two things that can each be operated on their own, split.

- ✅ "Shows the news list, with paging and refresh" — operations on one list.
- ❌ "Lets the user set filters **and** shows the filtered list" — two independent pieces.

- **R-MOD-1 (judge)** Each module passes the self-check above.
- **R-MOD-2 (judge)** Modules never coordinate with each other directly. Coordination is the Page's job (section 8).

### View

- **R-VIEW-1 (script)** A View is a `StatelessWidget`.
- **R-VIEW-2 (script)** A View never calls `init()` or `dispose()` on a Controller.
- **R-VIEW-3 (script)** A View rebuilds only via `BlocBuilder<XxxBloc, XxxState>(bloc: controller.bloc, ...)`. Typed BLoC/State in the View is expected.
- **R-VIEW-4 (script)** No `BlocListener`, `BlocConsumer`, or `context.read<…Bloc>()` anywhere.
- **R-VIEW-5 (script)** A View's constructor takes its Controller plus **output callbacks** (e.g. `onNewsSelected`). Outputs leave the module only through these callbacks.
- **R-VIEW-6 (script)** A View never navigates (no router calls). It reports through a callback; the Page decides.
- **R-VIEW-7 (judge)** A View holds no logic beyond choosing what to render from state, plus module-local feedback after awaiting a Controller result (e.g. show a snackbar when `submit()` returns `false`). Calling an output callback after that await is allowed too (`if (await controller.save()) onSaved();`), so the Page can react to a completed intent.
- **R-VIEW-8 (judge)** Layout-only responsiveness (same content, different arrangement: columns, spacing) is handled inside the View via `AppLayout`.

### Local UI state

- **R-LOCAL-1 (script)** `setState`, `ValueNotifier`, and other local state appear only in **leaf widgets**, i.e. files that reference neither a Controller nor `BlocBuilder`. Pages and Views have none. **One exception:** a shell Page keeps `bool? _wasWide`, the layout of its previous build, to detect a wide ↔ narrow switch (R-NAV-3b). It is never rendered and never read by a module, so it is bookkeeping, not UI state.
- **R-LOCAL-2 (judge)** A value may be local only if exactly one leaf widget reads it, and it is never submitted, carried out of the page, shared between widgets, or needed by a test. Examples of local values: password visibility, expand/collapse, `TextEditingController`, `FocusNode`, `AnimationController`. Examples that belong in a BLoC: "don't show again" (it gets saved), form field values, edit-mode toggles read by several widgets.
- **R-LOCAL-3 (judge)** A leaf widget does not pass its local value out through a callback. If it needs to, the value belongs in a BLoC. **Text input is the exception:** a leaf widget may own the `TextEditingController` (the editing buffer) and forward each change through `onChanged` to a Controller intent, because the field's value lives in the BLoC, not in the widget.

### User-visible text

Every string a user can read goes through the app's string tables (`assets/i18n/<locale>.json`, read by `context.tr`). *Added after flutter-architecture eval iteration-2, where both runs hardcoded every label in the Views.*

- **R-I18N-1 (script)** Under `lib/feature/*/presentation/`, `lib/page/`, and `lib/widget/`, a string literal that contains a letter (Latin or CJK, after removing `$` interpolations) is allowed only as a `Key`/`ValueKey` value, a `tr` key, or a key-shaped literal (`news.list.retry`) that exists in the string tables. Moving the text into a `static const` field does not make it allowed. Labels, hints, tooltips, snackbars, dialog titles and semantics labels all go through `context.tr('<key>')`.
- **R-I18N-2 (script)** Every key the code uses exists in every `assets/i18n/*.json`, and all those files have the same key set. A missing key renders as the key itself (`news.list.retry` on screen).
- **R-I18N-3 (judge)** Translated text exists only in widgets. BLoC state, Controllers, UseCases, and entities carry status and error enums. The View maps them to keys (`switch (error) { NewsApiError.notFound => 'news.detail.notFound', _ => 'news.detail.failed' }`). Data from the server, such as a news title, is shown as is.

---

## 6. Controller

- **R-CTRL-1 (script)** A Controller is a plain class (not `ChangeNotifier`). It takes its BLoC through the constructor and exposes it as `bloc`.
- **R-CTRL-2 (judge)** **Awaitable intent:** the method returns `Future<ViewResult>`. It creates a `Completer`, adds the event with `onDone`, awaits it, and maps the `Either` to what the View or Page needs (often `bool`). The View never sees an `Either` or an error enum.
- **R-CTRL-3 (script)** **Sync local intent** (counter +/−, toggles) and **reload intent** (R-CTRL-4): the method returns `void` and its body is exactly one `bloc.add`. Deciding what to reload is the BLoC's job: the event carries what the BLoC needs, or the BLoC reads it from its own state (`NewsDetailReloadRequested`), instead of the Controller reading `bloc.state` first or delegating to a private helper. Several intents may add the same event when they are the same operation: a list's `init()`, `retry()`, and `reload()` can all add `NewsListLoadRequested`. *Clarified after eval iteration-3, where the checker flagged `retry() => _load()`.*
- **R-CTRL-4 (judge)** **Lifecycle-triggered work** (`init()` firing a load) does not await its Completer. Load success or failure reaches the screen through state (`LoadStatus`), not through the Controller. **User- or Page-triggered reloads** (a retry button, `reload()` after returning from an editor, `load(id)` called by the Page) follow the same shape: `void`, the event is added with a Completer nobody awaits, and the outcome shows through state.
- **R-CTRL-5 (judge)** Read methods over current state are allowed (e.g. `int getValue() => bloc.state.value`, used when popping a result).
- **R-CTRL-6 (judge)** Public input methods are the module's API for its Page (e.g. `load(String id)`, `setSelected(String id)`).
- **R-CTRL-7 (judge)** A module that needs a parameter to load (detail by id) does no fetch in `init()`. It loads when the Page calls its input method.
- **R-CTRL-8 (script)** `dispose()` closes the Controller's BLoC.
- **R-CTRL-9 (judge)** **Getters lag intents.** A Controller getter (`selectedId`) reads `bloc.state`, which shows an intent only after the BLoC has handled its event, and events are handled asynchronously. Within one method, use the value you just passed instead of reading it back (`c.page.select(id); c.detail.load(id);`, never `c.detail.load(c.page.selectedId!)`). Read the getter only in a later callback: `didUpdateWidget`, a post-frame callback, `RouteExitListener.onExit`, or after awaiting a Completer. *Added after eval iteration-4.*

---

## 7. BLoC, events, state

- **R-BLOC-1 (script)** Every event whose handler awaits carries `final Completer<Either<XxxApiError, void>> onDone`, whether or not any caller awaits it. Sync events carry no Completer.
- **R-BLOC-2 (script)** The Completer's success side is `void`. **Data never travels through the Completer**; it goes into state.
- **R-BLOC-3 (judge)** Async handler order: emit `LoadStatus.inProgress` → call UseCase → branch with `isLeft` / `isRight` → complete `onDone` → emit `succeed` / `failed` (with data).
- **R-BLOC-4 (judge)** **Persistent display goes in state; one-off effects go through the Completer.** Loading spinners, error screens, and list data are state. Navigation, dialogs, and snackbars are triggered by whoever awaited the Completer. A confirmation that **stays on screen** until something changes (「已儲存」 beside the button, cleared by the next edit) is persistent display, so it is state (`saveStatus`). A snackbar or toast that disappears by itself is a one-off effect.
- **R-STATE-1 (script)** State is one concrete class with `copyWith`. No subclass tree (no `Loading`/`Success` states), no Equatable, no `props`.
- **R-STATE-2 (script)** All state fields are `final`.
- **R-STATE-3 (judge)** `LoadStatus` (`lib/app/domain/core/load_status.dart`) is present when the BLoC has async loading, and absent otherwise.
- **R-STATE-4 (judge)** A nullable field's `copyWith` can clear it to `null` when the field needs it.
- **R-STATE-5 (judge)** Derived UI flags are getters, not stored fields.

---

## 8. Page

### Composition and coordination

- **R-PAGE-1 (judge)** A Page composes modules and coordinates them. It holds no business logic.
- **R-PAGE-2 (judge)** Coordination: the Page receives a module's output callback and calls another module's Controller input method (`onNewsSelected: (id) => newsDetailController.load(id)`). Modules never reference each other.
- **R-PAGE-3 (judge)** When the Page itself holds state shared by several modules (e.g. `selectedId` read by both list and detail), it gets its own `<page>_page_controller.dart` and `bloc/`, following sections 6–7.
- **R-PAGE-4 (script)** A Page gets every Controller it uses (its own and its modules') from its factory, **exactly once per Page instance** (in `State.initState`). Nothing else constructs them.
- **R-PAGE-7 (judge)** **No leaving while a write is in flight.** While an intent that changes data runs (a save), the user cannot leave the Page by any route: Done is disabled, and back, Android back, and iOS swipe-back are blocked with `PopScope(canPop: !state.isSaving)`. Both live in the module View, which owns that state; the Page never reads module state to decide whether it may leave. Once the save finishes (success or failure) leaving works again, so the result is known before the route pops and the holder never waits. Nothing else waits: no BLoC event that only waits for another. A save that never answers is ended by the API timeout, which fails it and unblocks leaving. *Added after eval iteration-4, where Done during a save returned `unchanged`; widened after iteration-5, where back during a save still did.*

### Lifecycle

- **R-PAGE-5 (script)** A Page with Controllers is a `StatefulWidget` used **only for lifecycle**. In `initState` it calls `init()` on every Controller it holds; in `dispose` it calls `dispose()` on every one. No `setState`. Its only mutable field is the shell's `_wasWide` (R-LOCAL-1).
- **R-PAGE-6 (judge)** The creator disposes. Controllers outlive layout changes: a module removed from the tree by a wide→narrow switch keeps its Controller and state, because the Page still owns it.

### Responsive composition

- **R-RESP-1 (script)** Breakpoints are defined once in `lib/app/layout/app_layout.dart` (`AppLayout.isWide(context)`). No width literal (`MediaQuery…width > 600`) appears elsewhere.
- **R-RESP-2 (judge)** A Page writes a wide/narrow branch **only** when the design places different modules in wide vs narrow. Arrangement-only differences belong to the View (R-VIEW-8).
- **R-RESP-3 (judge)** One Page instance serves both layouts. Resizing changes the Page's composition, never its route and never its Controllers.

### Navigation (prototype-verified, section 11)

Worked example, a news feature with routes `/news` and `/news/:id`:

| | no id (`/news`) | id (`/news/123`) |
|---|---|---|
| **Narrow** | list | detail |
| **Wide** | list + detail (detail empty or placeholder) | list + detail (123 selected) |

- **R-NAV-1 (judge)** A route family (`/news`, `/news/:id`) is served by **one Page acting as a go_router `ShellRoute` shell**. Narrow: the shell hosts a child Navigator whose routes render the module Views, giving native transitions and iOS swipe-back. Wide: the shell renders the modules side by side. Child routes and the wide layout use the **same Controllers owned by the shell Page**. In wide layout the shell **keeps the child Navigator mounted but hidden**, at the same tree position as in narrow: `Stack(children: [Offstage(offstage: wide, child: TickerMode(enabled: !wide, child: child)), if (wide) <side-by-side>])`. With the child Navigator unmounted, a system back (Android back, `handlePopRoute`) in wide throws a null check inside go_router (`GoRouterDelegate._findCurrentNavigators`). *Corrected after flutter-architecture eval iteration-2. The prototype had only checked that unmounting rendered without errors.*
- **R-NAV-2 (judge)** **The Page owns `selectedId`** in its own BLoC. The route parameter is an **input**, not the source of truth:
  - When the Page is created, the route id is the initial selection (cold deep link).
  - When the route id later changes to a value different from `selectedId` (deep link while the Page is alive, narrow push), the Page selects it, in `didUpdateWidget`.
  - When the route id becomes empty in narrow layout (back from detail), the Page clears `selectedId` and the list highlight at once, but clears the **detail module** only after the detail route has left, i.e. when its exit animation has finished. The Page wraps the narrow detail route's content in `RouteExitListener(onExit: …)` (`lib/router/route_exit_listener.dart`) and clears the detail there, only if `selectedId` is still empty. Clearing it at once makes the leaving page show the placeholder during the pop animation and the iOS swipe. *Added after eval iteration-3.*
  - Selecting in wide layout updates only the Page's state; the URL does not change.
- **R-NAV-3 (judge)** Selection flow: list View callback → Page Controller updates `selectedId` → Page calls `detailController.load(id)` and `listController.setSelected(id)` → narrow: Page navigates the child Navigator to the detail route; wide: detail shows in place.
- **R-NAV-3b (judge)** **Layout reconciliation:** when the layout switches wide → narrow, the Page makes the child Navigator match `selectedId` (detail route if set, list route if not), in a post-frame callback. Without this, narrow shows whatever the URL held before the wide-layout selections.
- **R-NAV-4 (judge)** Drilling down within one feature uses the shell's child Navigator, so an outer TabBar stays visible. Independent flows (login, checkout, full-screen player, modal forms) go on the **root** Navigator as their own Page and cover the TabBar. A root-navigator Page gets its **own top-level path** (`/news-edit/:newsId`), never one nested under a shell route: a nested path (`/news/:id/edit`) would push a route id into the shell and trigger its selection logic (R-NAV-2), although in wide layout the URL does not carry the selection.
### Navigation entry point and results

- **R-NAV-5 (script)** All navigation goes through `lib/router/app_navigator.dart`, with one typed method per destination (`openNewsEdit(context, newsId: …)`, `openSettings(context)`). Only `AppNavigator` calls `AppGoRouter` / go_router push, go, replace, or pop. Only Pages call `AppNavigator`; Views and Controllers never navigate. A Page that leaves with a result does so through a matching close method (`closeNewsEdit(context, result)`), which pops with that result. When there is nothing to pop (the Page was opened by a cold deep link, R-COMP-3), the close method goes to the Page's natural parent instead: `if (AppGoRouter.canPop(context)) pop(…) else go(context, AppRoutePath.news)`.
- **R-NAV-6 (script)** A destination method's parameters are the target's PageData fields, and its return type is the target's PageResult (`Future<NewsEditPageResult>`) or `Future<void>`. Callers never write `push<T>` or pass an untyped `extra`. A close method takes the PageResult and returns `void`. **Shell child routes are the exception to PageData:** a shell Page's route id is a route parameter, not PageData (R-NAV-2), so its drill-down methods take the id directly (`showNewsDetail(context, newsId: id)`).
- **R-NAV-7 (judge)** A Page that returns something defines `model/<page>_page_result.dart`. It covers every way of leaving the Page, including a plain back, so the caller never receives `null`. **Result holder:** for each push, `AppNavigator` creates a `ResultHolder` and passes it to the target Page (through its PageData). The Page writes its current result into the holder whenever the result changes. When the push completes with `null` (system back, swipe, Android back), `AppNavigator` returns `holder.value`. If that is also empty, it returns the Page's declared back value (`AddressPickerPageResult.cancelled()`, `NewsEditPageResult.unchanged()`). This keeps native swipe-back and returns the exact result. A caller that opens a Page through `AppNavigator` imports that Page's `model/` for the PageResult type (R-DEP-1).
- **R-NAV-8 (judge)** A Page pops with a result only on an explicit action (select, save, confirm). It never overrides the back button or uses `PopScope` to smuggle a result, so iOS swipe-back keeps working. The one allowed `PopScope` is R-PAGE-7's `PopScope(canPop: !state.isSaving)`, which blocks leaving only while a write is in flight and carries no result. `BackResultGesture` is retired; R-NAV-7's holder replaces it.
- **R-NAV-9 (script)** The generic update-list `PageResult<T>` from FlutterSample is retired.
- **R-NAV-10 (judge)** Returning results is for cross-Page flows only. Modules inside one Page shell (including narrow child routes) coordinate through the Page (R-PAGE-2), never through pop results.

---

## 9. Data, domain, composition

### UseCase

- **R-UC-1 (script)** One UseCase is one operation: `domain/usecase/<name>_usecase.dart`, returning `Either<ApiFailure<XxxApiError>, Entity>`.
- **R-UC-2 (judge)** It maps DTO → entity (`domain/entities/`). Wire strings that are categories go through an enhanced enum with `.code` and `fromStr` that fails closed on unknown values.
- **R-UC-3 (judge)** It does **not** translate errors: `ApiFailure<XxxApiError>` passes through unchanged. A future UseCase combining two APIs may translate; none does by default.

### Repository

- **R-REPO-1 (script)** Global `lib/repository/`, organised by data source/API, not by feature: `domain/model/<name>_dto.dart` (`fromJson`, `toJson`, `copyWith`), `i_<name>_repository.dart`, `<name>_mock_repository.dart`, `<name>_repository.dart`.
- **R-REPO-2 (script)** Interface methods return `Either<ApiFailure<XxxApiError>, Dto>`.
- **R-REPO-3 (judge)** Mock and remote are separate classes; no mode flag on remote. The remote may construct its own `ApiService` and converter internally.

### Errors

- **R-ERR-1 (script)** One error enum per file at `lib/service/domain/enum/<name>_api_error.dart`, produced by `lib/service/domain/usecase/<name>_api_error_convert_usecase.dart`.
- **R-ERR-2 (judge)** Error flow: Repository `ApiFailure<XxxApiError>` → UseCase (unchanged) → BLoC completes `onDone` with `Either.left(XxxApiError)` → Controller maps it to a View result → View/Page shows feedback. The name `DomainError` is not used.

### Either and null safety

- **R-EITHER-1 (script)** Branch with `isLeft` / `isRight`; never `.fold()`.
- **R-EITHER-2 (script)** No `!` on nullables in feature, domain, or page code. After `isRight`, bind the value and null-check it.

### Security (when a change touches auth, config, or storage)

- **R-SEC-1 (script)** No live secrets in source. Placeholders in samples are fine.
- **R-SEC-2 (judge)** Sensitive tokens use secure storage (or the project's equivalent), never plaintext prefs or SQLite.
- **R-SEC-3 (judge)** Production config follows the repo's existing env, flavor, or `--dart-define` pattern.

### Composition

- **R-COMP-1 (script)** `lib/app/app_dependencies.dart` is the only place that chooses repository implementations, switched by `--dart-define=USE_MOCK=true`.
- **R-COMP-2 (script)** `lib/page/<page>/<page>_page_factory.dart` is the only place that constructs UseCases, BLoCs, and Controllers. Its input is `AppDependencies`. It returns one bundle (`XxxPageControllers`) when the Page uses several Controllers, or the single Controller when there is only one. The Page's `State.initState` calls it once. It is **never called inside a go_router builder**, because builders re-run on every navigation inside a shell (the prototype saw 7 builder runs for one Page instance).
- **R-COMP-3 (script)** `go_router_config.dart` route builders only build the Page widget from route parameters (and the shell `child`). They construct no Controllers. **Deep link to a Page that returns a result:** with no `extra`, the builder builds the PageData from the route parameters with a fresh `ResultHolder()`. Nobody awaits that push, so the holder is just never read.
- **R-COMP-4 (script)** No service locator inside `lib/feature/**` or `lib/page/**`. App-shell singletons are fine.
- **R-COMP-5 (judge)** The one sanctioned lookup: a shell Page exposes **builders** for its child routes' content (`buildList`, `buildDetail`) through an `InheritedWidget` scope (`lib/page/<page>/<page>_page_scope.dart`), read only by that shell's child route builders in `go_router_config.dart`. The builders are written in the Page, so they use the Page's Controllers and coordination callbacks, and the router never imports feature code (R-DEP-1). Module Views still receive Controllers and callbacks through their constructors.

---

## 10. Tests

Skills generate these tests alongside the code. Paths mirror `lib/` under `test/`.

| Layer | Required | What it covers |
|---|---|---|
| UseCase | ✅ | Left and Right results; DTO → entity mapping |
| BLoC | ✅ | Success: `onDone` is Right and state is `succeed`. Failure: `onDone` is Left and state is `failed`. Await the Completers. |
| View | ✅ | Each `LoadStatus` and the empty state render the right thing (BLoC seeded with that state); each intent calls the right Controller method (fake Controller) |
| Page with coordination | ✅ | Which modules appear in wide vs narrow; module callbacks reach the right Controller methods; for a Page that returns a result, the exact PageResult on each exit, read from the Future that `AppNavigator.openXxx` returns |
| Controller | — | Covered indirectly through View and Page tests |
| Repository remote | — | Not tested |

- **R-TEST-1 (script)** The required tests above exist and `flutter test` passes.
- **R-TEST-2 (judge)** Test doubles are **fakes** that can be told to return Left or Right (e.g. `FakeNewsRepository implements INewsRepository`), never the app's `*_mock_repository.dart`, which only returns Right. A fake Controller uses `implements XxxController` to record calls.
- **R-TEST-3 (script)** No golden (screenshot) tests.

---

## 11. Prototype findings

Prototype: `flutter_nav_prototype`, a throwaway Flutter app kept outside this repo (Flutter 3.47.7, go_router 16.3.0). 29 headless probes in `test/probe_test.dart` drive the real widgets, gestures included (iOS edge drag, Android system back, fling). Spot-checked by hand on the iPad Pro 13" simulator (iOS 27.2): wide → narrow reconciliation, native iOS edge swipe back, and C2 returning `[item1, item3]` after a swipe back.

**Shell navigation (R-NAV-1 – R-NAV-4): works, with the two additions now in R-NAV-2 and R-NAV-3b.**

| Probe | Result |
|---|---|
| Narrow tap → detail, back → list | ✅ TabBar stays visible |
| Narrow `/news/3` → wide | ✅ list + detail #3, one Controller set, no refetch |
| Wide select 5 → narrow | ✅ URL stays `/news/3` while wide; Page reconciles to `/news/5` on narrow (needs R-NAV-3b) |
| Deep link while the Page is alive | ✅ only because the Page handles route-id changes (needs R-NAV-2) |
| Cold deep link `/news/9`, back | ✅ back lands on the list |
| iOS edge swipe on narrow detail | ✅ native |
| Wide without mounting the child Navigator | ⚠️ renders without errors, but a system back in wide throws (found by eval iteration-2, acceptance A10). Keep it mounted offstage (R-NAV-1) |
| Builder runs vs Controller sets | 7 builder runs, 1 Controller set → R-COMP-2 |

**Result on leaving a Page (R-NAV-7, R-NAV-8).** The editor deleted two items immediately; the exact answer is `[item1, item3]`.

| Exit | B (null → unknown) | C1 (`Route.currentResult`) | **C2 (result holder)** | G (`BackResultGesture`) |
|---|---|---|---|---|
| Save button | exact | exact | **exact** | exact |
| Android back | unknown | unknown | **exact** | exact |
| iOS edge swipe, fast | unknown | unknown | **exact** | exact |
| iOS edge swipe, slow | unknown | unknown | **exact** | ❌ does not pop |
| Fling mid-screen (not a back gesture) | stays | stays | **stays** | ❌ pops by accident |

- **C1 fails** because go_router completes `push()` with the raw value passed to `pop` (`GoRouterDelegate._completeRouteMatch(result, …)`), not with the route's `currentResult`.
- **C2 wins:** exact results on every exit with native gestures. It became R-NAV-7.
- **G** confirms that `PopScope(canPop: false)` disables native swipe-back. It pops on any fast rightward fling and never on a slow drag. Retired.

## 12. Defaults not explicitly decided

These were filled in while writing the document; confirm or change them:

- App-wide static widgets live in `lib/widget/`.
- PageData and PageResult live under `lib/page/<page>/model/`.
- `AppLayout` lives at `lib/app/layout/app_layout.dart`.
- String keys are `<feature>.<module>.<meaning>` for module text (`news.list.retry`), `<page>.<meaning>` for Page text (`newsEdit.title`, `news.detailTitle`), and `tab.<name>` / `app.<meaning>` for the shell. Text with values uses `{name}` placeholders filled by `context.tr('news.list.count', {'count': '$n'})`. The supported locales are `en` and `zh_TW`; a new key goes into both files in the same change. The segment count tells them apart: Page keys have two segments, module keys three, so a Page named after its feature (`news`) shares the first segment without clashing (`news.title` vs `news.list.retry`).
- **View tests** pump inside `localizedApp(child, locale: …)` from `test/helpers/localized_app.dart` (shipped by the bootstrap). **Page tests** pump the real app, `App(deps: …, initialLocation: …)`, because a shell Page needs the router; they set the locale with `tester.platformDispatcher.localesTestValue = [locale]`. Both find text by its translated value in that locale. *Split after eval iteration-3: one rule for both could not be followed for shell Pages.*
- A test fake used by one test lives next to that test. A repository fake shared by several layers' tests (UseCase, BLoC, View, Page) lives at `test/repository/fake_<name>_repository.dart`. *Added after flutter-architecture eval iteration-1, which needed one fake in four test layers.*
- A Page has a factory only when it constructs something (UseCases, BLoCs, Controllers, startup work). A static Page (a `StatelessWidget` with nothing to construct) has none, and its route builder builds it directly. *Changed after the flutter-bootstrap eval (iteration-1): the earlier default "every Page has a one-line factory" contradicted R-COMP-2, which says a factory is called only from `State.initState`, so it produced factories nobody called.*
