# flutter-architecture eval history

End-to-end runs of the whole flutter skill chain on `evals/fixtures/shell`.

## iteration-1 — 2026-12-03

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 28/28 (previous: —)

| case | pass | failed checks |
| --- | --- | --- |
| news | 28/28 | — |

notes: first end-to-end run. The agent reported 11 places where the skills were unclear or contradictory, and the run worked around all of them. A9 was added after a mutant (didUpdateWidget disabled) passed A1–A8. The R-COMP-2 checker false positive on multi-line constructor declarations is fixed.

## iteration-2 — 2026-12-03

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 29/29 (previous: 28/28; 28/29 when iteration-1 is re-scored with A10)

| case | pass | failed checks |
| --- | --- | --- |
| news | 29/29 | — |

notes: the 9 gaps from iteration-1 are fixed (pinned shell APIs, scope builders, close methods, PageData exemption for shells, text-field and reload rules, shared fakes path). This run found a real defect in the rulebook: R-NAV-1 said to unmount the child Navigator in wide, which crashes on a system back. R-NAV-1, section 11, and SHELL-PAGE were corrected, and acceptance A10 was added; it fails on iteration-1's output. The checker's R-BLOC-1 now treats async closures as async, and R-LOCAL-1 now sees leaf TextEditingControllers. Open: the pop animation briefly shows the placeholder when narrow back clears the selection; no i18n rule.

## rubric change — 2026-12-03 (i18n, no new run)

Added R-I18N-1/2 (script) and R-I18N-3 (judge): every user-visible string goes through `context.tr` and both `assets/i18n/en.json` and `zh_TW.json`. The fixture gained `context.tr(key, [args])` with `{name}` placeholders and `test/helpers/localized_app.dart`. Acceptance now runs in zh_TW (A1–A10) and adds A11/A12 in en. The rubric adds S-I18N, A11, A12, J-I18N (29 → 33 checks).

Re-scored: iteration-1 and iteration-2 both fail S-I18N, A11, A12 (labels were Chinese literals in `static const` fields); J-I18N not re-judged. Validation: an i18n'd copy of iteration-2's output passes all 42 checker rules and A1–A12; dropping one key from `en.json` fails R-I18N-2 and A11.

## iteration-3 — 2026-12-04

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 33/33 (previous: 29/29; at most 30/33 when iteration-2 is re-scored with the i18n checks)

| case | pass | failed checks |
| --- | --- | --- |
| news | 33/33 | — |

notes: first run with the i18n rules. Every label went through `context.tr` with matching `en.json`/`zh_TW.json`, and the View maps error enums to keys. A1–A12 pass in zh_TW and en, with 87 of the agent's own tests passing. The agent reported these gaps:
- R-CTRL-3 flags reload intents that delegate to a helper.
- It is unclear whether a save confirmation that stays on screen is state or an effect.
- There is no URL rule for a root Page opened from a shell detail; it used `/news-edit/:newsId`.
- Building PageData with a fresh ResultHolder on a deep link isn't covered.
- Nothing says what a UseCase returns when Right is null.
- SHELL-PAGE's `showNewsList(selectedId:)` name, and `c.init()` on the bundle.
- §12 `localizedApp` conflicts with flutter-page's "pump through the route" for shell Pages.
- Still open: the placeholder flash during the narrow back animation.

## iteration-4 — 2026-12-04

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 34/34 (previous: 33/33; 33/34 when iteration-3 is re-scored with A13)

| case | pass | failed checks |
| --- | --- | --- |
| news | 34/34 | — |

notes: all 7 gaps from iteration-3 and the back-animation flash were fixed before this run (see iteration-4/meta.md). The flash fix adds `RouteExitListener` to the shell, and A13 checks the screen mid-pop: iteration-3 fails it and this run passes it. The checker passed on its first run, with no R-CTRL-3 hits this time. The agent's own tests: 92 pass, including exact-PageResult tests for Done, back and swipe.

New gaps the agent reported:
- `_wasWide` is a mutable Page field, which R-PAGE-5 and R-LOCAL-1 don't name as allowed.
- SHELL-PAGE reads `selectedId` right after `select()`, which is stale in the same call stack.
- There is no close behaviour for a result Page opened by a cold deep link; the agent used `go(news)`.
- There is no pattern for blocking Done while a save is still in flight.
- flutter-module's `pumpAndSettle` hangs while a spinner is showing.
- SHELL-PAGE shows `builder:`, but the shell uses `pageBuilder`.
- One event for list retry and reload is enough.
- The Page and module key conventions overlap.

