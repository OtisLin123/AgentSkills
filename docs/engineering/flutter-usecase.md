Quickstart:

```bash
npx skills add mattpocock/skills --skill=flutter-usecase
```

```bash
npx skills update flutter-usecase
```

[Source](https://github.com/mattpocock/skills/tree/main/skills/engineering/flutter-usecase)

## What it does

`flutter-usecase` adds one domain operation: repository **seam** in, entities out via **Either branches**. Presentation never sees DTOs or concrete repositories.

## When to reach for it

Type `/flutter-usecase`, or the agent reaches for it when defining a business transaction or DTO→entity mapping. Neighbours: [flutter-repository](https://aihero.dev/skills-flutter-repository), [flutter-bloc](https://aihero.dev/skills-flutter-bloc).

## Where it fits

**Chain step** mid-feature. Map: [ask-matt](https://aihero.dev/skills-ask-matt).
