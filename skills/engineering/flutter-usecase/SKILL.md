---
name: flutter-usecase
description: Create a Flutter UseCase that maps repository DTOs to domain entities via Either branches, with its Left/Right tests, by copying the flutter-architecture reference app. Use when adding one business operation or a DTO-to-entity mapping for a feature.
---

# Create Flutter UseCase

One operation: call a repository **seam**, map DTO → entity, return `Either<ApiFailure<XxxApiError>, Entity>`.

Run `/flutter-architecture` first (section 11: UseCase; section 4: R-XF). Copy [get_sample_usecase.dart](../flutter-architecture/reference/lib/feature/sample/domain/usecase/get_sample_usecase.dart) and its [test](../flutter-architecture/reference/test/feature/sample/domain/usecase/get_sample_usecase_test.dart).

## Steps

### 1. Place it

The feature is the domain concept (`news`), not the screen. Entities, enums and UseCases go in that feature's `domain/`, shared by all its modules. If the UseCase needs another feature's entity or UseCase, apply R-XF yourself.

**Done when:** the path is decided and no feature-to-feature import is needed.

### 2. Entity and enums

The entity is `domain/entities/<name>_entities.dart` ([sample_entities.dart](../flutter-architecture/reference/lib/feature/sample/domain/entities/sample_entities.dart)). Wire strings that are categories become an enhanced enum with `code`, an `unknown` value, and a `fromStr` that returns `unknown` for a value it does not know instead of throwing; test that case ([some_type_enum.dart](../flutter-architecture/reference/lib/feature/sample/domain/enum/some_type_enum.dart), R-UC-2). An enum that is only sent (an action type) has `code` only ([sample_invite_manage_type.dart](../flutter-architecture/reference/lib/feature/sample_invite/domain/enum/sample_invite_manage_type.dart)).

**Done when:** no raw category string is left in the entity.

### 3. UseCase

The constructor takes repository **interfaces** only. `call(...)` awaits the repository; Left passes the `ApiFailure` through unchanged (R-ERR-1); Right binds the value, null-checks it, and maps DTO → entity. A UseCase is one business operation: when it needs several APIs (the second takes the first one's answer), it calls them in order, stops on the first failure, makes the business checks between them, and returns one result; a check of its own that ends the operation like a server error (the code read is the user's own) returns an enum value no server code maps to (R-UC-1, R-ERR-3, [resolve_sample_invite_code_usecase.dart](../flutter-architecture/reference/lib/feature/sample_invite/domain/usecase/resolve_sample_invite_code_usecase.dart)). A UseCase that calls two APIs is the only one that merges their errors into one. A write with no data returns `Either<…, void>` with `Either.right(null)`; one API serving several actions is one UseCase taking an action enum ([manage_sample_invite_usecase.dart](../flutter-architecture/reference/lib/feature/sample_invite/domain/usecase/manage_sample_invite_usecase.dart), R-UC-1).

**Done when:** both branches compile without `!` or `.fold()`.

### 4. Tests

Use the repository's fake (`/flutter-repository` step 5 writes it; R-TEST-2). Cover Right (the mapping, field by field) and Left (the same `ApiFailure` comes back).

**Done when:** `flutter test` passes for this file.
