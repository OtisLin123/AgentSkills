Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-repository
```

```bash
npx skills update flutter-repository
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-repository)

## What it does

`flutter-repository` adds a data **seam**: DTO, interface, mock, remote. Callers see `Either`; local vs remote is a swapped implementation at the composition root.

## When to reach for it

Type `/flutter-repository`, or the agent reaches for it when adding an API/data source or test mock. Needs `lib/service` ([flutter-bootstrap](https://aihero.dev/skills-flutter-bootstrap) if missing). Next: [flutter-usecase](https://aihero.dev/skills-flutter-usecase).

## Where it fits

**Chain step** at the bottom of a feature vertical. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
