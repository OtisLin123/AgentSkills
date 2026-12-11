---
name: flutter-bloc
description: Create a Flutter BLoC (events with the Completer contract, plain final state, handlers) and its tests by copying the flutter-architecture reference app — for a module or for a Page that holds state. Use when adding BLoC/events/state, LoadStatus-driven state, or unit-testing BLoC handlers.
---

# Create Flutter BLoC

State for one module, or for a Page that holds state shared by its modules: **plain state** + the **Completer contract** for async work.

Run `/flutter-architecture` first (section 8). Copy the closest reference BLoC:

| Writing | Copy |
|---|---|
| Loads data, with a query a newer one can overtake | [sample_list/bloc/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_list/bloc/) (request counter) |
| Loads by id, reloads, clears | [sample_detail/bloc/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_detail/bloc/) |
| A loaded list with per-item writes (no `loadStatus` change) | [sample_invite_list/bloc/](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_list/bloc/) |
| Holds form input and saves | [sample_edit/bloc/](../flutter-architecture/reference/lib/feature/sample/presentation/sample_edit/bloc/) |
| Makes a new value each time it shows, the newest request winning | [sample_invite_my_code/bloc/](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_my_code/bloc/) |
| Resolves input that can arrive again and again (a camera reading codes) | [sample_invite_code_reader/bloc/](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/bloc/) |
| Only sync events | [sample_counter/bloc/](../flutter-architecture/reference/lib/feature/sample_counter/presentation/sample_counter/bloc/) |
| A Page's shared state | [page/sample/bloc/](../flutter-architecture/reference/lib/page/sample/bloc/) |
| Which of a Page's two modules shows | [page/sample_invite_code/bloc/](../flutter-architecture/reference/lib/page/sample_invite_code/bloc/) |

Module BLoCs live in `lib/feature/<f>/presentation/<module>/bloc/`, Page BLoCs in `lib/page/<page>/bloc/`.

## Steps

### 1. Events

`<Module><Verb>Event` classes under an abstract `<Module>Event`. Every event whose handler awaits carries `Completer<Either<XxxApiError, void>> onDone`, whether or not anyone awaits it; sync events carry none. Data never travels through the Completer (R-BLOC-1, R-BLOC-2). One event may serve several intents (init, retry and reload all add `FetchEvent`).

**Done when:** every async event has `onDone`.

### 2. State

One class with `copyWith` and `final` fields; a clearable nullable field takes `T? Function()?` in `copyWith`. `LoadStatus` only when it loads asynchronously, and it means only how loading went. An error that stays on screen is kept as the enum, never as text (R-STATE-1, R-STATE-2).

**Done when:** state analyzes.

### 3. BLoC

The constructor takes UseCases only, as many as the module's behaviour needs, plus an optional initial state so View tests can seed it. A handler whose behaviour combines several business operations calls their UseCases in turn; one business operation that needs several APIs is one UseCase (R-UC-1). Async handler order for a load: emit `inProgress` → call the UseCase → `isLeft` / `isRight` → complete `onDone` → emit `succeed` / `failed` (R-BLOC-3). A reload keeps the data it has: `inProgress` does not clear it, so the View keeps showing it (R-VIEW-6). A write (a save, accepting one item) leaves `loadStatus` alone: complete `onDone`, and on success emit the changed data; on failure emit nothing. What stays on screen goes in state; dialogs, snackbars and navigation are left to whoever awaits `onDone` (R-BLOC-4).

Input that can arrive again and again (a camera reads the code in view many times a second) keeps its own resolve status, the result and what it rejected in state; `accepts(input)` on state decides, and input it does not take completes `onDone` at once, changing nothing (R-BLOC-5). Which input to skip and for how long is the flow's decision; a timer the BLoC starts for it is cancelled in `close()`. Copy [sample_invite_code_reader_bloc.dart](../flutter-architecture/reference/lib/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_bloc.dart).

**Done when:** success and failure both update state and complete `onDone`.

### 4. Tests

Copy [sample_list_bloc_test.dart](../flutter-architecture/reference/test/feature/sample/presentation/sample_list/bloc/sample_list_bloc_test.dart): build the BLoC on the shared repository fake, await the Completer, and assert both `onDone` and state for success and failure. For repeated input, also assert that ignored input makes no call ([sample_invite_code_reader_bloc_test.dart](../flutter-architecture/reference/test/feature/sample_invite/presentation/sample_invite_code_reader/bloc/sample_invite_code_reader_bloc_test.dart)).

**Done when:** `flutter test` passes for this file.

Next: `/flutter-module` builds the View and Controller on a module BLoC; `/flutter-page` uses a Page BLoC.
