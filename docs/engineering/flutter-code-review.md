Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-code-review
```

```bash
npx skills update flutter-code-review
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-code-review)

## What it does

`flutter-code-review` gates Flutter diffs on FlutterSample **architecture** (intent, plain state, Completer contract, composition root) and **security**. Flat checklist; fail on applicable violations.

## When to reach for it

Type `/flutter-code-review`, or the agent reaches for it before merge on Flutter layering work. Prefer over generic [code-review](https://aihero.dev/skills-code-review) for these conventions.

## Where it fits

**Reach-for-it-anytime gate** after a feature vertical. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
