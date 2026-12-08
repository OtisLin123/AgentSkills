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
