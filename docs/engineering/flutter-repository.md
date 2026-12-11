Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-repository
```

```bash
npx skills update flutter-repository
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-repository)

## What it does

`flutter-repository` adds a data **seam**: DTO, interface, mock, remote, plus the service area's error enum and converter (one per service area, shared by its endpoints, plus any error the app raises itself, which no server code maps to), and the fake every later test uses. Everything above it sees only `Either`. It copies the reference app's sample API file for file. Mock vs remote is chosen once in `app_dependencies`, never with a flag on the remote.

## When to reach for it

Type `/flutter-repository`, or the agent reaches for it when adding an API or data source. Needs `lib/service` ([flutter-bootstrap](https://aihero.dev/skills-flutter-bootstrap) if missing). Next: [flutter-usecase](https://aihero.dev/skills-flutter-usecase).

## Where it fits

**Chain step** at the bottom of a feature: [flutter-repository](https://aihero.dev/skills-flutter-repository) → [flutter-usecase](https://aihero.dev/skills-flutter-usecase) → [flutter-bloc](https://aihero.dev/skills-flutter-bloc) → [flutter-module](https://aihero.dev/skills-flutter-module) → [flutter-page](https://aihero.dev/skills-flutter-page) → [flutter-code-review](https://aihero.dev/skills-flutter-code-review). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
