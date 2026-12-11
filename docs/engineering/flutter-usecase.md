Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-usecase
```

```bash
npx skills update flutter-usecase
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-usecase)

## What it does

`flutter-usecase` adds one domain operation: repository **seam** in, entities out, via **Either branches**. A business operation that needs several APIs is still one UseCase, which calls them in order. It passes API errors through untranslated, and it writes Left/Right tests against the repository's fake, never the app's mock. The shape is copied from the reference app's UseCase.

## When to reach for it

Type `/flutter-usecase`, or the agent reaches for it when defining a business operation or a DTO → entity mapping. Neighbours: [flutter-repository](https://aihero.dev/skills-flutter-repository) below, [flutter-bloc](https://aihero.dev/skills-flutter-bloc) above.

## Where it fits

**Chain step** mid-feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
