# Flutter App Architecture

How a Flutter app in this style is built. Every `flutter-*` skill produces code that follows it, `flutter-code-review` checks against it, and eval grading cites its rule IDs.

**This document holds the principles. The [reference app](reference/) holds the details.** The reference app is [FlutterSample](https://github.com/OtisLin123/FlutterSample) upgraded to this architecture: it compiles, its tests pass, and every rule below links to the file that shows it. When a detail is not written here (a name, a signature, a file's exact shape), copy the reference app. When the reference app and this document disagree, that is a bug in one of them: say so.

**This document and the reference app say how to build; the project's design says what is built.** Layout, text, colours, and the look of every widget, shared ones included (dialogs, toasts, buttons), come from the design (a Figma file, for example). The reference app's look is only a placeholder: copy its structure, never its appearance over the design's. Where the design shows nothing, keep the reference look and say so, so the gap reaches the designer. Where the design contradicts itself (a written note says one thing, the drawn frame another, such as a note saying a confirm closes before a full-screen Loading while the frame shows a spinner on its button), do not pick one: list the conflict and ask, since only the designer or the user knows which part was dropped. When nobody can be asked before the work is due, build one of them, mark it provisional in a comment where it is built, and put the question in the hand-off.

Each rule has an ID and a check type:

- **(script)** a few rules that are decidable from imports and source text, and costly when broken. [scripts/check_rules.py](scripts/check_rules.py) checks these.
- **(judge)** everything else: a reader (`flutter-code-review`, eval grading) judges the code against the rule and the linked reference code.

---

## 1. Where to look

| You are writing | Copy |
|---|---|
| App entry, locale, shell state | [main.dart](reference/lib/main.dart), [app/](reference/lib/app/) |
| API layer, error codes | [service/](reference/lib/service/) |
| DTO, repository, mock | [repository/](reference/lib/repository/) |
| Entity, enum, UseCase | [feature/sample/domain/](reference/lib/feature/sample/domain/) |
| A module that loads (View + Controller + BLoC) | [sample_list/](reference/lib/feature/sample/presentation/sample_list/) |
| A search box beside a list: a text field cleared from outside, the newest query wins | [sample_search/](reference/lib/feature/sample/presentation/sample_search/), [sample_list_bloc.dart](reference/lib/feature/sample/presentation/sample_list/bloc/sample_list_bloc.dart), `applySearch` / `clearSearch` in [sample_page_controller.dart](reference/lib/page/sample/sample_page_controller.dart) |
| A module that saves | [sample_edit/](reference/lib/feature/sample/presentation/sample_edit/) |
| A module that writes one item of a loaded list (accept, decline): confirm first, the list stays on screen on failure | [sample_invite_list/](reference/lib/feature/sample_invite/presentation/sample_invite_list/) |
| A write whose API returns no data; one API that serves several actions | [manage_sample_invite_usecase.dart](reference/lib/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart) |
| An enum that is only sent to the server | [sample_invite_manage_type.dart](reference/lib/feature/sample_invite/domain/enum/sample_invite_manage_type.dart) |
| A module with only sync events | [sample_counter/](reference/lib/feature/sample_counter/presentation/sample_counter/) |
| A module whose value is made again each time it shows, the old one kept meanwhile, the newest request winning | [sample_invite_my_code/](reference/lib/feature/sample_invite/presentation/sample_invite_my_code/) |
| A module fed by a camera that reads the same code again and again; the plugin widget alone in a leaf | [sample_invite_code_reader/](reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/) |
| A UseCase that calls two APIs for one business operation; an error the app raises itself | [resolve_sample_invite_code_usecase.dart](reference/lib/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart), `ownCode` in [sample_api_error.dart](reference/lib/service/domain/enum/sample_api_error.dart) |
| A Page with one module that returns a result on an action | [sample_edit_page.dart](reference/lib/page/sample_edit/sample_edit_page.dart) |
| A Page that returns its current value on any back | [sample_counter_page.dart](reference/lib/page/sample_counter/sample_counter_page.dart) |
| A Page that composes and coordinates modules (wide/narrow, list/detail) | [page/sample/](reference/lib/page/sample/) |
| A tab root Page with one module, no PageData, no result | [page/sample_invite/](reference/lib/page/sample_invite/) |
| A Page that switches between two modules; a full-screen modal over the TabBar that returns a typed result or `closed` | [page/sample_invite_code/](reference/lib/page/sample_invite_code/), the `sampleInviteCode` route in [go_router_config.dart](reference/lib/router/go_router_config.dart), `openSampleInviteCode` / `closeSampleInviteCode` in [app_navigator.dart](reference/lib/router/app_navigator.dart) |
| A Page that acts on a child Page's result: confirm, write through its own module, notice, reload; another shell for another result; nothing when closed | `_onCodeTap` in [sample_invite_page.dart](reference/lib/page/sample_invite/sample_invite_page.dart) |
| A static Page | [setting_page.dart](reference/lib/page/setting/setting_page.dart) |
| A bottom sheet that hosts a module and returns whether anything changed; the Page that opens it and reloads | [sheet/sample_edit/](reference/lib/sheet/sample_edit/), `_onItemEditTap` in [sample_page.dart](reference/lib/page/sample/sample_page.dart) |
| The signed-in user (id, tag), passed into a Page; the tag a mock run starts with | [app_controller.dart](reference/lib/app/controller/app_controller.dart), the `sampleInvite` branch and `sampleInviteCode` route in [go_router_config.dart](reference/lib/router/go_router_config.dart), `mockUserTag` in [app_dependencies.dart](reference/lib/app/app_dependencies.dart) |
| PageData, PageResultData | [feature/sample/domain/model/](reference/lib/feature/sample/domain/model/) |
| Routes, typed navigation, tabs; closing dialogs only | [router/](reference/lib/router/) |
| Loading, confirm and error dialogs; a confirm dialog that awaits the write; the success notice; the bottom action bar | [widget/](reference/lib/widget/) |
| Colours and default widget styles | [app/theme/](reference/lib/app/theme/) |
| Tests | [test/](reference/test/) |

---

## 2. Glossary

Use these terms exactly.

| Term | Meaning |
|---|---|
| **Feature** | A domain concept (`sample`, `member`): a folder under `lib/feature/` holding that concept's domain and its modules. |
| **Module** | One independently operable piece of UI: one **View** + one **Controller** + one **BLoC**. It does not know where it is placed. |
| **View** | The module's `StatelessWidget`. Renders state, sends intents to its Controller, reports outward through **output callbacks**. |
| **Controller** | A plain class holding a module's or Page's logic. Holds its BLoC and turns BLoC results into what its caller needs. |
| **BLoC** | Holds one module's or Page's state. Calls UseCases. |
| **Page** | A route entry. Composes modules into a layout. Its widget does only what needs a `BuildContext`; its logic, including coordination between modules, lives in its Controller. |
| **Sheet** | A bottom sheet shell: hosts one module and owns its Controller like a Page, but is not a route. A Page opens it; it returns its result as the Future's value. |
| **Shell** | What hosts a module: a Page or a Sheet. |
| **Page factory** | The top-level function that builds a Page's Controller and everything under it (`createSamplePageController`); a sheet factory does the same for a Sheet (`createSampleEditSheetController`). |
| **PageData / PageResultData** | A Page's typed input / typed output. |
| **ResultHolder** | The box a Page writes its result into, so every way of leaving returns it. |
| **ActionResult** | What an awaited intent returns: `isSuccess` and an i18n `errorKey`. |
| **AppNavigator** | The only navigation entry point: one typed method per destination. |
| **Leaf widget** | A small widget with no Controller and no `BlocBuilder`. The only place local UI state lives. |
| **Static widget** | A widget with no UseCase calls and no changing value (a confirm dialog). |
| **One-off effect** | Something that happens once instead of being displayed: navigation, dialog, snackbar. |

---

## 3. Layout

The reference app's [lib/](reference/lib/) is the layout. Roles that the sample does not show:

```
lib/
  domain/<concept>/        # cross-feature shared domain, created only on demand (R-XF)
  feature/<f>/presentation/<module>/widget/   # leaf widgets of one module
test/                      # mirrors lib/
```

- **R-LAY-1 (judge)** Files live where the reference app puts files of the same role: a Page in `lib/page/<p>/`, a Sheet in `lib/sheet/<s>/` next to it, a module in `lib/feature/<f>/presentation/<m>/`.
- **R-LAY-2 (judge)** A module folder holds exactly one `*_view.dart`, one `*_controller.dart`, and one `bloc/`.
- **R-LAY-3 (judge)** PageData and PageResultData live in `lib/feature/<f>/domain/model/`, never under `lib/page/`.

---

## 4. Dependencies

| From | May import | Must not import |
|---|---|---|
| `lib/page/<p>/**` | its own page; `lib/sheet/**`; `lib/feature/**`; `lib/domain/**`; `lib/app/**`; `lib/widget/**`; `lib/service/domain/**` (converters, for the factory); `router/app_navigator.dart`, `router/route_exit_listener.dart` | another `lib/page/<q>/**`; repository implementations; `app_go_router.dart` |
| `lib/sheet/<s>/**` | as `lib/page/<p>/**`, with its own sheet in place of its own page | `lib/page/**`; another `lib/sheet/<t>/**`; repository implementations; `app_go_router.dart` |
| `lib/router/**` | `lib/page/**`; `lib/sheet/**` (sheet factories, for route builders); `lib/feature/*/domain/model/**`; `lib/app/**` | the rest of `lib/feature/**` |
| `lib/feature/<a>/**` | its own feature; `lib/domain/**`; repository interfaces and DTOs; `lib/service/**` error enums, converters, `ApiFailure`; `lib/app/**`; `lib/widget/**` | `lib/page/**`; `lib/sheet/**`; `lib/feature/<b>/**`; repository implementations |
| `lib/feature/<a>/presentation/<m1>/**` | its own module; its feature's `domain/` | another module `presentation/<m2>/**` |
| `lib/widget/**` | `lib/widget/**`; `lib/app/**`; `router/app_go_router.dart` (to close dialogs) | `lib/feature/**`, `lib/page/**`, `lib/sheet/**` |
| `lib/domain/**` | repository interfaces and DTOs; service error enums and `ApiFailure` | `lib/feature/**`, `lib/page/**`, `lib/sheet/**` |
| `lib/repository/**` | `lib/service/**` | `lib/feature/**`, `lib/page/**`, `lib/domain/**` |

- **R-DEP-1 (script)** No import breaks the table. Only `lib/page/` and `lib/router/` import `lib/sheet/`.
- **R-DEP-2 (script)** Repository implementations are imported only by [app_dependencies.dart](reference/lib/app/app_dependencies.dart).

### Cross-feature needs (R-XF)

When feature A needs something from feature B, apply in order. Decide it yourself; don't ask.

1. **Use A's own entity.** If A's API already returns the value, add the field to A's entity.
2. **Move to `lib/domain/<concept>/`.** If A really needs B's entity or UseCase, move exactly that piece there and point both features at it.
3. **Move only what is shared.** Everything else stays in B. `lib/domain/` is never created in advance.

---

## 5. Layer chain

```
Page ─▶ Controller ─▶ BLoC ─▶ UseCase ─▶ I…Repository ◀─ Repository | MockRepository ─▶ ApiService
```

- **R-LAYER-1 (script)** Widgets never call `bloc.add`; intents go through Controller methods.
- **R-LAYER-2 (judge)** A BLoC's constructor takes UseCases, never a repository.
- **R-LAYER-3 (judge)** A UseCase's constructor takes repository interfaces only.
- **R-LAYER-4 (judge)** No layer is skipped, even for a pass-through UseCase. Only a static widget has no Controller: a dialog returns the user's answer and never does async work. The caller's Controller does the work ([app_confirm_dialog.dart](reference/lib/widget/app_confirm_dialog.dart)).

---

## 6. Module

### Splitting

A module owns one independently operable piece of functionality. Split when one part's output is another's input (filter → list) and the parts also work alone, when the parts have different data sources or refresh timing (a search over the list's own data and its results do not count: see below), or when one part may appear alone in another layout (list vs detail). Do not split states or operations of the same data (loading/error/empty of one list; the fields and submit button of one form).

What belongs to a module depends on how the piece is defined, not on the widget: a list may own its search field when the two only make sense together, and then the module decides when the field shows (hidden in the empty state). A search over the same data the list shows, whose results replace the list in place and whose actions (add, accept) change that list, is part of the list module: field, local filter, server search, results and their writes in one module, the query in its BLoC, no Page coordination. A separate search module is for a field that drives several modules ([sample_search/](reference/lib/feature/sample/presentation/sample_search/)). Navigation never belongs to a module: every way out is an output callback, and the Page navigates (R-VIEW-3).

Self-check: describe the module in one sentence. If it needs "and" to join two things that each work on their own, split.

- **R-MOD-1 (judge)** Each module passes the self-check.
- **R-MOD-2 (judge)** Modules never reference each other. The Page coordinates them (R-PAGE-2).

### View

- **R-VIEW-1 (judge)** A View is a `StatelessWidget`, never calls `init()` or `dispose()`, and rebuilds only through `BlocBuilder<XxxBloc, XxxState>(bloc: controller.bloc, …)`.
- **R-VIEW-2 (script)** No `BlocListener` or `BlocConsumer` anywhere: what happens once follows an await, never a state listener.
- **R-VIEW-3 (judge)** Its constructor takes its Controller plus output callbacks. Outputs leave the module only through them. It never navigates.
- **R-VIEW-4 (judge)** A View holds no logic beyond choosing what to render, plus the flow of its own actions: a confirm dialog when the action needs one, await the Controller, then show feedback or call an output callback ([sample_edit_view.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart), R-FLOW-1).
- **R-VIEW-5 (judge)** Arrangement-only responsiveness (columns, spacing) stays inside the View, using `AppLayout`.
- **R-VIEW-6 (judge)** **A reload keeps what is on screen.** The View shows its spinner only while nothing has loaded yet (no data in state), not on every `inProgress`, so a reload the Page starts leaves the old data up until the new data replaces it ([sample_list_view.dart](reference/lib/feature/sample/presentation/sample_list/sample_list_view.dart)).
- **R-VIEW-7 (judge)** **Buttons pinned to the bottom go in one shared bar.** A module whose design pins its action buttons to the bottom puts them in [`BottomActionBar`](reference/lib/widget/bottom_action_bar.dart), one full-width button or a `Row` of them, below an `Expanded` content area. The bar's height lives only there, so a notice can float just above it (R-FLOW-1) ([sample_edit_view.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart)).
- **R-VIEW-8 (judge)** **A list scrolls only when it must.** A vertical `ListView` with no physics of its own gets `AlwaysScrollableScrollPhysics`: on iOS, content that fits still bounces and takes the drag meant for a sheet around it. A module's `ListView` that should not scroll when its content fits sets `physics: const ScrollPhysics()`; when the content does not fit it still scrolls ([sample_edit_view.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart)). Its View tests cover both under `TargetPlatformVariant.only(TargetPlatform.iOS)`: content that fits does not move when dragged; on a view too small for it, it scrolls.

### Local UI state

- **R-LOCAL-1 (script)** `setState`, `ValueNotifier`, and other local state appear only in leaf widgets. Pages, Sheets and Views have none.
- **R-LOCAL-2 (judge)** A value may be local only if one leaf widget reads it and it is never submitted, shared, or needed by a test: password visibility, expand/collapse. Anything saved, shared, or read by several widgets belongs in a BLoC. Flutter's UI controllers (`TextEditingController`, `FocusNode`, `ScrollController`) are not local state: they belong to the module Controller (R-CTRL-8).
- **R-LOCAL-3 (judge)** A leaf widget does not pass its local value out. A text field gets its `TextEditingController` (and `FocusNode`, if anything outside it moves focus) from the module Controller and forwards each change to a Controller intent ([sample_edit_title_field.dart](reference/lib/feature/sample/presentation/sample_edit/widget/sample_edit_title_field.dart), [sample_search_field.dart](reference/lib/feature/sample/presentation/sample_search/widget/sample_search_field.dart)).

### Look

- **R-THEME-1 (judge)** Colours live in one place, [color_style.dart](reference/lib/app/theme/color_style.dart) (`ColorStyle`, `static const` only), and [app_theme.dart](reference/lib/app/theme/app_theme.dart) builds `lightTheme` from them: the colour scheme and the default style of each widget the app uses (buttons, AppBar, dialogs, SnackBar, tab bar, inputs). A widget takes its look from the theme first and uses `ColorStyle.xxx` only for a colour the theme does not cover. No `Color(…)` or `Colors.xxx` (except `Colors.transparent`) outside `lib/app/theme/`.

### User-visible text

- **R-I18N-1 (script)** Every string a user reads goes through `'key'.tr(context)` (values with `.re([...])`), from `assets/i18n/en_US.json` and `zh_TW.json` ([app_localizations.dart](reference/lib/app/locale/app_localizations.dart)). Keys are snake_case (`sample_edit_title`). A string literal with letters in `lib/feature/*/presentation/`, `lib/page/`, `lib/sheet/`, or `lib/widget/` is allowed only as a key or a `Key` value.
- **R-I18N-2 (script)** Every key the code uses exists in every `assets/i18n/*.json`, and all files have the same keys.
- **R-I18N-3 (judge)** Error enums become text in one place: the converter's `message(error)` returns the key ([sample_api_error_convert_usecase.dart](reference/lib/service/domain/usecase/sample_api_error_convert_usecase.dart)). The Controller calls it; the View only shows `errorKey.tr(context)` and never sees an error enum. Server data (a title) is shown as is.

---

## 7. Controller

Reference: [sample_edit_controller.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_controller.dart), [sample_list_controller.dart](reference/lib/feature/sample/presentation/sample_list/sample_list_controller.dart).

- **R-CTRL-1 (judge)** A Controller is a plain class (not `ChangeNotifier`). It gets its BLoC, and the converter when it reports errors, through the constructor, and exposes the BLoC as `bloc`. `dispose()` closes the BLoC.
- **R-CTRL-2 (judge)** **Awaitable intent** (a save, a reload whose caller decides something): create a `Completer`, add the event with `onDone`, await it, and return `ActionResult`. On failure, `errorKey` comes from `converter.message(error)`. A plain `bool` is not enough, because the message depends on why it failed.
- **R-CTRL-3 (judge)** **Fire-and-forget intent** (`init()` loading, a retry button): add the event with a Completer and don't await it. The outcome shows through state (`LoadStatus`, `error`). Whether a load is awaited is the caller's choice: the module shows its outcome through state either way. Retry stays inside the module when the module keeps the query it last ran in its own state ([sample_list_controller.dart](reference/lib/feature/sample/presentation/sample_list/sample_list_controller.dart)). When retrying needs input the Page owns, the retry button is an output callback (`onRetry`) and the Page Controller repeats the query.
- **R-CTRL-4 (judge)** **Sync intent** (counter +/−, toggles, `setSelected`): `void`, one `bloc.add`.
- **R-CTRL-5 (judge)** A persistent error kept in state is shown through `controller.errorKey(state.error)`. A heading the design gives every failure ("Failed to load") is the View's own key, shown above that reason; the reason still comes from the converter ([sample_list_view.dart](reference/lib/feature/sample/presentation/sample_list/sample_list_view.dart)).
- **R-CTRL-6 (judge)** Read methods over state are allowed (`getValue()`). Public input methods are the module's API for its shell, a Page or a Sheet (`load(id)`, `setSelected(id)`). A module that needs a parameter to load does not fetch in `init()`; it loads when its shell calls it, and keeps the id in state so Retry repeats it. Its writes take no id: the BLoC acts on the item it has loaded ([sample_edit_bloc.dart](reference/lib/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart)). Fixed context that does not change while the module lives (the signed-in `userId`) is not such a parameter: it comes through the Controller's constructor, the Controller puts it into each event, the BLoC, UseCase and repository take it as a call parameter, and the module may fetch in `init()` ([sample_invite_list_controller.dart](reference/lib/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_controller.dart)).
- **R-CTRL-8 (judge)** **The Controller is the module's view model.** Besides the BLoC it owns the module's Flutter UI controllers (`TextEditingController`, `FocusNode`, `ScrollController`): created with it, disposed in its `dispose()`, handed to widgets by the View. One that an intent writes after an `await` (filling a loaded title) is nullable and set to null in `dispose()`, so a load that finishes after the Page left skips it ([sample_edit_controller.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_controller.dart)). The BLoC stays the truth for what is drawn; the text controller is the editing buffer, kept in step by the Controller's intents (clearing a search clears both, and can move focus) ([sample_search_controller.dart](reference/lib/feature/sample/presentation/sample_search/sample_search_controller.dart)). The View stays a `StatelessWidget` (R-VIEW-1). **Exception: a platform plugin's widget that owns its own platform controller** (a camera scanner that creates, starts and disposes its camera itself). It applies when no intent of the module has to drive that controller; when one does (a torch button, pausing the camera), the module Controller owns it as above. The plugin widget lives alone in one leaf widget of the module (`widget/`), which may show the plugin's own error or access-denied UI. Its callback goes through the View to a module Controller method, as any input does, and tests drive the module through that method or callback, never through the plugin; the plugin's platform channels are stubbed once for every test in `flutter_test_config.dart` (for a camera: access denied). See [sample_invite_code_camera.dart](reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/widget/sample_invite_code_camera.dart) and [no_camera.dart](reference/test/helpers/no_camera.dart).
- **R-CTRL-7 (judge)** **Getters lag intents.** A getter reads `bloc.state`, which shows an intent only after the BLoC handled it. Within one method, use the value you just passed instead of reading it back. After awaiting an intent's `Future`, the Page Controller may read the module's state (`await list.load(q); filter.setCount(list.resultCount);`): the handler completes `onDone` and emits in the same step (R-BLOC-3). If a newer request overtook it, state shows the newer one instead, which is what the screen should show; read state, not the awaited result. A View does the same with a result its intent put in state (`controller.resolved` after `await controller.read(code)`, [sample_invite_code_reader_view.dart](reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/sample_invite_code_reader_view.dart)).

---

## 8. BLoC and state

Reference: [sample_list/bloc/](reference/lib/feature/sample/presentation/sample_list/bloc/), [sample_edit/bloc/](reference/lib/feature/sample/presentation/sample_edit/bloc/).

- **R-BLOC-1 (judge)** Events are `<Module><Verb>Event` under an abstract `<Module>Event`. Every event whose handler awaits carries `Completer<Either<XxxApiError, void>> onDone`. Sync events carry none.
- **R-BLOC-2 (judge)** The Completer's success side is `void`. Data never travels through it; it goes into state.
- **R-BLOC-3 (judge)** Async handler order for a load: emit `inProgress` → call the UseCase → branch with `isLeft` / `isRight` → complete `onDone` → emit `succeed` / `failed` with data or error. When a newer request can overtake an older one (a search), keep a request counter in state, always complete `onDone`, and emit the result only if the request is still the newest ([sample_list_bloc.dart](reference/lib/feature/sample/presentation/sample_list/bloc/sample_list_bloc.dart)). Comparing the query is not enough: after A → B → A, the first A's late answer matches. A reload keeps the data it has: `inProgress` does not clear it (R-VIEW-6). A write (a save; accepting or deleting one item) never touches `loadStatus`: call the UseCase → branch → complete `onDone` → on success emit the changed data (an item removed locally, no refetch); on failure emit nothing, since the Loading and error dialogs cover it and the list stays on screen. A search the user submits is neither: it has its own status field (not `loadStatus`), shows an inline spinner while it runs and keeps what was on screen; success replaces the results (an empty list shows the "no results" state, which never shows before a search ran); failure emits nothing but the status, so the screen stays and the app's error feedback shows ([sample_invite_list_bloc.dart](reference/lib/feature/sample_invite/presentation/sample_invite_list/bloc/sample_invite_list_bloc.dart), [sample_edit_bloc.dart](reference/lib/feature/sample/presentation/sample_edit/bloc/sample_edit_bloc.dart)).
- **R-BLOC-4 (judge)** **What stays on screen is state; what happens once is done by whoever awaited.** Loading, error screens, and data are state. Dialogs, snackbars, and navigation follow an await, in a widget.
- **R-BLOC-5 (judge)** **Input that can arrive again and again.** A module fed by a source that repeats itself (a camera reads the code in view many times a second) decides in its BLoC which input to take. State keeps its own resolve status (not `loadStatus`), the resolved result, and what it rejected; `accepts(input)` on state says whether to take one. Input it does not take completes `onDone` with success at once and changes nothing. The Controller method returns `null` for it without adding an event, else awaits and returns the `ActionResult`; whoever awaited reads the result from state (R-CTRL-7) and reports it once through an output callback. Which input to skip, and for how long, is the flow's decision, not this rule's; a timer the BLoC starts for it is cancelled in `close()` ([sample_invite_code_reader/](reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/)).
- **R-STATE-1 (judge)** State is one class with `copyWith`, all fields `final`. No subclass tree, no Equatable. A nullable field's `copyWith` takes `T? Function()?` so it can be cleared.
- **R-STATE-2 (judge)** `LoadStatus` means only how loading the data went: a failed fetch makes it `failed` (an error screen with Retry); a failed write on one item, or a failed search, does not (R-BLOC-3). It is present when the BLoC loads asynchronously, and absent otherwise. Derived flags are getters.

---

## 9. Page

### Responsibilities

- **R-PAGE-1 (judge)** The Page widget does only what needs a `BuildContext`: layout, navigation, Loading and dialogs, and lifecycle. Everything else is in a Controller.
- **R-PAGE-2 (judge)** **Coordination lives in the Page's Controller.** A Page with several modules, or with state shared by them, has `<page>_page_controller.dart` (plus `bloc/` when it holds state). It holds the module Controllers, calls their input methods, merges their results, and covers their `init` / `dispose` ([sample_page_controller.dart](reference/lib/page/sample/sample_page_controller.dart)). The widget passes `controller.list` and `controller.detail` to the Views and calls the Page Controller on their outputs. A Page with one module uses that module's Controller directly ([sample_edit_page.dart](reference/lib/page/sample_edit/sample_edit_page.dart)).
- **R-PAGE-3 (script)** Every dependency comes in through a constructor. No `InheritedWidget` of our own, `context.read` / `watch` / `select`, `Provider.of`, or service locator in `lib/feature/**`, `lib/page/**` or `lib/sheet/**`. App-shell singletons are fine for app-shell actions (`AppGoRouter.instance`, `AppController.instance.setLocale`). App state a Page needs, such as the signed-in user, is read only by the route builder and passed in (R-COMP-3), so the Page and everything under it can be tested by passing a value.
- **R-PAGE-6 (judge)** **A Page that switches between two modules.** The Page Controller holds both module Controllers and covers their `init` / `dispose`; a Page BLoC holds `mode`, and the Page reads it in a `BlocBuilder` and shows that module's View. Each switch button is an output callback inside its module (`onReadTap`, `onMyCodeTap`) that calls a Page Controller method (`showReader()`, `showMyCode()`). What belongs to neither module, the close X, is the Page's. When the flow wants a module refreshed as it shows again, the same Page Controller method calls that module's input method, and the module keeps its old content on screen meanwhile (R-VIEW-6). The module not shown keeps its Controller and state (R-PAGE-5) ([sample_invite_code_page.dart](reference/lib/page/sample_invite_code/sample_invite_code_page.dart), [sample_invite_code_page_controller.dart](reference/lib/page/sample_invite_code/sample_invite_code_page_controller.dart)).

### Lifecycle

- **R-PAGE-4 (judge)** The route builder passes `create: () => createXxxPageController(deps)`, plus any app state the Page needs (`userId: AppController.instance.userId`), read when the Page calls `create`. The Page is a `StatefulWidget` used only for lifecycle: `late final controller = widget.create();`, `init()` in `initState`, `dispose()` in `dispose`. No `setState`. Builders re-run on every navigation; the Page calls `create` once. A tab's Page stays alive while other tabs show, so app state passed in at `create` does not follow later changes; when sign-in exists, signing out must rebuild the tabs (not shown yet).
- **R-PAGE-5 (judge)** The creator disposes. Controllers outlive layout changes: a module removed from the tree by a wide ↔ narrow switch keeps its Controller and state.

### Flows

- **R-FLOW-1 (judge)** **A write.** The widget that owns the action shows `showLoadingDialog`, awaits the Controller, then calls `closeLoadingDialog`. On failure it shows `AppErrorDialog` with `errorKey.tr(context)`. On success the first and only thing it does is call the output callback (`onSaved()`). The Page then writes the result into the holder first, and only then decides what follows: stay, show a success dialog, or leave. When the action needs confirming (decline, delete), the design decides which of two shapes: `AppConfirmDialog` first, then the Loading flow above; or, when the design keeps the confirm dialog open during the write, [`AppAwaitConfirmDialog`](reference/lib/widget/app_await_confirm_dialog.dart), which runs the Controller call itself (spinner on Confirm, Cancel disabled, back blocked), closes, and returns the `ActionResult` (`null` when cancelled) ([sample_invite_list_view.dart](reference/lib/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart) `_onDeclineTap`). Either way, cancelling does nothing, and failure and success are handled as above. An app shows failures one way everywhere, as its design says: `AppErrorDialog` (the reference) or a toast, from one shared function in `lib/widget/`. Success works the same way: every success notice (saved, accepted, sent) goes through one shared function, [`AppNotice.show`](reference/lib/widget/app_notice.dart), so its look changes in one place; no `ScaffoldMessenger` or `SnackBar` outside it. When the module on screen has a bottom action bar (R-VIEW-7), the caller passes `aboveBottomActionBar: true` so the notice floats above the buttons and never covers them ([sample_edit_sheet.dart](reference/lib/sheet/sample_edit/sample_edit_sheet.dart) `_onSaved`). Whether to show a notice, a dialog, or leave is the Page's choice, since only it knows the flow ([sample_edit_view.dart](reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart), [sample_edit_page.dart](reference/lib/page/sample_edit/sample_edit_page.dart)). The Loading dialog blocks taps, Android back and iOS swipe back, so nobody leaves mid-write; nothing else blocks leaving.
- **R-FLOW-2 (judge)** **A Page that awaits.** When the Page starts an action (a refresh in its AppBar), it follows the same shape: Loading → `await controller.refresh()` → close → one error dialog. The Page Controller merges several modules' results into one `ActionResult` ([sample_page.dart](reference/lib/page/sample/sample_page.dart) `_onRefreshTap`). A write the Page decides on (after a child Page's result, R-FLOW-3) goes through its own module's existing write method (`controller.accept(id)`), with the confirm shapes of R-FLOW-1; with `AppAwaitConfirmDialog` running that method, then the error dialog or the shared notice ([sample_invite_page.dart](reference/lib/page/sample_invite/sample_invite_page.dart) `_confirmAccept`).
- **R-FLOW-3 (judge)** **After a child shell reports a change.** When a Page it opened returns saved, or a Sheet returns changed, the Page reloads the affected modules from the server (`controller.refresh()`, `list.reload()`). It does not patch the row locally from the result, and shows no Loading and no error dialog: each module shows the reload through state and keeps its data on screen meanwhile (R-VIEW-6). Nothing reloads when nothing changed ([sample_page.dart](reference/lib/page/sample/sample_page.dart) `_onEditTap`, `_onItemEditTap`). A write inside one module still updates that module's own state (R-BLOC-3). **The caller acts on the result.** A child Page reports only what happened (the invite a code resolved to, or `closed`); the calling Page decides what follows, per result: a confirm dialog, its own module's write, the shared notice, then a reload (R-FLOW-2); a different shell for a different result (a bottom sheet, with a reload if it returns changed); or nothing ([sample_invite_page.dart](reference/lib/page/sample_invite/sample_invite_page.dart) `_onCodeTap`).

### Responsive composition

- **R-RESP-1 (judge)** The breakpoint is defined once, in [app_layout.dart](reference/lib/app/layout/app_layout.dart). No width literal appears elsewhere.
- **R-RESP-2 (judge)** A Page branches on wide/narrow only when the layouts place different modules, or arrange its modules differently (side by side vs stacked). Arranging inside one module stays in its View (R-VIEW-5). One Page instance serves both layouts; resizing changes the composition, never the route or the Controllers.
- **R-RESP-3 (judge)** **List and detail.** The Page decides the layout ([sample_page.dart](reference/lib/page/sample/sample_page.dart)):
  - Wide: list and detail side by side.
  - Narrow: the Page's own `Navigator` with pages `[list, if (selected) detail]`, so drill-down keeps the TabBar and gets native transitions and iOS swipe back. `NavigatorPopHandler` passes Android back to it.
  - The Page owns the selection. When the narrow detail is popped (`onDidRemovePage`), the Page clears the selection. It clears the detail module only after the page has slid out (`RouteExitListener`), so the leaving page never shows an empty detail.

### Bottom sheet shell

Reference: [sample_edit_sheet.dart](reference/lib/sheet/sample_edit/sample_edit_sheet.dart), [sample_edit_sheet_factory.dart](reference/lib/sheet/sample_edit/sample_edit_sheet_factory.dart), `_onItemEditTap` in [sample_page.dart](reference/lib/page/sample/sample_page.dart).

- **R-SHEET-1 (judge)** **A bottom sheet is its own shell, never a Page.** It lives in `lib/sheet/<s>/` (`<s>_sheet.dart`, `<s>_sheet_factory.dart`) and hosts a module the way a Page does, but has no route, no PageData, no `AppNavigator` method, and none of a Page's own parts (AppBar, page buttons). The module is the same one a Page would host and never knows which shell it is in: no "in a sheet" input or check (the sample edit module is hosted by both [sample_edit_page.dart](reference/lib/page/sample_edit/sample_edit_page.dart) and the sheet). A deep link to a sheet is not supported; if one is needed, a full-screen Page hosts the same module.
- **R-SHEET-2 (judge)** **Shape.** `static Future<XxxSheetResult> show(BuildContext context, {required String id, required XxxController Function() create})` first closes the keyboard (`FocusManager.instance.primaryFocus?.unfocus()`), then calls `showModalBottomSheet` on the root Navigator (`useRootNavigator`, `showDragHandle`, `useSafeArea`, `isScrollControlled`). Left open, the keyboard closes under the rising sheet, and when the sheet closes the field behind it gets focus back and the keyboard rises again; both resize the screen while the sheet animates. Its sheet test: keyboard shown, open the sheet, the keyboard is hidden before the sheet rises, and still hidden after the sheet closes. Inside, a `StatefulWidget` used only for lifecycle: `create()` once, `init()` then `load(id)` in `initState` (R-CTRL-6), `dispose()` in `dispose`, no `setState`. It handles the module's outputs; success feedback goes on the sheet's own `Scaffold`, so it shows above the barrier. `show` keeps a local that starts `unchanged`, each successful write sets it to `changed`, and `show` returns it once the sheet is gone: drag down, tap outside and back all return the same thing, with no `ResultHolder` and no `PopScope`. The result type lives in the feature's `domain/model/` (R-LAY-3). Closing Loading inside a sheet closes dialog routes only (`RawDialogRoute` in `popAllDialog`), never the sheet ([app_go_router.dart](reference/lib/router/app_go_router.dart)).
- **R-SHEET-3 (judge)** **Who builds and opens it.** The opening Page's route builder binds the sheet's `create` function (`createEditSheet: () => createSampleEditSheetController(deps)`) and hands it to the Page (R-COMP-3); the Page passes it to `XxxSheet.show`. The Page calls `show` directly, as it shows a dialog: no route, no `AppNavigator` method. What it does with the result follows R-FLOW-3.

---

## 10. Navigation

Reference: [app_navigator.dart](reference/lib/router/app_navigator.dart), [go_router_config.dart](reference/lib/router/go_router_config.dart), [go_router_page.dart](reference/lib/router/go_router_page.dart).

- **R-NAV-1 (judge)** All navigation goes through `AppNavigator`: one typed method per destination, taking the target's PageData fields and returning its PageResultData. Only `AppNavigator` calls `AppGoRouter`, except the dialogs in `lib/widget/`, which use it to close themselves. Routes are named in the `GoRouterPage` enum; callers navigate by name and fill path parameters with `pathParameters`, only inside `AppNavigator`. Only Pages call `AppNavigator`. A Sheet is not a destination: the Page opens it directly (R-SHEET-3). A method may open a route in another tab; the TabBar switches to it (`showSampleDetail`, called from the Invites tab).
- **R-NAV-2 (judge)** A close method pops with the result, or, when there is nothing to pop (a cold deep link), goes to the Page's natural parent.
- **R-NAV-3 (judge)** **Selection in the URL.** `/x` and `/x/:id` are sibling routes sharing one page key, so moving between them updates the same Page. The Page owns the selection and keeps the URL in step with it. A URL change it did not make (a deep link, re-tapping the tab) is applied in `didUpdateWidget`.
- **R-NAV-4 (judge)** Drill-down inside a Page stays on the Page's Navigator and keeps the TabBar. An independent flow (an editor, login, checkout) goes on the root Navigator as its own Page, with its own top-level path (`/sample-edit/:sampleId`). One the design shows as a modal over the TabBar (it slides up, a close X instead of back) is a full-screen dialog route: `pageBuilder` returns `MaterialPage(fullscreenDialog: true)` with `parentNavigatorKey` on the root Navigator, and it keeps its own `AppNavigator.openXxx` / `closeXxx`. It has no iOS swipe back, so its X (the Page's, R-PAGE-6) and Android back are the ways out, and its declared back value (`closed()`) is one of its typed results (R-NAV-5) ([go_router_config.dart](reference/lib/router/go_router_config.dart) `sampleInviteCode`).
- **R-NAV-5 (judge)** **Results.** A Sheet returns its result as the `show` Future's value, with no holder (R-SHEET-2). For each push, `AppNavigator` creates a `ResultHolder`, passes it in the PageData (a `Map` `extra` read back with `fromJson`), and returns `popped value ?? holder.value ?? declared back value` ([result_holder.dart](reference/lib/app/domain/core/result_holder.dart)). The caller never receives `null`. The Page writes the holder:
  - for an action result, first thing in the output callback (R-FLOW-1). What follows a save (stay with a notice, a success dialog, leave) is the design's choice, and the shape is the same for all of them: holder first, then that choice. A button that leaves later (a Done in the AppBar) closes with `holder.value ?? declared back value`, so it returns exactly what back and swipe back would;
  - for a current value, when the route is popped: `PopScope(onPopInvokedWithResult:)` with `canPop` left `true`, so native swipe back keeps working ([sample_counter_page.dart](reference/lib/page/sample_counter/sample_counter_page.dart)).