## rubric change — 2026-12-04 (iteration-4 gaps, no new run)

Fixed the 8 gaps from iteration-4:
- R-LOCAL-1 and R-PAGE-5 allow the shell's `_wasWide`.
- New R-CTRL-9: getters lag intents.
- R-CTRL-3: intents may share one load event.
- R-NAV-5: a close method goes to the parent when there is nothing to pop. The shell's `AppGoRouter.canPop` is added, and the fixture and bootstrap are updated.
- New R-PAGE-7: an exit that depends on module state is a module output, disabled while the intent is in flight.
- SHELL-PAGE uses `pageBuilder` with `GoRouterPage` plus a `Builder`.
- flutter-module: no `pumpAndSettle` while a spinner shows.
- §12: segment count separates Page keys from module keys.

The case prompt gains the in-flight Done requirement, and acceptance adds A14. The rubric goes to 35 checks.

Re-scored: iteration-4 fails A14 (Done during a save left with `unchanged`, so the detail kept the old title), so 34/35. Validation: a copy of iteration-4 with Done moved into the edit module and disabled while saving passes all 42 checker rules and A1–A14.

## iteration-5 — 2026-12-04

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 35/35 (previous: 34/34; 34/35 when iteration-4 is re-scored with A14)

| case | pass | failed checks |
| --- | --- | --- |
| news | 35/35 | — |

notes: the 8 iteration-4 fixes held.
- 完成 became a module output, disabled while saving (R-PAGE-7).
- The close method falls back to `/news` when nothing can be popped.
- `_select` passes the id on rather than reading the getter back (R-CTRL-9).
- The fake has `holdUpdate`.
- 91 of the agent's own tests pass.

Gaps the agent reported:
- A Page can't import another Page's PageResult type (R-DEP-1); it only compiles because the type is inferred.
- R-PAGE-7 says only "disabled". The agent also made the handler wait for the save, with an event that only waits; R-BLOC-3 has no shape for that.
- A back or swipe during a save still returns `unchanged`, because R-NAV-8 forbids blocking back.
- SHELL-PAGE doesn't say where the narrow child routes' AppBar lives.
- flutter-page step 7's "assert the exact result" can only be checked indirectly when the caller is a shell Page.

Also unverified: a possible ordering race between `finish()` and `onSaved` (see grading.md).

## rubric change — 2026-12-07 (iteration-5 gaps, no new run)

Fixed the 5 gaps from iteration-5 and the 完成 race. The flow is now: you can't leave while a save is running.
- R-PAGE-7 is rewritten. While a save is in flight, Done is disabled, and back, Android back and iOS swipe-back are blocked. The edit module's View owns both, with `PopScope(canPop: !state.isSaving)`. The result is known before the route pops. There's no wait-only BLoC event, and no ordering for the 完成 path to get right. An API timeout unblocks a save that never answers.
- R-NAV-8 allows only that `PopScope`, and it carries no result.
- R-DEP-1: a Page may import another Page's `model/` (PageData, PageResult). The checker allows it, and other files of another Page still fail.
- SHELL-PAGE: each narrow child route has its own Scaffold and AppBar, and wide has one over both panes.
- flutter-page step 7 and the §12 test table: call `AppNavigator.openXxx` from the test and assert the Future's exact result. When a save can be in flight, check that Done and back are blocked, then that the saved result comes back.
- Found while doing this: `evals/.gitignore` had `test/`, which also hid `fixtures/shell/test/`. Those 9 fixture tests and helpers were never committed. It is now `/test/`.

An earlier draft of this change let you leave at once, with `ResultHolder.track` / `settled` waiting for the save. It was dropped in favour of blocking, which is simpler and easier to predict.

The case prompt now says 完成, back and swipe wait for the save to finish. Acceptance adds A15, and J-RESULT checks the `PopScope`. The rubric goes to 36 checks.

