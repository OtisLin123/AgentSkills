Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-code-review
```

```bash
npx skills update flutter-code-review
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-code-review)

## What it does

`flutter-code-review` gates a Flutter diff against [flutter-architecture](https://aihero.dev/skills-flutter-architecture). It classifies each changed file by role, checks every applicable rule by ID (script rules with the rulebook's `check_rules.py`, judge rules by reading), applies the security rules, compares each changed screen with the design when you give it one (a mismatch is reported as `design`, since the rulebook does not prescribe appearance; where the design's notes and frames disagree, it reports a question, not a failure), and runs analyze and tests. It owns no checklist of its own, so it cannot drift from the rulebook.

## When to reach for it

Type `/flutter-code-review`, or the agent reaches for it before merging Flutter work. Prefer it over generic [code-review](https://aihero.dev/skills-code-review) for this architecture.

## Where it fits

**Gate** at the end of a feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
