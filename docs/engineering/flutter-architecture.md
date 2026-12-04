Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-architecture
```

```bash
npx skills update flutter-architecture
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-architecture)

## What it does

`flutter-architecture` is the **rulebook**: one `ARCHITECTURE.md` with every Flutter architecture rule numbered (`R-VIEW-1`, `R-NAV-7`, …) and marked as checkable by script or by judgement. It writes no code. It is the single source of truth that the other flutter skills follow, that code review cites, and that eval grading scores against, so a rule changes in exactly one place. It ships `scripts/check_rules.py`, which checks every script-checkable rule on a project and prints pass or fail with file and line evidence.

## When to reach for it

Type `/flutter-architecture`, or the agent reaches for it when deciding where a Flutter file or piece of state belongs, or when another flutter skill needs the rules.

## Where it fits

**Reference** underneath the whole Flutter chain: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Its navigation rules were verified by a prototype before being written down. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
