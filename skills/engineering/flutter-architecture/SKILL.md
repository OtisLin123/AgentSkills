---
name: flutter-architecture
description: The architecture standard for Flutter apps built with the flutter-* skills — principles for folder layout, imports, the Module (View + Controller + BLoC), Page and bottom-sheet shell contracts, write flows, responsive composition, navigation and results, composition, error flow, and tests, each linked to a compiling reference app. Use when building, reviewing, or grading Flutter code in this style, when deciding where a Flutter file or piece of state belongs, or when another flutter-* skill needs the rules.
---

# Flutter Architecture

Two parts, used together:

- [ARCHITECTURE.md](ARCHITECTURE.md): the principles and why, with rule IDs (`R-PAGE-2`, `R-FLOW-1`, …).
- [reference/](reference/): a compiling app with passing tests that shows every detail: file names, signatures, flow order, tests.

For people: [OVERVIEW.md](OVERVIEW.md) explains in one page (in Chinese) what each flutter skill does, how they chain, and where the eval scores are.

## Use

1. Find what you are writing in section 1 of `ARCHITECTURE.md` ("Where to look") and open the reference file it names. Copy its shape: names, structure, order of calls. Read the rules of the section you are in.
2. Cite rule IDs when explaining a choice. Code review and eval grading cite them back.
3. Glossary terms are exact (Feature, Module, View, Controller, Page, Sheet, Shell, Page Controller, Page factory, ResultHolder, ActionResult, Leaf widget). Do not swap in "screen" or "component".
4. When a feature needs another feature's code, follow R-XF. Decide it yourself; don't ask.
5. The reference app shows structure, not appearance. Layout, text, colours and the look of every widget, shared dialogs and buttons included, come from the project's design (a Figma file, for example); where the design shows nothing, keep the reference look and say so. Where its written notes and its drawn frames disagree, do not pick one: list the conflict and ask. If nobody can be asked in time, build one, mark it provisional in a comment, and put the question in the hand-off.
6. When neither the rules nor the reference app cover a case, pick the reading closest to the principles (what stays on screen → state; what happens once → after an await; coordination → the Page Controller; dependencies → constructors; local state → leaf widgets) and say so, so the rulebook and the reference app can be extended together.
7. Run [scripts/check_rules.py](scripts/check_rules.py) `<project-root>` for the few **(script)** rules: imports, event adding outside Controllers, state listeners, context lookups, local state in Pages, Sheets and Views, hard-coded text and missing i18n keys, `fold` and `!`, secrets. Add `--run-flutter` to also run `flutter analyze` and `flutter test`. Every **(judge)** rule is checked by reading the code against the rule and the reference file.

## Changing the standard

Change the reference app and `ARCHITECTURE.md` in the same commit, and keep `flutter test` green in `reference/`. When a (script) rule changes, update its check in `check_rules.py` and run the script on `reference/`: it must pass.
