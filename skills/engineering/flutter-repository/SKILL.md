---
name: flutter-repository
description: Create a Flutter repository seam (DTO, interface, mock, remote, error enum and converter) and its test fake by copying the flutter-architecture reference app. Use when adding an API or data source, a mock for offline/demo runs, or an API error enum and its converter. Requires lib/service — /flutter-bootstrap if missing.
---

# Create Flutter Repository

The data **seam**: DTO + `I…Repository` + mock + remote, plus the API's error enum and converter. Everything above it sees only `Either<ApiFailure<XxxApiError>, Dto>`.

Run `/flutter-architecture` first (section 11: UseCase and repository, Errors). Copy the reference app's `sample` API: [repository/](../flutter-architecture/reference/lib/repository/), [sample_api_error.dart](../flutter-architecture/reference/lib/service/domain/enum/sample_api_error.dart), [sample_api_error_convert_usecase.dart](../flutter-architecture/reference/lib/service/domain/usecase/sample_api_error_convert_usecase.dart). Needs `ApiService` and `ApiFailure` (`/flutter-bootstrap` if missing).

## Steps

### 1. Error enum and converter

One enum per service area (all endpoints of one service, such as everything friend-related), `<Name>ApiError`, with the codes those endpoints return plus `unknown`; a new endpoint in an existing service area reuses its enum and only adds values and keys (R-ERR-2). The converter implements `IApiErrorConvertUsecase<<Name>ApiError>` and does both directions of error handling: `convertFromErrorCode` turns the server code into the enum (used by `ApiService`), and `message` turns the enum into an i18n key (used by Controllers, R-I18N-3). Add each key it returns to every `assets/i18n/*.json`. A check the app makes itself that ends a flow like a server error (the code read is the user's own) is a value with no server code: `convertFromErrorCode` never returns it, `message` gives it a key, like `ownCode` (R-ERR-3). Skip this step for a purely local source.

**Done when:** the enum and converter exist, and every key `message` returns is in the string tables.

### 2. DTO (`lib/repository/domain/model/<name>_dto.dart`)

Map the payload with `fromJson`, `toJson` and `copyWith`, like [sample_dto.dart](../flutter-architecture/reference/lib/repository/domain/model/sample_dto.dart): fields are non-null, filled with `?? ''` (or the type's empty value) when the payload lacks them.

**Done when:** the DTO matches the API payload.

### 3. Interface, remote, mock

* `i_<name>_repository.dart`: one method per operation, returning `Future<Either<ApiFailure<<Name>ApiError>, Dto>>` (a `List<Dto>`, or `void` for a write whose API returns no data).
* `<name>_repository.dart`: calls `ApiService` with the converter and branches with `isLeft` / `isRight`, never `.fold()` or `!` (R-EITHER-1).
* `<name>_mock_repository.dart`: returns sample data, `notFound` for an unknown id, with an optional delay for demo runs. Tests never use it: they use a fake (step 5, R-TEST-2).

**Done when:** all three analyze.

### 4. Register

Add the repository to [app_dependencies.dart](../flutter-architecture/reference/lib/app/app_dependencies.dart) as its **interface**, choosing mock or remote from `USE_MOCK`. It is the only file that imports either implementation (R-DEP-2, R-COMP-1).

**Done when:** `check_rules.py` passes R-DEP-2.

### 5. Fake and test boot

Registering makes `AppDependencies` require this repository, so the test helper that boots the app no longer compiles. Fix it in this step, not later:

* Write `test/repository/fake_<name>_repository.dart` like [fake_sample_repository.dart](../flutter-architecture/reference/test/repository/fake_sample_repository.dart): it implements the interface, returns Left when an error field is set, counts calls, and can hold a call in flight with a `Completer`. UseCase, BLoC, View and Page tests all reuse it (R-TEST-2).
* If `test/helpers/boot_app.dart` still takes `deps` (a fresh shell has no fake to build), change it to the reference's [boot_app.dart](../flutter-architecture/reference/test/helpers/boot_app.dart): it builds this fake, boots the app on it, and returns it so Page tests can set errors and read call counts. With a second repository, add its fake to the same helper.

**Done when:** `flutter analyze` is clean and `flutter test` passes.
