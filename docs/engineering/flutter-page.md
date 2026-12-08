Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-page
```

```bash
npx skills update flutter-page
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-page)

## What it does

`flutter-page` builds a routed **Page**: it places modules in a layout and does only what needs a `BuildContext` (layout, navigation, dialogs, lifecycle). Coordination, turning one module's output into another module's input, lives in the Page's Controller. The Page owns every Controller's lifecycle through a factory called once, so switching between wide and narrow layouts never loses state. It also covers list and detail that keeps the TabBar and native swipe-back with the selection in the URL, typed `AppNavigator` destinations, and results that survive a system back. It copies the closest Page in the reference app.

## When to reach for it

Type `/flutter-page`, or the agent reaches for it when adding a screen or route, combining list and detail across layouts, or opening a page that returns a result. Build the modules first with [flutter-module](https://aihero.dev/skills-flutter-module).

## Where it fits

**Chain step** at the top of a feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
