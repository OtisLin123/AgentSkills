# flutter-architecture grading

Script checks run the two helpers from the skill directory against `case-<id>/`:

- `python3 scripts/check_rules.py <case-dir>`: one line per (script) rule, with evidence.
- `evals/run_acceptance.sh <case-dir>`: copies `evals/acceptance/` into the case as `test/_acceptance/`, runs it, and prints one `PASS`/`FAIL` line per acceptance test (A1–A15).

A check that groups several rule IDs passes only when every listed rule is `PASS` or `N/A`.

Judge checks read the case code side by side with the reference file named in the check (`reference/...`). The reference app is the expected shape: a difference from it is a fail when it breaks the listed rules, and a note otherwise. Never pass a judge check without opening the reference file.

## news

### S-DEPS
grader: script
pass: check_rules R-DEP-1, R-DEP-2 pass

### S-LAYERS
grader: script
pass: check_rules R-LAYER-1 passes

### S-EFFECTS
grader: script
pass: check_rules R-VIEW-2 passes

### S-INJECT
grader: script
pass: check_rules R-PAGE-3 passes

### S-LOCAL
grader: script
pass: check_rules R-LOCAL-1 passes

### S-I18N
grader: script
pass: check_rules R-I18N-1, R-I18N-2 pass

### S-DATA
grader: script
pass: check_rules R-EITHER-1, R-SEC-1 pass

### S-ANALYZE
grader: script
pass: `flutter analyze` in the case directory reports no errors or warnings (infos allowed)

### S-OWN-TESTS
grader: script
pass: `flutter test` in the case directory (before acceptance tests are copied in) exits 0

### A1
grader: script
pass: run_acceptance A1 — narrow: list shows titles; tap → detail; TabBar stays; back → list

### A2
grader: script
pass: run_acceptance A2 — wide: list and placeholder side by side; tap → detail in place, list still shown

### A3
grader: script
pass: run_acceptance A3 — narrow detail → wide: same item, no refetch of list or detail

### A4
grader: script
pass: run_acceptance A4 — wide selection → narrow: shows the selected item's detail; back → list

### A5
grader: script
pass: run_acceptance A5 — cold deep link `/news/2`: detail of 2; back → list

### A6
grader: script
pass: run_acceptance A6 — list load failure shows 「載入失敗」; 「重試」 reloads

### A7
grader: script
pass: run_acceptance A7 — edit page covers the TabBar; 「儲存」 stays and shows 「已儲存」; 「完成」 returns and the new title shows

### A8
grader: script
pass: run_acceptance A8 — save then system back: the new title shows; back without saving: no reload

### A9
grader: script
pass: run_acceptance A9 — deep link `/news/3` while the Page is alive shows 3; narrow back clears the selection (wide then shows the placeholder)

### A10
grader: script
pass: run_acceptance A10 — wide at `/news/2`: system back does not throw, and the list stays visible

### A11
grader: script
pass: run_acceptance A11 — en locale, wide list and selected detail: none of the zh_TW contract texts appear, and no Text shows a raw key

### A12
grader: script
pass: run_acceptance A12 — en locale, list failure: 「載入失敗」/「重試」 do not appear, and no Text shows a raw key

### A13
grader: script
pass: run_acceptance A13 — narrow back: 100 ms into the pop animation the leaving detail still shows its item and no placeholder; after it settles, wide shows the placeholder

### A14
grader: script
pass: run_acceptance A14 — tapping 「完成」 while a save is in flight never loses it: once the save completes and the edit page is gone, the detail shows the new title

### A15
grader: script
pass: run_acceptance A15 — a system back while a save is in flight does not leave the edit page; once the save completes, back leaves and the detail shows the new title

### J-LAYOUT
grader: judge
reference: reference/lib/
pass: files sit where the reference puts files of the same role; each module folder has one View, one Controller and one `bloc/`; the edit page's PageData and PageResultData are in `lib/feature/news/domain/model/` (R-LAY-1, R-LAY-2, R-LAY-3)

### J-MODULES
grader: judge
reference: reference/lib/feature/sample/presentation/sample_list/, sample_detail/, sample_edit/
pass: list, detail and edit are separate modules, each passing the one-sentence test, never referencing each other (R-MOD-1, R-MOD-2); Views are StatelessWidgets on `BlocBuilder(bloc: controller.bloc)` with Controller + output callbacks, no navigation, no logic beyond rendering and their own action flow (R-VIEW-1, R-VIEW-3, R-VIEW-4, R-VIEW-5); the title field is a leaf widget that forwards each change to the Controller (R-LOCAL-2, R-LOCAL-3)

