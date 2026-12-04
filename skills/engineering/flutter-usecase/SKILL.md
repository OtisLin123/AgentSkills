---
name: flutter-usecase
description: Create a Flutter UseCase that maps repository DTOs to domain entities via Either branches, with its Left/Right tests, per the flutter-architecture rulebook. Use when adding one business operation or a DTO-to-entity mapping for a feature.
---

# Create Flutter UseCase

One operation: call a repository **seam**, map DTO → entity, and return `Either<ApiFailure<XxxApiError>, Entity>`.

Run `/flutter-architecture` first. This skill implements its section 9 (UseCase, Either) and section 3 (imports, including the cross-feature procedure R-XF).

```
lib/feature/<feature>/domain/            # or lib/domain/<concept>/ once shared (R-XF)
  usecase/<name>_usecase.dart
  entities/<name>_entities.dart
  enum/<name>_enum.dart                  # when wire strings are categories
test/feature/<feature>/domain/usecase/<name>_usecase_test.dart
```

## Steps

### 1. Place it

The feature is the domain concept (`news`), not the screen. Entities and UseCases go in that feature's `domain/`, shared by all its modules. If the UseCase needs another feature's entity or UseCase, apply R-XF yourself: first try the feature's own entity, then move the shared piece to `lib/domain/<concept>/`.

**Done when:** the path is decided and no feature-to-feature import is needed.

### 2. Entity and enums

The entity goes under `domain/entities/`. Wire strings that are categories go through an enhanced enum with `.code` and `fromStr` that fails closed on unknown values (R-UC-2).

**Done when:** no raw string routing remains for those fields.

### 3. UseCase

The constructor injects repository **interfaces** only (R-LAYER-3). `call(...)` awaits the repository and then:

* Left → `Either.left(result.left ?? const ApiFailure(httpError: HttpApiError.unknown, error: XxxApiError.unknown))`, **unchanged**. No error translation (R-UC-3).
* Right → bind the value and null-check it (no `!`). A null value is a malformed response: return `Either.left(const ApiFailure(httpError: HttpApiError.parse, error: XxxApiError.unknown))`. Otherwise map DTO → entity.

**Done when:** both paths compile without `!` or `.fold()`.

### 4. Tests

Write a **fake** of the repository interface (`FakeXxxRepository implements IXxxRepository`) at `test/repository/fake_<name>_repository.dart`, so BLoC, View, and Page tests can reuse it. It can be told to return Left or Right, and counts its calls. Never use the app's mock repository, which only returns Right (R-TEST-2). Cover:

* Right → the entity mapping is correct field by field (enums included).
* Left → the same `ApiFailure` comes back.

**Done when:** `flutter test` passes for this file.
