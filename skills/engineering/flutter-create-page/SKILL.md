---
name: flutter-create-page
description: Create a Flutter Page and PageController where intent goes through the Controller. Use when adding a screen, wiring UI to a BLoC, or returning a page result on pop. Requires an app shell — /flutter-bootstrap if missing.
---

# Create Flutter Page

Presentation surface: **PageData** + **PageController** + **Page**. Controller owns **intent**; View rebuilds via `BlocBuilder(bloc: controller.bloc)`.

Shell + GoRouter **composition root** must exist (`/flutter-bootstrap` if not).

## Reference

* [sample_page.dart](https://github.com/OtisLin123/FlutterSample/blob/main/lib/feature/sample/presentation/sample_page.dart)
* [sample_page_controller.dart](https://github.com/OtisLin123/FlutterSample/blob/main/lib/feature/sample/presentation/sample_page_controller.dart)
* Pop-result demo: [sample_counter](https://github.com/OtisLin123/FlutterSample/tree/main/lib/feature/sample_counter)

```
lib/feature/<name>/
  domain/model/xxx_page_data.dart
  presentation/
    xxx_page.dart
    xxx_page_controller.dart
    bloc/
    widget/          # optional
```

Prefer `package:<app>/...` imports when the project already does.

## Steps

### 1. PageData (`domain/model/xxx_page_data.dart`)
Route/`extra` payload: plain class; `fromJson` / `toJson` / `copyWith` when passed through the router.

**Done when:** route builder can build PageData from `state.extra`.

### 2. PageController (`xxx_page_controller.dart`)
Constructor-inject BLoC; expose `bloc` for `BlocBuilder`. `init` / `dispose` as needed; `dispose` closes an owned bloc.

* **Awaitable intent:** return `Future`; create Completer; `bloc.add` with **Completer contract** `onDone`; await and map to a View result.
* **Sync local intent** (counter +/-): `void` + `bloc.add` only.

**Done when:** View has no `bloc.add`; awaitable paths return `Future`.

### 3. Page (`xxx_page.dart`)
Constructor-inject Controller (+ PageData). Gestures call Controller only. Rebuild with:

`BlocBuilder<XxxBloc, XxxState>(bloc: _controller.bloc, ...)`

Typed BLoC/State in the View is expected. Split heavy UI under `widget/`.

Wire at the **composition root**: route builder constructs Bloc → Controller → Page (and PageData from `extra`).

**Done when:** intents via Controller; rebuilds via `BlocBuilder` + `controller.bloc`; route entry exists.

### 4. Page result (when pop returns data)
Result model + typed `pop` / `push<Result>` as in `sample_counter`.

**Done when:** previous route can `await` a typed result (or this step skipped).
