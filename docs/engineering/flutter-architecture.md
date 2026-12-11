Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-architecture
```

```bash
npx skills update flutter-architecture
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-architecture)

## What it does

`flutter-architecture` is the **standard** the other flutter skills follow. It has two parts. `ARCHITECTURE.md` states the principles and why, each with a rule ID (`R-PAGE-2`, `R-FLOW-1`, …) that code review and eval grading cite. A **reference app** (FlutterSample upgraded to this architecture) compiles, passes its tests, and shows every detail the principles link to: file names, the save flow, list and detail on wide and narrow screens, returning results on every way of leaving. It writes no code itself. The standard and the reference app say **how** an app is built; the project's design (a Figma file, for example) says **what** it looks like and says. The reference app's look is a placeholder that every skill replaces with the design's. When the design's written notes and its drawn frames disagree, the skills list the conflict and ask rather than pick one; when nobody can be asked in time, they build one, mark it provisional, and pass the question on. It ships `scripts/check_rules.py`, which checks the few rules a script can decide (imports, context lookups, hard-coded text, missing translations, …) and prints pass or fail with file and line evidence; everything else is judged against the reference app.

## When to reach for it

Type `/flutter-architecture`, or the agent reaches for it when deciding where a Flutter file or piece of state belongs, or when another flutter skill needs the rules.

## Where it fits

**Reference** underneath the whole Flutter chain: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
