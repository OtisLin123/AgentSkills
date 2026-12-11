Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-module
```

```bash
npx skills update flutter-module
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-module)

## What it does

`flutter-module` builds a **module**: a `StatelessWidget` View plus its Controller on top of a BLoC, with View tests. A module does one independently operable job and never knows where it is placed. Intents come in through Controller methods, outputs leave through View callbacks, and it never navigates. What the View shows (layout, text, colours, the look of its buttons and dialogs) is built from the project's design; the reference module supplies only the structure, and anything the design does not draw is listed for the designer. Where the design's notes and frames disagree, it asks before building that part, or, when nobody can be asked in time, builds one marked provisional and passes the question on. Every label it shows comes from the string tables through `'key'.tr(context)`, never a literal. A save shows a Loading dialog, awaits, then reports out, exactly as the reference app's edit module does. That is what lets the same list module sit alone on a phone and beside a detail module on a tablet, and the same form module fill a full-screen Page or a bottom sheet. A platform plugin's widget that runs its own platform controller (a camera scanner) is the one thing a module keeps outside its Controller: alone in one leaf, reporting to a Controller method, which is what the tests drive.

## When to reach for it

Type `/flutter-module`, or the agent reaches for it when adding a list, detail panel, filter bar, or form inside a feature. To put modules on a route and wire them together, use [flutter-page](https://aihero.dev/skills-flutter-page).

## Where it fits

**Chain step** between [flutter-bloc](https://aihero.dev/skills-flutter-bloc) and [flutter-page](https://aihero.dev/skills-flutter-page): [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