- **R-NAV-6 (judge)** Nothing blocks back to produce a result. `PopScope(canPop: false)` appears only inside the Loading dialog.
- **R-NAV-7 (judge)** Results are for cross-Page flows. Modules inside one Page coordinate through the Page Controller, never through pop results.
- **R-NAV-8 (judge)** A cold deep link to a Page that returns a result builds its PageData from the path parameters with a fresh holder. Nobody awaits it, so nobody reads the holder.

Retired, do not use: FlutterSample's generic `PageResult<T>`; `BackResultGesture`; `ShellRoute` drill-down with an `InheritedWidget` scope.

---

## 11. Data, errors, composition

### UseCase and repository

- **R-UC-1 (judge)** One UseCase per business operation, most often one API operation, returning `Either<ApiFailure<XxxApiError>, Entity>` (or a `List`) ([get_sample_usecase.dart](reference/lib/feature/sample/domain/usecase/get_sample_usecase.dart)). A write whose API returns no data returns `Either<ApiFailure<XxxApiError>, void>` with `Either.right(null)`. One API that serves several actions (accept, decline) is one UseCase taking an action enum; the Controller still has one method per action ([manage_sample_invite_usecase.dart](reference/lib/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart)). A UseCase is the business layer: when one business operation needs several APIs (the second call takes the first one's answer), its UseCase calls them in order, stops on the first failure, makes the business checks between them (R-ERR-3), and returns one result ([resolve_sample_invite_code_usecase.dart](reference/lib/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart)). Another UseCase that needs one of those APIs alone calls it itself. Neither layer has a count limit: a BLoC uses as many UseCases as its behaviour needs, and a handler whose behaviour combines several business operations calls their UseCases in turn. What decides is whether something is one business operation, never how many APIs or UseCases it takes.
- **R-UC-2 (judge)** It maps DTO → entity. Wire strings that are categories become an enhanced enum with `code`, an `unknown` value, and a `fromStr` that returns `unknown` for a value this app version does not know, never throws ([some_type_enum.dart](reference/lib/feature/sample/domain/enum/some_type_enum.dart)); the UI shows such an item without what depends on its type. An enum that is only sent to the server (an action type) has `code` and no `fromStr` ([sample_invite_manage_type.dart](reference/lib/feature/sample_invite/domain/enum/sample_invite_manage_type.dart)).
- **R-REPO-1 (judge)** `lib/repository/` is organised by API, not by feature: DTO in `domain/model/` (non-null fields, `?? ''` when parsing), `i_<name>_repository.dart`, `<name>_repository.dart`, `<name>_mock_repository.dart`. Interface methods return `Either<ApiFailure<XxxApiError>, Dto>` (a `List<Dto>`, or `void` for a write with no data).
- **R-REPO-2 (judge)** Mock and remote are separate classes. The mock may add a delay; tests never use it (R-TEST-2).

### Errors

- **R-ERR-1 (judge)** Error flow: the service converter turns the server code into an enum (`convertFromErrorCode`) → the UseCase passes `ApiFailure` through unchanged → the BLoC completes `onDone` with the enum, and keeps it in state when it stays on screen → the Controller turns it into a key (`converter.message`) → a widget shows it. Only a UseCase that calls two APIs merges their errors into one.
- **R-ERR-2 (judge)** One error enum per service area (the endpoints of one service, e.g. everything under `/api/sample/`), not per endpoint, in `lib/service/domain/enum/`, with its converter in `lib/service/domain/usecase/` ([sample_api_error.dart](reference/lib/service/domain/enum/sample_api_error.dart)). A new endpoint in the same service area reuses it, adding values and keys as needed.
- **R-ERR-3 (judge)** **An error the app raises itself.** A check the app makes on an API's answer, which ends the same flow a server error would and is shown the same way (the code read is the user's own), is a value in that service area's error enum with no server code: `convertFromErrorCode` never returns it, `message` gives it a key, and the UseCase that makes the check returns it as a Left, so it travels the normal path (Completer → converter message → shown like any other error) ([sample_api_error.dart](reference/lib/service/domain/enum/sample_api_error.dart) `ownCode`, [resolve_sample_invite_code_usecase.dart](reference/lib/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart)). A check that leads somewhere else (another screen, a disabled button) is not an error value.
- **R-EITHER-1 (script)** Branch with `isLeft` / `isRight`, never `.fold()`. No `!` on nullables in feature, domain, page, or sheet code.

