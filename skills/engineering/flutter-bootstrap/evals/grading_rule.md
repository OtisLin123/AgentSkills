# flutter-bootstrap grading

Script checks run in `case-<id>/`. `check_rules` is `python3 ../flutter-architecture/scripts/check_rules.py <case-dir>` from this skill's parent directory.

## shell

### S1
grader: script
pass: shell files exist: `lib/app/app_dependencies.dart`, `lib/app/layout/app_layout.dart`, `lib/app/domain/core/load_status.dart`, `lib/router/app_navigator.dart`, `lib/router/result_holder.dart`, `lib/router/go_router_config.dart`, `lib/page/splash/splash_page.dart`, `lib/page/splash/splash_page_factory.dart`, `lib/widget/`

### S2
grader: script
pass: check_rules reports no FAIL

### S3
grader: script
pass: pubspec has flutter_bloc, go_router, dio, flutter_localizations, flutter_either (path `/Users/linyide/work/flutter_either`), and registers `assets/i18n/`

### S4
grader: script
pass: `flutter analyze` reports no issues

### S5
grader: script
pass: `flutter test` exits 0

### S6
grader: script
pass: router has a `StatefulShellRoute` with `/news` and `/settings` branches, and `ResultHolder<T>` has a nullable `value`

### J1
grader: judge
pass: the root widget takes `AppDependencies` and an initial location from outside, and `main.dart` builds deps from `USE_MOCK` only via `AppDependencies`

### J2
grader: judge
pass: static tab Pages (Settings, the News placeholder) have no page factory; only the splash has one, for its startup work (ARCHITECTURE.md section 12)

### J3
grader: judge
pass: Splash routes to the first tab through `AppNavigator`; no Page, View, or Controller calls go_router directly (R-NAV-5)
