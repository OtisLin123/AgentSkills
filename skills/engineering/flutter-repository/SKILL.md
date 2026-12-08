---
name: flutter-repository
description: Create a Flutter repository seam (DTO, interface, mock, remote, error enum and converter) by copying the flutter-architecture reference app. Use when adding an API or data source, a mock for offline/demo runs, or an API error enum and its converter. Requires lib/service — /flutter-bootstrap if missing.
---

# Create Flutter Repository

The data **seam**: DTO + `I…Repository` + mock + remote, plus the API's error enum and converter. Everything above it sees only `Either<ApiFailure<XxxApiError>, Dto>`.

Run `/flutter-architecture` first (section 11: UseCase and repository, Errors). Copy the reference app's `sample` API: [repository/](../flutter-architecture/reference/lib/repository/), [sample_api_error.dart](../flutter-architecture/reference/lib/service/domain/enum/sample_api_error.dart), [sample_api_error_convert_usecase.dart](../flutter-architecture/reference/lib/service/domain/usecase/sample_api_error_convert_usecase.dart). Needs `ApiService` and `ApiFailure` (`/flutter-bootstrap` if missing).

## Steps

### 1. Error enum and converter

One enum per API, `<Name>ApiError`, with the codes this API returns plus `unknown`. The converter implements `IApiErrorConvertUsecase<<Name>ApiError>` and does both directions of error handling: `convertFromErrorCode` turns the server code into the enum (used by `ApiService`), and `message` turns the enum into an i18n key (used by Controllers, R-I18N-3). Add each key it returns to every `assets/i18n/*.json`. Skip this step for a purely local source.

**Done when:** the enum and converter exist, and every key `message` returns is in the string tables.

### 2. DTO (`lib/repository/domain/model/<name>_dto.dart`)

Map the payload with `fromJson`, `toJson` and `copyWith`, like [sample_dto.dart](../flutter-architecture/reference/lib/repository/domain/model/sample_dto.dart): fields are non-null, filled with `?? ''` (or the type's empty value) when the payload lacks them.

**Done when:** the DTO matches the API payload.

### 3. Interface, remote, mock

* `i_<name>_repository.dart`: one method per operation, returning `Future<Either<ApiFailure<<Name>ApiError>, Dto>>`.
* `<name>_repository.dart`: calls `ApiService` with the converter and branches with `isLeft` / `isRight`, never `.fold()` or `!` (R-EITHER-1).
* `<name>_mock_repository.dart`: returns sample data, `notFound` for an unknown id, with an optional delay for demo runs. Tests never use it: they use a fake (`/flutter-usecase` writes it, R-TEST-2).

**Done when:** all three analyze.

### 4. Register

Add the repository to [app_dependencies.dart](../flutter-architecture/reference/lib/app/app_dependencies.dart) as its **interface**, choosing mock or remote from `USE_MOCK`. It is the only file that imports either implementation (R-DEP-2, R-COMP-1).

**Done when:** `check_rules.py` passes R-DEP-2.
