---
name: flutter-bloc
description: Create a Flutter BLoC with Completer contract and plain state. Use when adding feature BLoC/events/state, LoadStatus-driven UI state, or unit-testing BLoC handlers.
---

# Create Flutter BLoC

Add presentation state for one feature: **plain state** + **Completer contract** for awaitable work. Constructor-inject UseCases.

## Reference

* Sample: [presentation/bloc/](https://github.com/OtisLin123/FlutterSample/tree/main/lib/feature/sample/presentation/bloc)
* Path: `lib/feature/<name>/presentation/bloc/`
* **Plain state:** one concrete class + `LoadStatus` (`lib/app/domain/core/load_status.dart`); no Equatable / `props`; no Loading/Success subclass tree
* **Completer contract:** async events carry `Completer<Either<DomainError, void>> onDone`; complete `right`/`left` in the handler

## Steps

### 1. Events (`xxx_event.dart`)
Intent-shaped events. Async ones the Controller awaits use:

```dart
final Completer<Either<DomainError, void>> onDone;
```

Sync local events (e.g. counter +/-) omit Completer.

**Done when:** every async event exposes `onDone`; file analyzes.

### 2. State (`xxx_state.dart`)
Single class: fields + `copyWith()`; `toJson`/`fromJson` when the project serializes state (match sample). Prefer `LoadStatus` for load lifecycle.

**Done when:** plain state analyzes with required copy/serialization.

### 3. BLoC (`xxx_bloc.dart`)
Constructor-inject UseCases. `on<Event>` handlers. Async path: emit in-progress → UseCase → **Either branches** (`isLeft` / `isRight`) → complete `onDone` → emit succeed/failed.

**Done when:** success and failure both update state and complete `onDone`.

### 4. Tests
`test/feature/<name>/presentation/bloc/xxx_bloc_test.dart`

Fake at the repository (or UseCase) **seam**. Cover success (right + `LoadStatus.succeed`) and failure (left + `LoadStatus.failed`) by awaiting Completers. Plain `test()` is enough; `bloc_test` optional.

**Done when:** `flutter test` passes for these tests.
