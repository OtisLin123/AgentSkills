import 'package:flutter_either/flutter_either.dart';

import 'api_failure.dart';

/// What `ApiService` and repositories return (R-REPO-2).
typedef ApiResult<E, T> = Either<ApiFailure<E>, T>;
