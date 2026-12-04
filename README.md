# Agent Skills

Agent skills for real engineering work — not vibe coding.

Most of the engineering and productivity set is upstream. See:

**https://github.com/mattpocock/skills**

This repo adds **Flutter** skills on top, aligned with [FlutterSample](https://github.com/OtisLin123/FlutterSample).

## Flutter skills

All Flutter skills follow one rulebook: **[flutter-architecture](./skills/engineering/flutter-architecture/SKILL.md)** — numbered rules for layout, imports, modules, Pages, navigation, composition, and tests.

Shared language: **feature**, **module** (View + Controller + BLoC), **Page**, **coordination**, **page factory**, **Completer contract**, **plain state**, **AppNavigator**.

### Greenfield / no shell

1. **[flutter-bootstrap](./skills/engineering/flutter-bootstrap/SKILL.md)** — run-once app shell (app, service, router with TabBar shell and `AppNavigator`, `app_dependencies`, `AppLayout`, splash Page)

### Feature chain

1. **[flutter-repository](./skills/engineering/flutter-repository/SKILL.md)** — data seam (DTO, interface, mock, remote, error enum)
2. **[flutter-usecase](./skills/engineering/flutter-usecase/SKILL.md)** — one operation; DTO → entity; Either branches; Left/Right tests
3. **[flutter-bloc](./skills/engineering/flutter-bloc/SKILL.md)** — Completer contract + plain state, for a module or a Page
4. **[flutter-module](./skills/engineering/flutter-module/SKILL.md)** — View + Controller; intents in, callbacks out; View tests
5. **[flutter-page](./skills/engineering/flutter-page/SKILL.md)** — compose and coordinate modules; factory, lifecycle, wide/narrow, routes, results
6. **[flutter-code-review](./skills/engineering/flutter-code-review/SKILL.md)** — review a diff against the rulebook's rule IDs

Flow map (including Flutter): **[ask-matt](./skills/engineering/ask-matt/SKILL.md)**.
