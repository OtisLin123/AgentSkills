---
name: flutter-usecase
description: Create a Flutter UseCase that maps repository DTOs to domain entities via Either branches, with its Left/Right tests and the shared repository fake, by copying the flutter-architecture reference app. Use when adding one business operation or a DTO-to-entity mapping for a feature.
---

# Create Flutter UseCase

One operation: call a repository **seam**, map DTO → entity, return `Either<ApiFailure<XxxApiError>, Entity>`.

Run `/flutter-architecture` first (section 11: UseCase; section 4: R-XF). Copy [get_sample_usecase.dart](../flutter-architecture/reference/lib/feature/sample/domain/usecase/get_sample_usecase.dart) and its [test](../flutter-architecture/reference/test/feature/sample/domain/usecase/get_sample_usecase_test.dart).

## Steps

### 1. Place it

The feature is the domain concept (`news`), not the screen. Entities, enums and UseCases go in that feature's `domain/`, shared by all its modules. If the UseCase needs another feature's entity or UseCase, apply R-XF yourself.

**Done when:** the path is decided and no feature-to-feature import is needed.

### 2. Entity and enums

The entity is `domain/entities/<name>_entities.dart` ([sample_entities.dart](../flutter-architecture/reference/lib/feature/sample/domain/entities/sample_entities.dart)). Wire strings that are categories become an enhanced enum with `code` and `fromStr` ([some_type_enum.dart](../flutter-architecture/reference/lib/feature/sample/domain/enum/some_type_enum.dart), R-UC-2).

**Done when:** no raw category string is left in the entity.

### 3. UseCase

The constructor takes repository **interfaces** only. `call(...)` awaits the repository; Left passes the `ApiFailure` through unchanged (R-ERR-1); Right binds the value, null-checks it, and maps DTO → entity. A UseCase that calls two APIs is the only one that merges their errors into one.

**Done when:** both branches compile without `!` or `.fold()`.

### 4. Tests and the fake

If the repository has no fake yet, write `test/repository/fake_<name>_repository.dart` like [fake_sample_repository.dart](../flutter-architecture/reference/test/repository/fake_sample_repository.dart): it implements the interface, returns Left when an error field is set, counts calls, and can hold a call in flight with a `Completer`. BLoC, View and Page tests reuse it (R-TEST-2). If `test/helpers/boot_app.dart` still takes `deps` (a fresh shell has no fake to build), change it to the reference's [boot_app.dart](../flutter-architecture/reference/test/helpers/boot_app.dart): it builds this fake, boots the app on it, and returns it so Page tests can set errors and read call counts. Cover Right (the mapping, field by field) and Left (the same `ApiFailure` comes back).

**Done when:** `flutter test` passes for this file.