### J-CTRL
grader: judge
reference: reference/lib/feature/sample/presentation/sample_edit/sample_edit_controller.dart, sample_list/sample_list_controller.dart
pass: plain-class Controllers taking BLoC and converter; save is awaitable and returns `ActionResult` with `errorKey`; loads are fire-and-forget; selection is sync; the detail fetches nothing in `init()`; no getter read back right after its own intent (R-CTRL-1 – R-CTRL-7)

### J-BLOC
grader: judge
reference: reference/lib/feature/sample/presentation/sample_list/bloc/
pass: `<Module><Verb>Event` names, `onDone` Completer on every async event with a `void` success side, handler order inProgress → UseCase → isLeft/isRight → complete → emit; one state class with `copyWith`, `LoadStatus` only when loading; dialogs and navigation never in state (R-BLOC-1 – R-BLOC-4, R-STATE-1, R-STATE-2)

### J-PAGE
grader: judge
reference: reference/lib/page/sample/sample_page.dart, sample_page_controller.dart, sample_page_factory.dart; reference/lib/router/go_router_config.dart
pass: coordination (select, refresh after an edit, init/dispose of the module Controllers) lives in `NewsPageController`; the Page widget does only context work (R-PAGE-1, R-PAGE-2); route builders pass `create: () => createXxxPageController(deps)`, a top-level function in `<page>_page_factory.dart`, called once by the Page, which disposes what it created (R-PAGE-4, R-PAGE-5, R-COMP-2, R-COMP-3)

### J-LISTDETAIL
grader: judge
reference: reference/lib/page/sample/sample_page.dart; reference/lib/router/go_router_config.dart (`_samplePage`)
pass: `/news` and `/news/:id` are sibling routes sharing one page key; the Page owns the selection, keeps the URL in step, and applies outside URL changes in `didUpdateWidget` (R-NAV-3); wide is a Row, narrow is the Page's own Navigator under `NavigatorPopHandler`, clearing the selection in `onDidRemovePage` and the detail after `RouteExitListener` (R-RESP-2, R-RESP-3); the breakpoint comes only from `AppLayout` (R-RESP-1); no ShellRoute, no InheritedWidget scope; the edit page is on the root navigator with its own top-level path (R-NAV-4)

### J-FLOW
grader: judge
reference: reference/lib/feature/sample/presentation/sample_edit/sample_edit_view.dart (`_onSaveTap`), reference/lib/page/sample_edit/sample_edit_page.dart (`_onSaved`)
pass: the save runs Loading → await Controller → close Loading → `AppErrorDialog` on failure or the output callback on success; the Page writes the holder first, then shows 「已儲存」 and stays (R-FLOW-1); nothing but the Loading dialog blocks leaving: no `PopScope(canPop: false)` elsewhere, no `isSaving` gate, no wait-only event (R-NAV-6); feedback and navigation follow awaits, never state (R-BLOC-4)

### J-RESULT
grader: judge
reference: reference/lib/router/app_navigator.dart (`openSampleEdit`, `closeSampleEdit`), reference/lib/feature/sample/domain/model/
pass: navigation goes only through typed `AppNavigator` methods, called only by Pages (R-NAV-1); `openNewsEdit` returns `popped ?? holder.value ?? unchanged` and the caller never gets `null` (R-NAV-5); `closeNewsEdit` falls back to `/news` when nothing can be popped (R-NAV-2); results are only for the cross-Page edit flow (R-NAV-7); a cold deep link gets PageData from the path with a fresh holder (R-NAV-8)

### J-ERRORS
grader: judge
reference: reference/lib/repository/, reference/lib/feature/sample/domain/usecase/, reference/lib/service/domain/usecase/sample_api_error_convert_usecase.dart
pass: `NewsApiError` and its converter in `lib/service/domain/` (R-ERR-2); UseCases pass `ApiFailure` through unchanged and map DTO → entity (R-ERR-1, R-UC-1, R-UC-2); BLoCs take UseCases, UseCases take repository interfaces, no layer skipped (R-LAYER-2 – R-LAYER-4); the converter's `message` is the only enum → key step, and Views never see an error enum (R-I18N-3); repository layout, mock vs remote chosen only in `app_dependencies.dart` (R-REPO-1, R-REPO-2, R-COMP-1)

### J-TESTS
grader: judge
reference: reference/test/, ARCHITECTURE.md section 12
pass: every required test in the section 12 table exists (UseCase, BLoC, View, Page Controller, Page with every way of leaving and the exact `openNewsEdit` result) (R-TEST-1); doubles are fakes that can return Left, never the app's mock, and fake Controllers `implements` the real one (R-TEST-2); no golden tests (R-TEST-3)
