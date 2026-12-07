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