Re-scored: iteration-5 fails A15, because back during a save leaves the page at once and the detail keeps the old title. It also fails J-RESULT (no `PopScope`, a wait-only event), so it scores 34/36. Validation:
- A15 fails on iteration-5 at "leaving is blocked".
- A copy of iteration-5 with `PopScope(canPop: !busy)` in the edit View, and `finish()` removed from Done, passes all 42 checker rules and A1–A15.
- A first version of A15 checked after a single 500 ms pump. A page that had already popped was still in the tree then, so the check passed by accident. It now pumps 10 frames.

## iteration-6 — 2026-12-07

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 36/36 (previous: 35/35; 34/36 when iteration-5 is re-scored with A15)

| case | pass | failed checks |
| --- | --- | --- |
| news | 36/36 | — |

notes: the iteration-5 fixes held.
- The edit View blocks leaving while saving: `PopScope(canPop: !state.isSaving)` and Done disabled. There's no wait-only event or tracking.
- Each narrow child route has its own AppBar.
- The PageResult tests use the exact result on every exit, including a save in flight (Done, back and swipe blocked).
- 96 of the agent's own tests pass. The checker passed on its first run.

Gaps the agent reported:
- An indeterminate spinner during a held save makes `pumpAndSettle` time out. The agent showed a static 「儲存中…」 instead. Nothing in the skills says so.
- R-PAGE-7 relies on an order it doesn't state: `onDone` completes → the View's `onSaved` writes the holder → only then does the rebuild flip `canPop`.
- It's unclear whether an output callback after an await (`onSaved`) needs a `context.mounted` check. Adding one could drop the result.
- SHELL-PAGE doesn't say the `ShellRoute` goes inside the existing News `StatefulShellBranch`.
- `showNewsList` / `showNewsDetail` return `void`, but R-NAV-6 says `Future<void>`.
- flutter-module doesn't say how to build a seeded BLoC for View tests.

## audit — 2026-12-07 / 08 (why the standard became a reference app)

