---
name: flutter-code-review
description: Review Flutter diffs against the flutter-architecture rulebook (rule IDs) and its security rules, run analyze and tests, and report violations with file paths. Use when reviewing a Flutter PR or commit, running pre-merge Flutter checks, or verifying that Flutter changes follow the architecture.
---

# Flutter Code Review

A gate on the changed files: every applicable rule in the rulebook either holds or is reported. This skill owns no checklist of its own. The rules live in `/flutter-architecture` (`ARCHITECTURE.md`), and this skill cites them by ID.

## Steps

### 1. Scope

Get the diff (base commit, branch, or PR the user names, otherwise the working tree against `main`). List the changed Dart files and classify each by role from its path (ARCHITECTURE.md section 2): View, Controller, leaf widget, BLoC/event/state, UseCase/entity, repository, Page, page factory, router/AppNavigator, `app_dependencies`, test.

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
* Page coordination and lifecycle (R-PAGE-1 – R-PAGE-7), including exits that could drop work in flight
* reading a Controller getter right after its intent (R-CTRL-9)
* navigation shape and result handling (R-NAV-1 – R-NAV-10)
* persistent display vs one-off effects (R-BLOC-4)
* display text only in widgets; state carries enums (R-I18N-3)

**Done when:** each applicable (judge) rule is marked pass or fail, with a one-line reason.

### 4. Security

If the diff touches auth, config, or storage, apply R-SEC-1 – R-SEC-3.

**Done when:** the security rules are checked, or marked N/A.

### 5. Run

Run `flutter analyze` and `flutter test` (or add `--run-flutter` to the checker in step 2). The checker's R-TEST-1 / R-TEST-3 lines show whether the required tests exist (section 10).

**Done when:** both commands' results are recorded.

### 6. Report

List failures first, each as: `rule ID — file:line — what is wrong — the fix`. Then give a one-line summary per role, and the analyze/test outcome. If the code is right but the rulebook is silent or wrong, say so separately as a rulebook gap, and suggest the rule to add to `ARCHITECTURE.md`.

**Done when:** every failure has a rule ID and a location.
