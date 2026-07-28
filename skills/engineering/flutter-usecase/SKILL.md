---
name: flutter-usecase
description: Create a Flutter UseCase that maps repository DTOs to domain entities via Either branches. Use when adding one business operation or DTO-to-entity mapping for a feature.
---

# Create Flutter UseCase

One atomic domain operation: call a repository **seam**, map DTO → entity, return `Either<ApiFailure<T>, Entities>`.

## Reference

* [get_sample_list_usecase.dart](https://github.com/OtisLin123/FlutterSample/blob/main/lib/feature/sample/domain/usecase/get_sample_list_usecase.dart)
* Entities: [domain/entities/](https://github.com/OtisLin123/FlutterSample/tree/main/lib/feature/sample/domain/entities)
* Enums: [domain/enum/](https://github.com/OtisLin123/FlutterSample/tree/main/lib/feature/sample/domain/enum)

```
lib/feature/<name>/domain/
  usecase/xxx_usecase.dart
  entities/xxx_entities.dart
  enum/                    # when wire values need codes
```

## Steps

### 1. UseCase + entity
`domain/usecase/xxx_usecase.dart` + entity under **`domain/entities/`**. Return `Either<ApiFailure<T>, YourEntities>`. Entities may serialize if state does.

**Done when:** call signature returns Either of entities; paths analyze.

### 2. Constructor DI
Inject the **repository interface** only. Concrete remote/mock stay at the composition root.

**Done when:** constructor depends only on abstractions.

### 3. Wire enums (when DTO strings are categories)
Enhanced enum with `.code` + `fromStr` (fail closed on unknown). Map wire values through the enum.

**Done when:** no raw string routing for those fields (or step N/A).

### 4. Either branches
After repository calls: `isLeft` / `isRight`. Left → `Either.left` (null-safe `defaultFailure` as in sample). Right → bind payload with null check, then DTO → entity.

**Done when:** success and failure paths covered without force-unwrap on Either sides.