To fix "leaving during a save" in iterations 4–6, the assistant invented a state-driven `PopScope` and a disabled Done button, which drifted from the user's FlutterSample flow. A one-off audit compared FlutterSample, the original 6 skills and the user's decisions with the skills of that time (107 coverage rows, 209 traced rules: 28 conflicts, 14 missing, 21 rules drifting from their sources). The main finding was that the rewrite had dropped almost all example code, so agents filled gaps with generic Flutter. The user's decisions, now built into the reference app, rulebook and skills:
1. Save flow: View shows Loading → awaits the Controller → closes Loading → calls `onSaved()`; the Page writes the holder first, then decides (stay, success dialog, leave). Only the Loading dialog blocks leaving. A success dialog is the Page's choice.
2. Example code lives in a compiling reference app in the repo (FlutterSample upgraded, not the eval's news feature); skills link to its files.
3. The shell is ported from FlutterSample with only the package renamed (`ApiFailure extends Failure`, `ApiHttpError`, `convertFromErrorCode` / `message()`, one Dio, `AppGoRouter` singleton with its helpers, `AppController`, `'key'.tr(context)` and `en_US.json`), plus the decided additions (`StatefulShellRoute`, typed `AppNavigator`, `ResultHolder`, `RouteExitListener`, `AppLayout`, `AppDependencies`, `lib/page/`).
4. Error enum → i18n key only in the converter's `message()`; Controllers return `ActionResult(isSuccess, errorKey)`, not `bool`, because the message depends on why it failed.
5. Route builders pass a `create` function; the Page calls it once in `initState` (builders re-run), and factories are plain top-level functions.
6. Kept from eval fixes: `RouteExitListener`, top-level paths for root flows, close falls back to the parent when nothing can be popped, `ResultHolder` (explicitly approved), "getters lag intents". PageData / PageResultData move to the feature's `domain/model/`.
7. Names follow FlutterSample: `XxxFetchEvent` under an abstract base, `XxxPageResultData`, `_entities.dart`. Mocks may delay (tests use fakes), DTO fields are non-null with `?? ''`.
8. Removed the InheritedWidget scope and the ShellRoute drill-down: it fetched across layers, against "dependencies come through constructors". The Page builds its own narrow `Navigator`; `/x` and `/x/:id` are sibling routes sharing one page key; the URL follows the selection.
9. Coordination (select, refresh merging results, init/dispose of module Controllers) lives in the Page Controller; the Page widget does only context work. A Page-started action (refresh) follows the same Loading → await → close → error dialog flow.

Still open: about 76 rules traced only to the assistant's suggestions were never reviewed one by one (many are gone after the rulebook was slimmed); whether to push the upgraded app back to the FlutterSample repo. The audit files themselves were not kept.

## rubric change — 2026-12-08 (reference app and slim rulebook, no new run)

The standard is now a compiling reference app (FlutterSample upgraded) plus a slim rulebook whose rules link to it. The rule IDs changed, so the rubric was rewritten; iteration-1 to 6 scores are not comparable with what follows.
- Fixture: rebuilt as the reference app's shell, ported the way `/flutter-bootstrap` now says (package `news_app`, tabs News and Setting, a placeholder `NewsPage`, `AppDependencies()` with no repositories, `'key'.tr(context)` with `en_US.json` / `zh_TW.json`, Loading / confirm / error dialogs, `ActionResult`, `ResultHolder`, `RouteExitListener`). The old shell's ShellRoute-era files and its android/ios folders are gone (cases run `flutter test` only). analyze clean, 1 test, checker 8 pass / 2 n/a.
- Case: only the i18n line changed (`'key'.tr(context)`, `en_US.json`). The screens and the contract are the same.
- Acceptance: boots `AppWidget` from `main.dart`; the fake builds failures with `ApiFailure.defaultFailure`; the raw-key check matches snake_case keys and `<key> not found`. The 「已儲存」 notice may be a dialog (the reference uses `AppConfirmDialog`), so A7, A8, A14 and A15 close it before leaving. A15 now expects the Loading dialog to block back (R-FLOW-1), not a View `PopScope`.
- Rubric: 9 script checks for the 10 (script) rules, A1–A15, and 10 judge checks (J-LAYOUT, J-MODULES, J-CTRL, J-BLOC, J-PAGE, J-LISTDETAIL, J-FLOW, J-RESULT, J-ERRORS, J-TESTS). Each judge check names the reference file to read beside the case code. 34 checks.

Validation:
- A solution ported from the reference app's sample feature (news renames, 「已儲存」 as an `AppConfirmDialog` that stays, 完成 in the AppBar) passes analyze, its own 61 tests, the checker 10/10, and A1–A15. It was kept out of the repo.
- That run found two acceptance bugs, now fixed. First, the shell starts in its first supported locale and ignores the device locale, so every zh_TW test had run in English; `boot` now calls `AppController.instance.setLocale(locale)`. Second, `find.byType(ButtonStyleButton)` matches nothing because the class is abstract, so the saved-notice dialog was never closed; it is now `find.bySubtype<ButtonStyleButton>()`.
- Mutants: a hard-coded 「載入失敗」 fails A12; removing the Loading dialog from the save fails A14 and A15.

## iteration-7 — 2026-12-08

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 34/34 (first run on the new rubric; iteration-6's 36/36 is not comparable)

| case | pass | failed checks |
| --- | --- | --- |
| news | 34/34 | — |

notes: first run with the reference app. The agent's code is the reference with renames: diffs against `sample_page.dart`, `app_navigator.dart`, `sample_edit_view.dart` and `sample_list_controller.dart` show only the case's differences (contract names, a fixed 「載入失敗」 heading, no refresh/counter buttons). 63 of the agent's own tests pass; checker 10/10 on its first run.

Choices the reference does not show:
- 「已儲存」 is a SnackBar in a `ScaffoldMessenger` local to the edit Page (through a `GlobalKey`), because a dialog would cover 完成. FlutterSample's default is a success dialog; decision 9 lets the Page choose.
- 完成 closes with `holder.value ?? unchanged()`; the reference's close always builds a new result.
- A write that sends the whole DTO maps entity → DTO in the UseCase; the reference only sends `id` + `title`.

Gaps the agent reported:
- No reference for "save and stay" feedback that does not block (SnackBar vs dialog).
- R-CTRL-5 shows the converter's message; a spec that wants a fixed failure heading has no rule for adding one above `errorKey`.
- The fixture's `bootApp` (takes `deps`, returns void) differs from the reference's (builds the fake, returns it).
- The reference fake's `detailCalls` also counts the editor's own fetch, which matters for "no reload" assertions.
- The prompt's 「都要等儲存結束才有作用」 can read as "blocked" or "queued"; the agent chose blocked, per R-FLOW-1 / R-NAV-6, which is what A14/A15 accept.
- flutter-page says to copy SamplePage's layout "as is", but its AppBar has sample-only actions.

Decision (user, 2026-12-08): how a Page reports a save it stays on (a dialog, a SnackBar) is the Page's choice. R-FLOW-1 now says so; the SnackBar in iteration-7 is fine.

## new case — 2026-12-08 (news-filter, no run yet)

The news case is nearly the reference's sample feature, so iteration-7's 34/34 mostly shows that agents copy. `news-filter` asks for what the reference does not show: two modules whose data flows both ways (the filter bar's conditions → the list's query; the list's result count → the filter bar), a query kept in state for retry, a slow older response that must not replace a newer one, and a Page that arranges the same two modules as a Row (wide) or a Column (narrow). The user chose this case over pagination and form validation, and chose not to put the filter in the URL.
- Same fixture as `news`. Acceptance tests now live per case (`acceptance/news/`, `acceptance/news-filter/`); `run_acceptance.sh` picks the folder from the `case-<id>` directory name.
- Acceptance A1–A10; rubric 27 checks (the 9 script checks, A1–A10, 8 judge checks). J-RESP and J-BLOC record two places the rulebook does not cover yet: R-RESP-2 only speaks of layouts with different modules, and no rule says how a list drops a stale response.

Validation:
- A reference-style solution passes analyze, its own 42 tests, the checker 10/10, and A1–A10. It was kept out of the repo. Its shapes: the Page Controller awaits `list.load(query)` and then copies `list.resultCount` into the filter bar; the list BLoC keeps the query in state and ignores a response whose query is no longer current, like the reference detail BLoC.
- Mutants: no stale-response check fails A9; searching with the typed keyword fails A4 and A8; clear not emptying the field fails A5; a count after failure fails A7; a hard-coded 搜尋 fails A10; re-querying on resize fails A1, A4, A8 and A9; retry with a different query fails A7.
- The solution needed things the reference does not show: sync intents that return the new query (R-CTRL-4 says `void`, R-CTRL-7 forbids reading it back), a leaf text field that follows an outside change (清除篩選), a query value class, a Page Controller without a BLoC. These are candidates for the rulebook after the first run.
- A1 now uses a 400×1200 narrow size and counts built items even when off screen, so a tall filter bar does not fail it; A10 sets `Locale('en', 'US')` explicitly.

## iteration-8 — 2026-12-08

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent
total: 27/27 (first run of news-filter)

| case | pass | failed checks |
| --- | --- | --- |
| news-filter | 27/27 | — |

notes: the first case the reference does not show passed on the first try. The agent extended the reference's shapes rather than inventing others: the Page Controller turns filter outputs into `await list.load(...)` and then copies `list.resultCount` into the filter bar (no listener, no module importing the other); late responses are dropped with a `requestId` in the list's state, the reference detail BLoC's idea with a counter. 50 of the agent's own tests pass; checker 10/10 on its first run.

It differed from the validation solution in one place: retry goes through the Page (the list View reports `onRetry` and the Page Controller queries again), because the criteria live at Page level; the validation solution kept retry inside the list module. Both pass A7.

Gaps the agent reported (rulebook candidates):
1. R-RESP-2 covers only layouts that place different modules; a Page that arranges the same modules as Row or Column has no rule.
2. R-CTRL-3 treats retry as the module's own intent; when retry needs Page-owned input, the View reports it as an output.
3. No reference for a leaf text field whose text is changed from outside (clear/reset); it synced in `didUpdateWidget`.
4. Nothing says a Page Controller may read a module's state after awaiting its `load()`; it is correct only because R-BLOC-3 completes `onDone` before emitting.
5. No rule for "the newest query wins"; comparing criteria fails for A → B → A, so it used a request counter.

Decision (user, 2026-12-08): when retrying needs input the Page owns, the retry button is the list View's output (`onRetry`) and the Page Controller repeats the query, as iteration-8 did. Rulebook updates from iteration-8's gaps:
- R-CTRL-3: that retry rule.
- R-CTRL-7: after awaiting an intent's `Future`, the Page Controller may read the module's state (the handler completes `onDone` and emits in the same step).
- R-RESP-2: a Page may also branch to arrange the same modules differently (side by side vs stacked).
- flutter-module and flutter-page say the same; flutter-page no longer says to copy SamplePage "as is" (its AppBar actions are sample-only).
Reference example added (user, 2026-12-08): a `sample_search` module above SamplePage's list. The Page Controller's `applySearch` / `clearSearch` query the list; the list BLoC keeps the applied keyword and a request counter, emits only the newest result, and keeps retry inside the module (the opposite case to news-filter, where the Page owns the query). The search field follows an outside Clear in `didUpdateWidget`. 82 reference tests pass; removing the field's sync fails a View and a Page test. R-LOCAL-3, R-BLOC-3, R-CTRL-3 and R-CTRL-7 link or qualify accordingly. news-filter now tests less that the reference does not show; a new case will be needed to keep measuring generalisation.

## 2026-12-09 — service layer checked against a real project

The reference's `lib/service/` was compared with the Dio layer of a real project the user works on. They match: one shared Dio with `post` / `get` / `execute`, `ApiFailure`, a 2xx response as success, a non-2xx response's `code` converted into the API's error enum by its converter, and the HTTP error converter. Remote repositories call `ApiService().post` with a path and a body in the same way.

Decision (user, 2026-12-09): the reference does not copy that project's auth header, because future projects will authenticate differently. The placeholder `X-Auth: need check with user` interceptor was removed from the reference and the eval shell; the auth header is added in `ApiService` once a project's sign-in is decided. Not copied either: logging the auth value on every request, a non-null `ApiResult.code` with a default of the wrong type, and a second, non-Dio API client. 82 reference tests pass; checker 10/10.

## 2026-12-09 — first real pilot: Friends page

A general-purpose agent built a Friends landing page and its empty state (from a real product design, on mock data shaped like a real backend's APIs) in a new app, `friends_pilot`, running bootstrap and the whole chain with one commit per step. Result: analyze clean, 40 tests, checker 9/9 (+1 n/a). It reported 14 places where the skills were unclear or wrong; the user reviewed the code and decided the open ones.

Decisions (user, 2026-12-09):
1. A confirm dialog before a write is the View's job: confirm → Loading → await → close → error dialog or output (R-FLOW-1, R-VIEW-4).
2. `loadStatus` means only how loading the data went. A failed write on one item leaves it alone and the list on screen; only a failed fetch sets `failed` (R-BLOC-3, R-STATE-2). SampleEdit's save follows it too.
3. A write whose API returns no data returns `Either<…, void>` with `Either.right(null)` (R-UC-1, R-REPO-1).
4. One API serving several actions is one UseCase taking an action enum; the Controller keeps one method per action (R-UC-1). An enum only sent to the server has `code` and no `fromStr` (R-UC-2).
5. What belongs to a module is what works together as one piece (a list may own its search field); every way to another screen is an output, and the Page navigates (§6 Splitting).
6. Login state lives in `AppController`. The route builder reads `AppController.instance.userId` and passes it into the Page factory; the module Controller takes it in its constructor and puts it into each event. Nothing below the Router reads AppController for it, so everything can be tested by passing a value (R-PAGE-3, R-PAGE-4, R-COMP-3, R-CTRL-6).
7. The reference gains a tab root Page with one module, no PageData and no result.

Reference: a new Invites tab (`sample_invite`) shows 1–7 together: its own error enum and converter, a request-only enum, a void write UseCase, a list module with Accept (no confirm) and Decline (confirm), local removal on success, and the Router passing `userId`. SampleEdit's save no longer touches `loadStatus`. A shell smoke test (`test/app/app_test.dart`) now exists, so a freshly bootstrapped app has a test to run. 110 reference tests pass; checker 10/10.

Skills: the repository fake and the reshaped `boot_app` moved from `/flutter-usecase` to `/flutter-repository` step 5, so registering a repository no longer breaks the build; bootstrap may reword sample-naming comments in files it otherwise keeps unchanged, and ports the shell smoke test; page, module, bloc, usecase and repository skills point at the Invites example. The eval shell's `AppController` carries `userId` too.

Open: R-UC-2's `fromStr` throws on an unknown server value; inside a BLoC handler that leaves `onDone` uncompleted and the screen spinning. Kept as is (the user's FlutterSample style) pending a decision. The design's theme (green, avatars) was not ported; the pilot uses Material defaults.

## 2026-12-10 — pilot, next round: a code to share and a code to read

The pilot built a flow on its landing tab: a full-screen modal, over the TabBar, that shows the user's own code (a new one each time) and switches to a reader for someone else's; a code that resolves goes back to the tab, which decides what follows. It also fixed the keyboard under a bottom sheet and a form that bounced on iOS. Each place the skills had no answer was settled in the pilot first, then folded back here.

Gaps, and where each was settled:
1. A Page that shows one of two modules at a time had no rule. The Page Controller holds both, a Page BLoC holds `mode`, each switch button is a module output, the close X is the Page's; when the flow wants a module refreshed as it shows again, the switch method calls the module's input method (R-PAGE-6).
2. A modal over the TabBar: a root route with `MaterialPage(fullscreenDialog: true)`, its own `AppNavigator` open/close, a typed result through the `ResultHolder`, `closed` as one of its results, and no iOS swipe back (R-NAV-4).
3. Who acts on a child Page's result: the caller, per result: confirm (`AppAwaitConfirmDialog`), its own module's existing write, the shared notice, reload; another shell (the bottom sheet); or nothing (R-FLOW-2, R-FLOW-3).
4. A business operation that needs two APIs (whose code it is, then their invite). The first write-back wrote a limit into the rules: a UseCase calls one API, and two APIs means two UseCases chained in the BLoC. The user removed the limit: neither layer has one. A UseCase is the business layer and calls as many APIs as its business operation needs; a BLoC uses as many UseCases as its behaviour needs, combining them when the behaviour combines several business operations. Resolving a code is one business operation, so here it is one UseCase calling both APIs (R-UC-1, R-ERR-1).
5. A check the app makes itself (the code read is the user's own) that ends the flow like a server error: a value in the service area's error enum that no server code maps to, raised by the UseCase between the two calls, travelling the normal error path (R-ERR-3).
6. Input that arrives again and again (a scanner reads the same code many times a second). State holds the resolve status, the result and the last rejected input; the BLoC ignores input while resolving, after resolving, and for the input that just failed; the Controller returns `null` for ignored input, and the View reads the result from state after the await. Which input to skip and for how long is the flow's decision, so the rule keeps only where the filter lives (R-BLOC-5, R-CTRL-7). The flow the user chose, in the pilot and the reference: a code that is itself bad (unknown, expired, the user's own) is skipped until another code fails; one that failed for another reason (a lost connection) is taken again after 3 seconds, a BLoC timer cancelled in `close()`.
7. A platform plugin widget that owns its own platform controller (the camera scanner): one leaf, its callback calling a Controller method that the tests drive, its own denied UI allowed, the plugin's channels stubbed once in `flutter_test_config.dart`. An explicit exception to R-CTRL-8, when no intent drives that controller (R-CTRL-8, §12).
8. The user's tag beside the user id: app-shell state, an `AppController` getter, read only by route builders; a mock run starts with a fixed tag from `AppDependencies` (R-COMP-1; R-PAGE-3 and R-COMP-3 already covered the rest).
9. Opening a bottom sheet while the keyboard is up: `show` unfocuses first; the sheet test checks the keyboard is hidden before the sheet rises and stays hidden after it closes (R-SHEET-2).
10. A form that fits still bounced on iOS: a module's `ListView` that should not scroll when its content fits sets `physics: const ScrollPhysics()`, with iOS View tests for both cases (R-VIEW-8).

Reference: the Invites tab gains a code button. `page/sample_invite_code/` is the modal (1, 2) with two modules, `sample_invite_my_code` and `sample_invite_code_reader` (4–6); the reader is a camera (`mobile_scanner`) in one leaf, stubbed as denied for every test, and the user's code is drawn as a QR code (`qr_flutter`) (7). `SampleInvitePage` acts on the result: a pending invite is confirmed and accepted through the list module, an accepted one opens its sample in the Sample Edit sheet, `closed` does nothing (3). The app shell carries `userTag` (8); `SampleEditSheet.show` unfocuses (9); SampleEdit's form uses `ScrollPhysics` (10). 210 reference tests pass (151 before); checker 10/10. No checker rule added: the unfocus and physics lines are cheap to grep but belong to judge rules whose wording covers when they apply.

Skills: page, module, bloc, usecase, repository and code-review skills and their docs pages point at the new examples. The eval fixture shell was not given `userTag`: no eval case needs it yet.

Review of the write-back, settled with the user: rules hold core architecture (who owns what, where it lives), not flow design. Whether to stop the camera after a code resolves, toast or dialog for a scan error, and how a failed code is retried are flow decisions per product; the reference shows one choice in code, and no rule prescribes it. The same review found the pilot's confirm dialogs still looked like the reference app's, not the Figma design: the skills said "copy the reference" and only bootstrap mentioned the design, for the palette. Settled: the skills say how to build, the design says what is built. ARCHITECTURE.md and `/flutter-architecture` say so; `/flutter-module`, `/flutter-page` and `/flutter-bootstrap` build layout, text and the look of shared widgets from the design, keeping the reference look only where the design shows nothing, and saying so; `/flutter-code-review` gains a design step whose mismatches carry no rule ID.

Design, settled with the user: the skills say how to build, the design says what is built, so every skill builds a screen's look from the design and lists what the design does not show. The pilot then showed a second gap: a design note said a confirmed write closes the dialog and shows a full-screen Loading, while one drawn frame kept the dialog open with a spinner on its button. The pilot had followed the note on one screen and the frame on another. The frame was a discarded variant, which only the user knew, so the skills now list such a conflict and ask instead of choosing (ARCHITECTURE.md's opening, flutter-architecture, module, page and code-review). No rule changed: R-FLOW-1 already lets the design choose between the two confirm shapes.

## iteration-9 — 2026-12-11

model: claude-opus-5-5 · harness: claude-code (desktop), general-purpose subagent per case, in parallel
total: 88/88

| case | pass | failed checks |
| --- | --- | --- |
| news | 34/34 | — |
| news-filter | 27/27 | — |
| writer-invite | 27/27 | — (first run) |

notes: the first run after the friends pilot's three rounds. The fixture shell gained the shared widgets the reference shell now has (`AppNotice`, `BottomActionBar`, `AppAwaitConfirmDialog`) and `common_close`, so an agent no longer has to add them. The two old cases still pass every check.

New case `writer-invite`, chosen with the user to cover what the pilot added: a confirmed remove, a code look-up that is one UseCase over two APIs, an error the app raises itself (already a writer), a design the screens follow, and a design that contradicts itself (its note says a confirmed write closes the dialog and shows a full-screen Loading; the remove dialog's frame keeps it open with a spinner). Its acceptance tests accept either shape. They were validated on the agent's own result rather than a separate solution: five mutants of it, each caught by the test meant for it.

The writer-invite agent built one look-up UseCase with the already-a-writer Left, restyled the shared confirm dialog once to the design, built the frame's shape, marked it provisional and put the conflict in its report as a question.

Gaps the agents reported:
1. "Ask, do not choose" has no fallback when nobody can be asked (here, an unattended run that must pass its tests); the agent built one shape, marked it provisional and reported it.
2. A failed search keeps the previous result on screen (R-BLOC-3 says a failure emits only its status); the agent cleared the old card.
3. After a write in one module, whether a sibling module on the same Page reloads or is patched locally is not stated; the agent reloaded the list after 加入.
4. No reference Page saves, stays, and leaves through its own Done (news); the agent combined the edit Page and the sheet.
5. A fixed failure heading (載入失敗) with the converter's reason (R-CTRL-5, R-I18N-3) is still not shown anywhere (news, news-filter; first reported in iteration-7).
6. R-VIEW-8 does not say which lists must not scroll while they fit.
7. A Page Controller that awaits a module's query may be disposed before it returns (news-filter added a `_disposed` flag).
8. `AlertDialog` does not centre its title with `TextAlign.center` alone.

Decisions on iteration-9's gaps (user, 2026-12-11):
- 1: when nobody can be asked, build one version, mark it provisional in a comment, and put the question in the hand-off (ARCHITECTURE.md's opening, flutter-architecture, module, page, code-review, docs).
- 2, 3: flow decisions; no rule.
- 4: no new example Page. What follows a save is the design's choice at the time, so the rule states the one shape every choice shares: holder first, then the choice; a later Done closes with `holder.value ?? declared back value` (R-NAV-5, flutter-page).
- 5: the reference list shows a fixed heading key above the converter's reason; R-CTRL-5 says so. 210 reference tests pass.
- 6: which lists must not scroll is known only from the design; R-VIEW-8 unchanged.
- 7: left until an example needs it.
- 8: a Flutter detail, not architecture; not added.