### Composition

- **R-COMP-1 (judge)** [app_dependencies.dart](reference/lib/app/app_dependencies.dart) is the only place that picks repository implementations, switched by `--dart-define=USE_MOCK=true`. App state a mock run needs but no sign-in sets (the user's tag) is a fixed value there (`mockUserTag`), which `main.dart` puts into the app shell's initial state when `useMock` is on; from there it reaches Pages like the user id (R-PAGE-3, R-COMP-3).
- **R-COMP-2 (judge)** `lib/page/<page>/<page>_page_factory.dart` holds the Page's factory function, the only place that constructs UseCases, BLoCs, and Controllers ([sample_page_factory.dart](reference/lib/page/sample/sample_page_factory.dart)). A Page with nothing to construct has no factory. A Sheet's factory is `lib/sheet/<s>/<s>_sheet_factory.dart` (`createXxxSheetController(deps, …)`), called once per opening ([sample_edit_sheet_factory.dart](reference/lib/sheet/sample_edit/sample_edit_sheet_factory.dart)).
- **R-COMP-3 (judge)** Route builders only build the Page: route parameters, PageData, app state read from `AppController` (the signed-in user), the `create` function, and the `create` function of each Sheet the Page opens. They construct nothing themselves. Nothing but route builders sees dependencies.

### Security (when a change touches auth, config, or storage)

- **R-SEC-1 (script)** No live secrets in source.
- **R-SEC-2 (judge)** Sensitive tokens use secure storage, never plain prefs or SQLite.
- **R-SEC-3 (judge)** Production config follows the repo's env, flavor, or `--dart-define` pattern.

---

## 12. Tests

Paths mirror `lib/` under `test/`. Skills write these tests with the code.

| Layer | Required | Covers | Reference |
|---|---|---|---|
| UseCase | ✅ | Left and Right; DTO → entity | [usecase/](reference/test/feature/sample/domain/usecase/) |
| BLoC | ✅ | Success and failure: `onDone` and state | [sample_list_bloc_test.dart](reference/test/feature/sample/presentation/sample_list/bloc/sample_list_bloc_test.dart) |
| View | ✅ | Each `LoadStatus` renders; each intent reaches the Controller; a write's Loading → await → close → callback order | [sample_list_view_test.dart](reference/test/feature/sample/presentation/sample_list/sample_list_view_test.dart), [sample_edit_view_test.dart](reference/test/feature/sample/presentation/sample_edit/sample_edit_view_test.dart) |
| Page Controller | ✅ when it coordinates | Selection, merged results, without widgets | [sample_page_controller_test.dart](reference/test/page/sample/sample_page_controller_test.dart) |
| Page | ✅ | Wide vs narrow, when it branches; switching between its modules, when it does; every way of leaving (AppBar back, close X, Android back, iOS swipe, or no swipe on a full-screen modal) and the exact result from the `AppNavigator.openXxx` Future, when it returns one; each output's effect (a SnackBar, a navigation); app state passed in reaches the repository; what the Page does with each result of a child Page, including nothing | [test/page/](reference/test/page/) |
| Sheet | ✅ | Opening from the Page (the item loads, on the root Navigator); each write's feedback; the exact result from `show` on every way of closing (drag down, tap outside, back), and the Page's reload after `changed`; nothing changed and nothing reloaded when nothing was written; Loading blocks back and closing it leaves the sheet open; a failed write keeps the sheet; load failure with Retry | [test/sheet/](reference/test/sheet/) |
| Module Controller, remote repository | — | Covered through other tests / not tested | |

- **R-TEST-1 (judge)** The required tests exist and `flutter test` passes.
- **R-TEST-2 (judge)** Test doubles are fakes that can return Left or Right ([fake_sample_repository.dart](reference/test/repository/fake_sample_repository.dart)), never the app's mock. A fake Controller `implements` the real one.
- **R-TEST-3 (judge)** No golden tests.

Copy the test setup from the reference app: [flutter_test_config.dart](reference/test/flutter_test_config.dart) clears the asset cache between tests, [helpers/](reference/test/helpers/) pump a localized widget or the whole app, [app_test.dart](reference/test/app/app_test.dart) checks that the shell boots and every tab opens, [app_go_router_test.dart](reference/test/router/app_go_router_test.dart) checks that closing Loading keeps a sheet open, BLoCs used by widget tests are built inside the test body, iOS gestures and scrolling run under `TargetPlatformVariant.only(TargetPlatform.iOS)`, and a platform plugin's channels are stubbed there once for every test (R-CTRL-8).

---

## 13. Why the result holder

A throwaway prototype (Flutter 3.47.7, go_router 16.3.0) compared ways to return an exact result on every exit. The editor deleted two items; the exact answer is `[item1, item3]`.

| Exit | null → unknown | `Route.currentResult` | **ResultHolder** | `BackResultGesture` |
|---|---|---|---|---|
| Save button | exact | exact | **exact** | exact |
| Android back | unknown | unknown | **exact** | exact |
| iOS swipe, fast | unknown | unknown | **exact** | exact |
| iOS swipe, slow | unknown | unknown | **exact** | ❌ does not pop |
| Fling mid-screen | stays | stays | **stays** | ❌ pops by accident |

`Route.currentResult` fails because go_router completes `push()` with the raw popped value. `BackResultGesture` relies on `PopScope(canPop: false)`, which disables native swipe back. The holder keeps native gestures and returns the exact result, so it became R-NAV-5.
