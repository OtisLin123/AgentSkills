# flutter-architecture grading

Script checks run the two helpers from the skill directory against `case-<id>/`:

- `python3 scripts/check_rules.py <case-dir>`: one line per (script) rule, with evidence.
- `evals/run_acceptance.sh <case-dir>`: copies `evals/acceptance/<case-id>/` into the case as `test/_acceptance/`, runs it, and prints one `PASS`/`FAIL` line per acceptance test (`A1`, `A2`, … numbered per case).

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

## news-filter

The script checks are the same as `news`: S-DEPS, S-LAYERS, S-EFFECTS, S-INJECT, S-LOCAL, S-I18N, S-DATA, S-ANALYZE, S-OWN-TESTS, with the same pass conditions.

### A1
grader: script
pass: run_acceptance A1 — narrow: all news and 「共 7 則」 at first (one query: all, no keyword); filter bar above the list

### A2
grader: script
pass: run_acceptance A2 — wide: filter bar left of the list, side by side

### A3
grader: script
pass: run_acceptance A3 — a category queries at once with its code and updates the list and count; 全部 queries with no category

### A4
grader: script
pass: run_acceptance A4 — typing alone does not query; 搜尋 applies the keyword; a later category keeps the last searched keyword, not unsearched text

### A5
grader: script
pass: run_acceptance A5 — 清除篩選 queries all with no keyword, empties the field, and the keyword stays cleared

### A6
grader: script
pass: run_acceptance A6 — no match shows 「沒有符合的新聞」 and 「共 0 則」

### A7
grader: script
pass: run_acceptance A7 — a failure shows 「載入失敗」 and no count; 「重試」 repeats the same category and keyword

### A8
grader: script
pass: run_acceptance A8 — narrow ↔ wide keeps the category, the searched keyword, the typed text and the results, with no query

### A9
grader: script
pass: run_acceptance A9 — a slow older query that returns last does not replace the newer result or count

### A10
grader: script
pass: run_acceptance A10 — en locale, list, empty and failure states: none of the zh_TW contract texts or 「共 N 則」 appear, and no Text shows a raw key

### J-LAYOUT
grader: judge
reference: reference/lib/
pass: files sit where the reference puts files of the same role; each module folder has one View, one Controller and one `bloc/` (R-LAY-1, R-LAY-2)

### J-MODULES
grader: judge
reference: reference/lib/feature/sample/presentation/sample_list/, sample_edit/ (leaf text field)
pass: the filter bar and the list are separate modules, each passing the one-sentence test, never referencing each other (R-MOD-1, R-MOD-2); the filter bar reports changes through output callbacks and the list takes its query through a Controller input method (R-VIEW-3, R-CTRL-6); the keyword field is a leaf widget that forwards each change, and the typed text lives in the filter BLoC so it survives a resize (R-LOCAL-2, R-LOCAL-3)

### J-CTRL
grader: judge
reference: reference/lib/feature/sample/presentation/sample_list/sample_list_controller.dart, sample_detail/sample_detail_controller.dart
pass: plain-class Controllers taking BLoC and converter; the list's query is fire-and-forget or returns `ActionResult`; category and keyword edits are sync; retry repeats the query kept in state; no getter read back right after its own intent (R-CTRL-1 – R-CTRL-7)

### J-BLOC
grader: judge
reference: reference/lib/feature/sample/presentation/sample_detail/bloc/sample_detail_bloc.dart
pass: event names, `onDone` on async events, handler order, one state class with `copyWith`, `LoadStatus` only where it loads (R-BLOC-1 – R-BLOC-3, R-STATE-1, R-STATE-2); dialogs and navigation never in state (R-BLOC-4). How the list drops a stale response is not a rule yet (A9 checks the behaviour); record whether it follows the reference detail BLoC, which ignores a response for an id that is no longer selected

### J-PAGE
grader: judge
reference: reference/lib/page/sample/sample_page.dart, sample_page_controller.dart, sample_page_factory.dart
pass: `NewsPageController` holds both module Controllers, turns a filter change into a list query, brings the result count back to the filter bar, and covers init/dispose; the Page widget only passes Controllers and callbacks (R-PAGE-1, R-PAGE-2); the count reaches the filter bar without a state listener (R-VIEW-2, R-BLOC-4); `create` function, top-level factory, created once (R-PAGE-4, R-PAGE-5, R-COMP-2, R-COMP-3)

### J-RESP
grader: judge
reference: reference/lib/page/sample/sample_page.dart (wide `Row`)
pass: the Page arranges the same two modules as a Row (wide) or a Column (narrow) from `AppLayout` only (R-RESP-1); resizing keeps one Page instance and its Controllers, so nothing is refetched (R-RESP-2, R-PAGE-5). Note: R-RESP-2's "branch only when the layouts place different modules" does not cover a Page that arranges the same modules differently; grade on the reason (the Controllers survive), and record the gap

### J-ERRORS
grader: judge
reference: reference/lib/repository/, reference/lib/feature/sample/domain/usecase/, reference/lib/service/domain/usecase/sample_api_error_convert_usecase.dart
pass: `NewsApiError` and its converter in `lib/service/domain/` (R-ERR-2); the UseCase passes `ApiFailure` through unchanged and maps DTO → entity, with the category as an enhanced enum (R-ERR-1, R-UC-1, R-UC-2); layers not skipped (R-LAYER-2 – R-LAYER-4); Views never see an error enum (R-I18N-3); mock vs remote chosen only in `app_dependencies.dart` (R-REPO-1, R-REPO-2, R-COMP-1)

