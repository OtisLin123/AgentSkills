---
name: flutter-bloc
description: Create a Flutter BLoC (events with the Completer contract, plain final state, handlers) and its tests per the flutter-architecture rulebook — for a module or for a Page that holds state. Use when adding BLoC/events/state, LoadStatus-driven state, or unit-testing BLoC handlers.
---

# Create Flutter BLoC

State for one module, or for a Page that owns shared state: **plain state** + the **Completer contract** for async work. UseCases are constructor-injected.

Run `/flutter-architecture` first. This skill implements its section 7 (BLoC, events, state).

```
lib/feature/<feature>/presentation/<module>/bloc/   # module BLoC
lib/page/<page>/bloc/                               # Page BLoC (shared state such as selectedId)
  <name>_bloc.dart, <name>_event.dart, <name>_state.dart
test/<same path>/<name>_bloc_test.dart
```

## Steps

### 1. Events (`<name>_event.dart`)

Name events after intents. **Every event whose handler awaits** carries the Completer, whether or not anyone awaits it (R-BLOC-1):

```dart
final Completer<Either<XxxApiError, void>> onDone;
```

The success side is `void`; data never travels through the Completer (R-BLOC-2). Sync events (toggle, counter ±) carry no Completer.

**Done when:** every async event has `onDone` and the file analyzes.

### 2. State (`<name>_state.dart`)

One concrete class with `copyWith`: no subclass tree, no Equatable, no `props` (R-STATE-1). All fields `final` (R-STATE-2). Add `LoadStatus` only when there is async loading (R-STATE-3). A nullable field that must be clearable gets a clearing `copyWith` (for example a `String? Function()?` parameter) (R-STATE-4). Derived flags are getters (R-STATE-5).

**Done when:** state analyzes with `copyWith`.

### 3. BLoC (`<name>_bloc.dart`)

The constructor takes UseCases only (R-LAYER-2) plus an optional initial state, so View tests can seed it. Async handler order (R-BLOC-3):

emit `inProgress` → call UseCase → `isLeft` / `isRight` → complete `onDone` → emit `succeed` (with data) or `failed`.

Things the screen keeps showing go in state. One-off effects (navigation, dialog, snackbar) are left to whoever awaits `onDone` (R-BLOC-4).

**Done when:** success and failure both update state and complete `onDone`.

### 4. Tests

Use a fake at the UseCase or repository seam (reuse `test/repository/fake_<name>_repository.dart` from `/flutter-usecase`). Await the Completers:

* success → `onDone` is Right and state is `succeed` with data
* failure → `onDone` is Left and state is `failed`

Plain `test()` is enough; `bloc_test` is optional.

**Done when:** `flutter test` passes for this file.

Next: `/flutter-module` builds the View and Controller on top of a module BLoC; `/flutter-page` uses a Page BLoC.
