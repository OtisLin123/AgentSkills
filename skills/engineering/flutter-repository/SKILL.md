---
name: flutter-repository
description: Create a Flutter repository seam (DTO, interface, mock, remote). Use when adding an API or data source, a mock for tests/offline, or a domain API error converter. Requires lib/service — /flutter-bootstrap if missing.
---

# Create Flutter Repository

Data **seam**: DTO + `I…Repository` + mock + remote. Domain sees `Either<ApiFailure<T>, Dto>` only.

Needs `ApiService` / `ApiFailure` (`/flutter-bootstrap` if missing).

## Reference

* Sample: [lib/repository/](https://github.com/OtisLin123/FlutterSample/tree/main/lib/repository)
* Naming: `*_dto.dart`, `i_*_repository.dart`
* Local vs remote: **swap implementations** at the composition root — separate classes, not a mode flag on remote

```
lib/repository/
  domain/model/xxx_dto.dart
  i_xxx_repository.dart
  xxx_mock_repository.dart
  xxx_repository.dart
```

## Steps

### 1. DTO (`domain/model/xxx_dto.dart`)
JSON fields → members; `fromJson` / `toJson` / `copyWith`.

**Done when:** DTO maps the API payload shape.

### 2. Interface (`i_xxx_repository.dart`)
Abstract ops returning `Either<ApiFailure<T>, YourDto>` (`T` = domain error enum).

**Done when:** interface analyzes with Either returns.

### 3. Mock (`xxx_mock_repository.dart`)
Implements interface; `Either.right` mock data (optional delay).

**Done when:** mock satisfies the interface offline.

### 4. Error converter (when remote uses `ApiService`)
`xxx_api_error_convert_usecase.dart` implementing `IApiErrorConvertUsecase<T>` (codes → `T`, `message`, `unknownError`).

**Done when:** converter exists for that error domain (or N/A for pure local).

### 5. Remote (`xxx_repository.dart`)
Call `ApiService` with the converter. Constructing `ApiService` / converter **inside** remote is fine (implementation detail). Unpack with **Either branches** (`isLeft` / `isRight`); map to DTO or `ApiFailure`.

**Done when:** remote returns Either of DTO or failure; mock remains a separate type.
