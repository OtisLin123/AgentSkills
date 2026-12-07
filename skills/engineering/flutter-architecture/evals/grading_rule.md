# flutter-architecture grading

Script checks run the two helpers from the skill directory against `case-<id>/`:

- `python3 scripts/check_rules.py <case-dir>`: one line per (script) rule, with evidence.
- `evals/run_acceptance.sh <case-dir>`: copies `evals/acceptance/` into the case as `test/_acceptance/`, runs it, and prints one `PASS`/`FAIL` line per acceptance test (A1–A15).

A check that groups several rule IDs passes only when every listed rule is `PASS` or `N/A`.

## news

### S-LAYOUT
grader: script
pass: check_rules R-LAY-1, R-LAY-2 pass

### S-DEPS
grader: script
pass: check_rules R-DEP-1, R-DEP-2 pass

### S-LAYERS
grader: script
pass: check_rules R-LAYER-1, R-LAYER-2, R-LAYER-3 pass

### S-VIEW
grader: script
pass: check_rules R-VIEW-1 – R-VIEW-6 and R-LOCAL-1 pass

### S-CTRL
grader: script
pass: check_rules R-CTRL-1, R-CTRL-3, R-CTRL-8 pass

### S-BLOC
grader: script
pass: check_rules R-BLOC-1, R-BLOC-2, R-STATE-1, R-STATE-2 pass

### S-PAGE
grader: script
pass: check_rules R-PAGE-4, R-PAGE-5, R-RESP-1 pass

### S-NAV
grader: script
pass: check_rules R-NAV-5, R-NAV-6, R-NAV-9 pass

### S-DATA
grader: script
pass: check_rules R-UC-1, R-REPO-1, R-REPO-2, R-ERR-1, R-EITHER-1, R-EITHER-2, R-SEC-1 pass

### S-COMP
grader: script
pass: check_rules R-COMP-1 – R-COMP-4 pass

### S-TESTS
grader: script
pass: check_rules R-TEST-1, R-TEST-3 pass

### S-I18N
grader: script
pass: check_rules R-I18N-1, R-I18N-2 pass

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

### J-MODULES
grader: judge
pass: list and detail are separate modules, each passing the one-sentence test (R-MOD-1); they never reference each other (R-MOD-2)

### J-PAGE
grader: judge
pass: the News Page only composes and coordinates (R-PAGE-1, R-PAGE-2); `selectedId` lives in a Page BLoC (R-PAGE-3, R-NAV-2)

### J-SHELL
grader: judge
pass: `/news` and `/news/:id` are one ShellRoute Page that handles route-id changes in `didUpdateWidget` and reconciles wide → narrow in a post-frame callback, keeps the child Navigator mounted offstage in wide, and clears the detail on narrow back only after the detail route has left (`RouteExitListener`) (R-NAV-1, R-NAV-2, R-NAV-3b); child routes reach the Page's Controllers through its scope (R-COMP-5)

### J-RESULT
grader: judge
pass: the edit page returns a typed PageResult through `AppNavigator` with a `ResultHolder`, writes the holder when the result changes, has a declared back value, uses no `PopScope` to return a result, and its close method goes to the parent when there is nothing to pop (R-NAV-5, R-NAV-7, R-NAV-8); while a save is in flight the edit module disables Done and blocks back with `PopScope(canPop: !isSaving)`, the only `PopScope`, with no wait-only BLoC event (R-PAGE-7, R-NAV-8); any import of the edit Page from the News Page is its `model/` only (R-DEP-1); it is on the root navigator (R-NAV-4)

### J-EFFECTS
grader: judge
pass: load status and errors are state; save feedback and navigation come from awaiting Controller results (R-BLOC-4, R-CTRL-2); detail does no fetch in `init()` (R-CTRL-7)

### J-ERRORS
grader: judge
pass: UseCases pass `ApiFailure<NewsApiError>` through unchanged (R-UC-3); test doubles are fakes that can return Left, not the mock repository (R-TEST-2)

### J-I18N
grader: judge
pass: display text exists only in widgets; BLoC state, Controllers, UseCases and entities carry enums, which the View maps to keys (R-I18N-3); keys follow `<feature>.<module>.<meaning>` / `<page>.<meaning>` (section 12)
