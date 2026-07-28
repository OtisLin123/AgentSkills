Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-create-page
```

```bash
npx skills update flutter-create-page
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-create-page)

## What it does

`flutter-create-page` builds PageData, PageController, and Page. **Intent** goes through the Controller; rebuild uses `BlocBuilder(bloc: controller.bloc)`. The route builder is the **composition root**.

## When to reach for it

Type `/flutter-create-page`, or the agent reaches for it when adding a screen or wiring UI to a BLoC. Needs a shell ([flutter-bootstrap](https://aihero.dev/skills-flutter-bootstrap) if missing).

## Where it fits

**Chain step** at the top of a feature vertical. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
