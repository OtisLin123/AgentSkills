---
name: flutter-code-review
description: Review Flutter diffs against FlutterSample architecture and security. Use when reviewing a Flutter PR/commit, pre-merge Flutter checks, or verifying Clean Architecture on Flutter changes.
---

# Flutter Code Review

Dual-axis gate on modified files: **architecture** (FlutterSample conventions) and **security**. Fail the audit on any unchecked rule that applies to the diff.

**Done when:** every applicable checkbox is verified; violations listed with file paths.

## 1. Intent & rebuild
* [ ] **Intent** via Controller methods only (no `context.read<Bloc>().add` / BlocProvider lookup as the action API)
* [ ] **Rebuild** via `BlocBuilder(..., bloc: controller.bloc)` — View may know BLoC/State types
* [ ] Awaitable work: Controller returns `Future` + **Completer contract** (`onDone` → `Either.right` / `left`)
* [ ] Sync local actions may be `void`

## 2. Plain state & data
* [ ] **Plain state:** one concrete class + `LoadStatus` at `lib/app/domain/core/load_status.dart`
* [ ] No Equatable / `props` on state
* [ ] Nullable `copyWith` can clear to null when the field needs it (not only `param ?? this.field`)
* [ ] Derived UI flags computed (getters / View), not stored as state fields
* [ ] **Either branches:** `isLeft` / `isRight` (not `.fold()`)

## 3. Null & DI
* [ ] Feature layers avoid `!` on nullables; after `isRight`, bind + null-check
* [ ] Feature seams constructor-injected: UseCase ← `I…Repository` ← BLoC ← PageController ← Page; **composition root** wires concrete repos
* [ ] Remote may own `ApiService` / converters internally; local/offline = other repository type
* [ ] App shell singletons OK; feature UseCases/BLoCs not resolved from a service locator inside feature classes

## 4. Paths
* [ ] `lib/feature/<name>/{domain,presentation}/`
* [ ] Entities: `domain/entities/`; UseCases: `domain/usecase/`
* [ ] Repositories: `lib/repository/` with `i_`, mock, remote, `*_dto.dart`

## 5. Security (when the diff touches auth/config/storage)
* [ ] No live secrets in source (placeholders in samples OK)
* [ ] Sensitive tokens use secure storage (or project equivalent), not plaintext prefs/SQLite
* [ ] Production config follows the repo’s existing env/flavor/`--dart-define` pattern
