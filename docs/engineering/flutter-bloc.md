Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-bloc
```

```bash
npx skills update flutter-bloc
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-bloc)

## What it does

`flutter-bloc` adds feature state with **plain state** (one class + `LoadStatus`) and a **Completer contract** so Controllers can await async work. No Equatable hierarchy of Loading/Success states.

## When to reach for it

Type `/flutter-bloc`, or the agent reaches for it when adding BLoC events/handlers or LoadStatus-driven UI state. Pair with [flutter-create-page](https://aihero.dev/skills-flutter-create-page) for the View and [flutter-usecase](https://aihero.dev/skills-flutter-usecase) for domain ops.

## Where it fits

**Chain step** in the Flutter feature vertical. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
