---
name: flutter-repository
description: Create a Flutter repository seam (DTO, interface, mock, remote, error enum and converter) per the flutter-architecture rulebook. Use when adding an API or data source, a mock for offline/demo runs, or a domain API error converter. Requires lib/service — /flutter-bootstrap if missing.
---

# Create Flutter Repository

The data **seam**: DTO + `I…Repository` + mock + remote. Everything above it sees only `Either<ApiFailure<XxxApiError>, Dto>`.

Run `/flutter-architecture` first. This skill implements its section 9 (Repository, Errors, Either) and section 3 (imports). Needs `ApiService` / `ApiFailure` (`/flutter-bootstrap` if missing).

```
lib/repository/                          # global, organised by API/data source (R-REPO-1)
  domain/model/<name>_dto.dart
  i_<name>_repository.dart
  <name>_mock_repository.dart
  <name>_repository.dart
lib/service/domain/enum/<name>_api_error.dart                  # R-ERR-1
lib/service/domain/usecase/<name>_api_error_convert_usecase.dart
```

## Steps

### 1. DTO (`domain/model/<name>_dto.dart`)

Map JSON fields to members, with `fromJson`, `toJson`, and `copyWith`. Optional payload fields are nullable.

**Done when:** the DTO matches the API payload shape.

### 2. Error enum and converter

One enum per file, `<Name>ApiError`, holding the codes this API can return, plus `unknown`. The converter implements the shell's `IApiErrorConvertUsecase<<Name>ApiError>` (`convert(ApiErrorPayload payload)`) and maps codes to the enum, falling back to `unknown`. Skip this step for a purely local source.

**Done when:** the enum and converter exist (or the step is N/A).

### 3. Interface (`i_<name>_repository.dart`)

Abstract operations returning `Either<ApiFailure<<Name>ApiError>, Dto>` (R-REPO-2). A list operation returns a list of DTOs; a single-item operation returns one.

**Done when:** the interface analyzes.

### 4. Mock (`<name>_mock_repository.dart`)

Implements the interface and returns `Either.right` sample data (`Either.left` with `notFound` for an unknown id). No `Timer`/`Future.delayed`: a pending timer fails widget tests that boot the app with mock dependencies. It exists for `USE_MOCK` runs, not for tests: tests use configurable fakes (R-TEST-2), written by `/flutter-usecase`.

**Done when:** the mock satisfies the interface offline.

### 5. Remote (`<name>_repository.dart`)

Calls `ApiService` with the converter. Constructing `ApiService` and the converter inside the remote is fine. Branch with `isLeft` / `isRight`, never `.fold()`, and never `!` (R-EITHER-1, R-EITHER-2). Mock and remote are separate classes with no mode flag (R-REPO-3).

**Done when:** the remote returns an Either of DTO or failure.

### 6. Register

In `lib/app/app_dependencies.dart`, expose the repository as its **interface** and choose mock or remote from `USE_MOCK`. This is the only file that imports either implementation (R-DEP-2, R-COMP-1).

**Done when:** no other file imports `<name>_repository.dart` or `<name>_mock_repository.dart`.
