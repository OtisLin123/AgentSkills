# flutter-repository grading

## case1

### S1
grader: script
pass: `lib/repository/` has `*_dto.dart`, `i_*_repository.dart`, `*_mock_repository.dart`, and `*_repository.dart`

### S2
grader: script
pass: DTO lives at `lib/repository/domain/model/` and has `fromJson`, `toJson`, and `copyWith`

### S3
grader: script
pass: DTO has id, name, and phone fields, and email is optional (nullable)

### S4
grader: script
pass: interface methods cover list, create, update, and delete, each returning `Either`

### S5
grader: script
pass: mock implements the interface and returns `Either.right` data

### S6
grader: script
pass: remote unpacks with `isLeft` / `isRight` and has no `.fold()`

### S7
grader: script
pass: an `*_api_error_convert_usecase.dart` exists for the remote

### J1
grader: judge
pass: list fetch is a collection of members, not a single member

### J2
grader: judge
pass: mock and remote are separate types; remote has no local/remote mode flag

## case2

### S1
grader: script
pass: `lib/repository/` has `*_dto.dart`, `i_*_repository.dart`, `*_mock_repository.dart`, and `*_repository.dart`

### S2
grader: script
pass: DTO lives at `lib/repository/domain/model/` and has `fromJson`, `toJson`, and `copyWith`

### S3
grader: script
pass: DTO has id, name, and phone fields, and email is optional (nullable)

### S4
grader: script
pass: interface methods cover get-by-id, create, update, and delete, each returning `Either`

### S5
grader: script
pass: mock implements the interface and returns `Either.right` data

### S6
grader: script
pass: remote unpacks with `isLeft` / `isRight` and has no `.fold()`

### S7
grader: script
pass: an `*_api_error_convert_usecase.dart` exists for the remote

### J1
grader: judge
pass: fetch loads one member by id, not a list

### J2
grader: judge
pass: mock and remote are separate types; remote has no local/remote mode flag
