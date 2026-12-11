Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-bloc
```

```bash
npx skills update flutter-bloc
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-bloc)

## What it does

`flutter-bloc` adds state with **plain state** (one class, `final` fields, `LoadStatus` only when there is async loading) and the **Completer contract**: every async event carries `onDone`, so a Controller can await the outcome while data stays in state. The same skill serves a module's BLoC and a Page's BLoC; it copies the closest BLoC in the reference app. A BLoC uses as many UseCases as its behaviour needs, combining them when the behaviour combines several business operations. Input that can arrive again and again (a scanned code) is filtered in the BLoC: state says which input to take, and input it does not take changes nothing.

## When to reach for it

Type `/flutter-bloc`, or the agent reaches for it when adding BLoC events, handlers, or state. Next: [flutter-module](https://aihero.dev/skills-flutter-module) for a module BLoC, or [flutter-page](https://aihero.dev/skills-flutter-page) for a Page BLoC.

## Where it fits

**Chain step**: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
