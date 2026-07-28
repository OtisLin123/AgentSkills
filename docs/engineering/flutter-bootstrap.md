Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-bootstrap
```

```bash
npx skills update flutter-bootstrap
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-bootstrap)

## What it does

`flutter-bootstrap` scaffolds a Flutter **shell** from [FlutterSample](https://github.com/OtisLin123/FlutterSample): app, service, router composition root, splash. It is run-once (or rare retrofit), then **handoff** to the feature vertical.

## When to reach for it

Type `/flutter-bootstrap`, or the agent reaches for it on greenfield Flutter, bare `flutter create`, or a project missing `lib/app|service|router`. For one feature in an existing shell, use the feature chain instead.

## Where it fits

**Run-once setup** before [flutter-repository](https://aihero.dev/skills-flutter-repository) → usecase → bloc → [flutter-create-page](https://aihero.dev/skills-flutter-create-page). Map: [ask-matt](https://aihero.dev/skills-ask-matt).
