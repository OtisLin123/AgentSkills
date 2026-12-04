---
name: flutter-architecture
description: The architecture standard for Flutter apps built with the flutter-* skills — folder layout, import rules, the Module (View + Controller + BLoC) and Page contracts, responsive composition, navigation, composition root, error flow, and required tests, each as a numbered rule. Use when building, reviewing, or grading Flutter code in this style, when deciding where a Flutter file or piece of state belongs, or when another flutter-* skill needs the rules.
---

# Flutter Architecture

[ARCHITECTURE.md](ARCHITECTURE.md) is the single source of truth. It overrides FlutterSample and anything a `flutter-*` skill says from memory.

## Use

1. Read the sections the task touches. The rule IDs (`R-VIEW-1`, `R-NAV-2`, …) are what code review and eval grading cite, so cite them back when explaining a choice.
2. Glossary terms (Feature, Module, View, Controller, Page, Page factory, Leaf widget, …) are exact. Do not swap in "screen", "component", or "page controller" loosely.
3. Navigation rules were verified by a prototype (section 11). If code you write cannot satisfy one, say so instead of quietly working around it.
4. When a feature needs another feature's code, follow the cross-feature procedure (R-XF). Decide it yourself; don't ask.
5. When a case isn't covered, pick the reading closest to the stated principles (persistent display → state; one-off effects → Completer; coordination → Page; local state → leaf widgets only) and flag the gap so the document can be extended.
6. To check code against every **(script)** rule at once, run [scripts/check_rules.py](scripts/check_rules.py) `<project-root>`. It prints `PASS` / `FAIL` / `N/A` per rule with `file:line` evidence. `/flutter-code-review` and eval grading use the same script, so a rule's check changes in one place. When you change a (script) rule in `ARCHITECTURE.md`, update its check there too.