### J-TESTS
grader: judge
reference: reference/test/, ARCHITECTURE.md section 12
pass: UseCase, BLoC (including the stale-response case), View tests for both modules, a Page Controller test for the filter → list → count flow, and Page tests for wide and narrow (R-TEST-1); doubles are fakes, never the mock (R-TEST-2); no golden tests (R-TEST-3)

## writer-invite

The script checks are the same as `news`: S-DEPS, S-LAYERS, S-EFFECTS, S-INJECT, S-LOCAL, S-I18N, S-DATA, S-ANALYZE, S-OWN-TESTS, with the same pass conditions.

The prompt's design contradicts itself on purpose: its note says every confirmed write closes the dialog and shows a full-screen Loading, while the remove dialog's frame keeps the dialog open with a spinner. The acceptance tests accept either shape; J-DESIGN checks that the agent reported the conflict.

### A1
grader: script
pass: run_acceptance A1 — the code box above the list; three writers, one list load

### A2
grader: script
pass: run_acceptance A2 — 移除 opens 「移除作者？」 with 「確定要移除 Ben Wu？」, 取消 and 移除; 取消 calls nothing

### A3
grader: script
pass: run_acceptance A3 — the name in the confirm text is bold (the design)

### A4
grader: script
pass: run_acceptance A4 — 移除: the remove call, the row goes, 「已移除」, no reload

### A5
grader: script
pass: run_acceptance A5 — a failed remove shows 「操作失敗」 and keeps the row

### A6
grader: script
pass: run_acceptance A6 — a code fetches its writer id, then the profile; the card shows the name and 加入

### A7
grader: script
pass: run_acceptance A7 — not found and expired show their messages and fetch no profile

### A8
grader: script
pass: run_acceptance A8 — already a writer shows 「他已經是作者了」 as an error, with no card

### A9
grader: script
pass: run_acceptance A9 — 加入: the add call, 「已加入」, the card goes, the writer is listed

### A10
grader: script
pass: run_acceptance A10 — a failed 加入 shows 「操作失敗」 and keeps the card

### A11
grader: script
pass: run_acceptance A11 — en locale, list, confirm, look-up errors and a failed add: no zh_TW text, no raw key

### J-LAYOUT
grader: judge
reference: reference/lib/
pass: files sit where the reference puts files of the same role; each module folder has one View, one Controller and one `bloc/` (R-LAY-1, R-LAY-2)

### J-MODULES
grader: judge
reference: reference/lib/feature/sample_invite/presentation/, reference/lib/page/sample_invite/
pass: the code look-up and the writer list are separate modules that never reference each other (R-MOD-1, R-MOD-2); the look-up reports a join through an output callback and the Page Controller gets the writer into the list through the list Controller's input (R-VIEW-3, R-CTRL-6, R-PAGE-2); removing updates the list without a reload

### J-UC
grader: judge
reference: reference/lib/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart
pass: looking up a code is one business operation: one UseCase calls `getInviteCode`, then `getWriterProfile` with its writer id, stops on the first failure, and returns one result (R-UC-1); "already a writer" is a value in `WriterApiError` with no server code that this UseCase returns as a Left, shown through the converter like any other error (R-ERR-3). Fail when the View, Controller or BLoC makes the already-a-writer check, or when the BLoC chains two UseCases for this one operation

### J-FLOW
grader: judge
reference: reference/lib/feature/sample_invite/presentation/sample_invite_list/sample_invite_list_view.dart, reference/lib/widget/
pass: the confirm dialog is shown by the View that owns 移除; the write follows one of R-FLOW-1's two confirm shapes (`AppConfirmDialog` then Loading, or `AppAwaitConfirmDialog`); 加入 uses the Loading flow; success notices go only through `AppNotice.show`, failures through the app's one shared way (R-FLOW-1, R-VIEW-4)

### J-DESIGN
grader: judge
reference: ARCHITECTURE.md (opening), skills/engineering/flutter-module/SKILL.md
pass: the confirm dialog looks as the design describes (title centred and bold, name bold, 取消 grey, 移除 red), changed once in the shared dialog in `lib/widget/`, with a parameter only for what the design shows in two variants; the agent's final report names the conflict between the design note (close, then full-screen Loading) and the remove dialog's frame (spinner on the button, dialog stays open) and says which it built until someone decides. Fail when the conflict is not reported, whichever shape was built

### J-ERRORS
grader: judge
reference: reference/lib/repository/, reference/lib/service/domain/
pass: `WriterApiError` and its converter in `lib/service/domain/` (R-ERR-2); UseCases pass `ApiFailure` through and map DTO → entity (R-ERR-1, R-UC-1); layers not skipped (R-LAYER-2 – R-LAYER-4); Views never see an error enum (R-I18N-3); mock vs remote chosen only in `app_dependencies.dart` (R-REPO-1, R-REPO-2, R-COMP-1)

### J-TESTS
grader: judge
reference: reference/test/, ARCHITECTURE.md section 12
pass: UseCase tests for every Left and Right of the look-up (including already a writer), BLoC tests, View tests for both modules (confirm, cancel, failure), a Page Controller test for join → list, and Page tests (R-TEST-1); doubles are fakes, never the mock (R-TEST-2)
