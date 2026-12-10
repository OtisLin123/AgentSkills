---
name: flutter-code-review
description: Review Flutter diffs against the flutter-architecture rulebook (rule IDs) and its security rules, run analyze and tests, and report violations with file paths. Use when reviewing a Flutter PR or commit, running pre-merge Flutter checks, or verifying that Flutter changes follow the architecture.
---

# Flutter Code Review

A gate on the changed files: every applicable rule in the rulebook either holds or is reported. This skill owns no checklist of its own. The rules live in `/flutter-architecture` (`ARCHITECTURE.md`), and this skill cites them by ID.

## Steps

### 1. Scope

Get the diff (base commit, branch, or PR the user names, otherwise the working tree against `main`). List the changed Dart files and classify each by role from its path, using the "Where to look" table (ARCHITECTURE.md section 1): View, Controller, leaf widget, BLoC/event/state, UseCase/entity, repository, Page, Page Controller, page factory, Sheet, sheet factory, PageData/PageResultData/sheet result, router/AppNavigator, `app_dependencies`, test. Open the reference file for each role: judge rules are checked against it.

**Done when:** every changed file has a role.

### 2. Script-checkable rules

Rules marked **(script)** are decided from paths, imports, and source text. Run the rulebook's checker on the project root:

```bash
python3 <flutter-architecture skill dir>/scripts/check_rules.py <project-root>
```

It prints `PASS` / `FAIL` / `N/A` for every (script) rule, with `file:line` evidence for each failure. Keep the failures that touch changed files (pre-existing ones go in a separate "already there" note). A failure that is a false positive is dismissed with a one-line reason, never silently.

**Done when:** each applicable (script) rule is marked pass or fail, with the checker's evidence.

### 3. Judge rules

Read the changed code against each applicable **(judge)** rule's wording and examples. Pay particular attention to:

* module scope, using the one-sentence test (R-MOD-1)
* coordination in the Page Controller, the Page widget doing only context work, lifecycle (R-PAGE-1, R-PAGE-2, R-PAGE-4, R-PAGE-5)
* write flows: Loading → await → close → error dialog or output callback; the holder written first; success notices only through `AppNotice.show`, no `ScaffoldMessenger`/`SnackBar` elsewhere, and `aboveBottomActionBar: true` when the module has a `BottomActionBar` (R-FLOW-1, R-FLOW-2); buttons pinned to the bottom only in `BottomActionBar` (R-VIEW-7)
* reading a Controller getter right after its intent (R-CTRL-7)
* list and detail, selection in the URL, results on every way of leaving, nothing blocking back (R-RESP-3, R-NAV-3, R-NAV-5, R-NAV-6)
* a bottom sheet is its own shell in `lib/sheet/`, not a routed Page; the module has no "in a sheet" check; `show` returns the result as its Future's value on every way of closing; the route builder binds its `create`; the Page opens it directly (R-SHEET-1 – R-SHEET-3); closing Loading closes dialogs only (`RawDialogRoute`)
* after a child Page or sheet reports a change, the Page reloads the affected modules from the server, with no local patch and no Loading or error dialog; a reload keeps the data on screen (R-FLOW-3, R-VIEW-6)
* what stays on screen vs what happens once (R-BLOC-4)
* error enums become keys only through the converter (R-I18N-3, R-ERR-1)
* colours come from the theme or `ColorStyle`, never a `Color` literal in a widget (R-THEME-1)

**Done when:** each applicable (judge) rule is marked pass or fail, with a one-line reason.

### 4. Security

If the diff touches auth, config, or storage, apply R-SEC-1 – R-SEC-3.

**Done when:** the security rules are checked, or marked N/A.

### 5. Run

Run `flutter analyze` and `flutter test` (or add `--run-flutter` to the checker in step 2). Check the required tests exist against the table in ARCHITECTURE.md section 12 (R-TEST-1), and that doubles are fakes, not the app's mock (R-TEST-2).

**Done when:** both commands' results are recorded.

### 6. Report

List failures first, each as: `rule ID — file:line — what is wrong — the fix`. Then give a one-line summary per role, and the analyze/test outcome. If the code is right but the rulebook is silent or wrong, say so separately as a rulebook gap, and suggest the rule to add to `ARCHITECTURE.md`.

**Done when:** every failure has a rule ID and a location.
