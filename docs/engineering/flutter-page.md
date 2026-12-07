Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-page
```

```bash
npx skills update flutter-page
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-page)

## What it does

`flutter-page` builds a routed **Page**: it composes modules into a layout and **coordinates** them, turning one module's output into another module's input. It owns every Controller's lifecycle through a factory called once, so switching between wide and narrow layouts never loses state. It also covers master-detail drill-down that keeps the TabBar and native swipe-back, typed `AppNavigator` destinations, and results that survive a system back. While a save is still running, the user can't leave the page, so the save is never lost.

## When to reach for it

Type `/flutter-page`, or the agent reaches for it when adding a screen or route, combining list and detail across layouts, or opening a page that returns a result. Build the modules first with [flutter-module](https://aihero.dev/skills-flutter-module).

## Where it fits

**Chain step** at the top of a feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
