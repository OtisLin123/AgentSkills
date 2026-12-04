Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-bootstrap
```

```bash
npx skills update flutter-bootstrap
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-bootstrap)

## What it does

`flutter-bootstrap` scaffolds the Flutter **shell** every later skill lands in: app, service, router (TabBar shell, `AppNavigator`, `ResultHolder`, `RouteExitListener`), `app_dependencies` for mock vs remote, the single `AppLayout` breakpoint, `en` and `zh_TW` string tables read through `context.tr`, and `lib/page` with a splash Page. It runs once, then hands off to the feature chain.

## When to reach for it

Type `/flutter-bootstrap`, or the agent reaches for it on a greenfield app, bare `flutter create` output, or a project missing `lib/app`, `lib/service`, `lib/router`, or `lib/page`. For one feature in an existing shell, use the feature chain instead.

## Where it fits

**Run-once setup** before [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Rules: [flutter-architecture](https://aihero.dev/skills-flutter-architecture). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
