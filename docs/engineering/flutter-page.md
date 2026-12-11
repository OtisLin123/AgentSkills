Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-page
```

```bash
npx skills update flutter-page
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-page)

## What it does

`flutter-page` builds a routed **Page**: it places modules in a layout and does only what needs a `BuildContext` (layout, navigation, dialogs, lifecycle). Coordination, turning one module's output into another module's input, lives in the Page's Controller. The Page owns every Controller's lifecycle through a factory called once, so switching between wide and narrow layouts never loses state. Its AppBar, arrangement and dialogs look as the project's design draws them; the reference Page supplies only the structure; where the design's notes and frames disagree, it asks. It also covers list and detail that keeps the TabBar and native swipe-back with the selection in the URL, typed `AppNavigator` destinations, and results that survive a system back. A child Page only reports what happened; the **caller** decides what follows each result (a confirm and a write through its own module, another shell, or nothing). A Page that shows two modules one at a time keeps which one in a Page BLoC, and a modal over the TabBar is a full-screen route whose close X returns `closed`. It copies the closest Page in the reference app.

A bottom sheet is a separate **shell**, not a Page: it hosts the same module a Page would, owns its Controller while open, and returns whether anything changed as the value of the Future that opened it, however it is closed. It has no route, and closes the keyboard before it rises; the Page opens it directly, like a dialog, and when it reports a change the Page **reloads** the affected modules from the server instead of patching rows locally.

## When to reach for it

Type `/flutter-page`, or the agent reaches for it when adding a screen or route, combining list and detail across layouts, opening a page that returns a result, or showing a module in a bottom sheet. Build the modules first with [flutter-module](https://aihero.dev/skills-flutter-module).

## Where it fits

**Chain step** at the top of a feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
