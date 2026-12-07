---
name: flutter-bootstrap
description: Bootstrap a Flutter app shell that satisfies the flutter-architecture rulebook — app, service, router (TabBar shell, AppNavigator, ResultHolder), app_dependencies, AppLayout, lib/page with a splash Page. Use when starting a greenfield Flutter app, when bare flutter create output needs the shell, when a project lacks lib/app, lib/service, lib/router, or lib/page, or on /flutter-bootstrap. For one feature inside an existing shell, use the feature chain instead.
---

# Bootstrap Flutter App

Scaffold the **shell** that every later skill lands in. Run once (or as a rare retrofit), then hand off to the feature chain.

Run `/flutter-architecture` first and keep its `ARCHITECTURE.md` open: section 2 (layout), section 8 (Page, navigation), and section 9 (composition) define what this shell must contain. Rule IDs below refer to it. [FlutterSample](https://github.com/OtisLin123/FlutterSample) is a reference for `service/` and locale code only; where it disagrees with the rulebook, the rulebook wins.

## Branch

| Branch | When |
|--------|------|
| **Greenfield** | New package: `flutter create`, then build the shell |
| **Retrofit** | Existing app missing `lib/app`, `lib/service`, `lib/router`, or `lib/page` |

**Done when:** the branch is chosen.

## Steps

### 1. Inputs

Collect only what still blocks the scaffold:

* package `name`, app title, platforms
* `flutter_either` source (path, git, or hosted package the team already uses; one Either stack per app)
* top-level tabs, if the app has a TabBar (names and initial tab), or none
* splash only, or a splash that routes to a first tab

**Done when:** inputs are recorded.

### 2. Project root

* Greenfield: `flutter create <name>`, then work in that tree.
* Retrofit: stay in the existing root, and confirm before removing any user screens.
* Use the repo's FVM pin when one exists.

**Done when:** `pubspec.yaml` exists and `flutter pub get` runs.

### 3. Dependencies and assets

`flutter_bloc`, `go_router`, `dio`, `flutter_localizations`, `flutter_either`, `flutter_lints`. Register `assets/i18n/` with `en.json` and `zh_TW.json` holding the same keys (`app.title`, `tab.<name>`, `<page>.title`), then run `flutter pub get`.

**Done when:** pub resolves and the i18n assets are registered.

### 4. Shell layers

| Layer | Contains | Done when |
|-------|----------|-----------|
| **app** | `domain/core/load_status.dart`; AppShell bloc + `AppController`; **`locale/app_localizations.dart`** (`AppLocalizations` with `supportedLocales` `en` and `zh_TW`, a delegate that loads `assets/i18n/<locale>.json`, and `context.tr(String key, [Map<String, String> args])` that fills `{name}` placeholders and returns the key when it is missing, R-I18N); **`test/helpers/localized_app.dart`** with `localizedApp(Widget child, {Locale locale})` for View tests; `main.dart` → `MaterialApp.router`; **`app_dependencies.dart`** choosing mock vs remote repositories from `--dart-define=USE_MOCK` (R-COMP-1); **`layout/app_layout.dart`** with `AppLayout.isWide(context)`, the only breakpoint (R-RESP-1) | App analyzes; nothing else reads `USE_MOCK` or a width literal |
| **service** | `ApiService`, `ApiConfig`, `ApiResult`, `ApiFailure`, `IApiErrorConvertUsecase`, the HTTP error converter; `domain/enum/` holds one error enum per file (R-ERR-1). `ApiFailure<E>` has the const constructor `ApiFailure({required HttpApiError httpError, required E error, int? statusCode, String? message, StackTrace? stackTrace})`, and `HttpApiError` has `unknown` and `parse` | A repository can call `get` / `post` with a converter; auth headers are placeholders |
| **router** | `go_router_config.dart` with a root navigator key; a `StatefulShellRoute.indexedStack` TabBar shell when the app has tabs; **`app_navigator.dart`** (`abstract final class AppNavigator` with **static** typed methods, one per destination, R-NAV-5); **`result_holder.dart`** (`class ResultHolder<T> { T? value; }`, R-NAV-7); **`route_exit_listener.dart`** (`RouteExitListener({required VoidCallback onExit, required Widget child})`, a `StatefulWidget` that calls `onExit` in `dispose`, i.e. once its route has fully left, R-NAV-2); **`app_go_router.dart`** with `AppRoutePath` constants and the static wrapper `AppGoRouter.go(context, location)`, `AppGoRouter.push<T>(context, location, {Object? extra})`, `AppGoRouter.pop<T>(context, [T? result])`, `AppGoRouter.canPop(context)`; `go_router_page.dart` | Cold start reaches splash; only `AppNavigator` calls go_router |
| **page** | `lib/page/splash/`: `splash_page.dart` + `splash_page_factory.dart` for its startup work (R-COMP-2), plus a route whose builder only builds the Page (R-COMP-3). Static tab placeholders (`lib/page/<tab>/<tab>_page.dart`) get **no** factory | Splash is navigable without a crash |
| **widget** | empty `lib/widget/` for app-wide static widgets | Folder exists |

Shell text (tab labels, Page titles) goes through `context.tr` too (R-I18N-1).

The `ApiFailure`, `AppNavigator`, `AppGoRouter`, `RouteExitListener`, `context.tr`, and `localizedApp` shapes above are fixed: the other flutter skills' snippets are written against them, so keep the names and signatures.

Config values (`apiBaseUrl`, etc.) stay placeholders. Never commit live secrets (R-SEC-1).

**Done when:** every row's "Done when" holds.

### 5. Verify

Run `flutter analyze` (clean on shell code) and `flutter test`. Run `flutter run` if a device or simulator is available.

**Done when:** any failures are environment-only (no device), not missing shell pieces.

### 6. Handoff

Tell the user the shell is ready. Product work now uses the feature chain, not this skill:

`/flutter-repository` → `/flutter-usecase` → `/flutter-bloc` → `/flutter-module` → `/flutter-page` → `/flutter-code-review`

**Done when:** the user has that chain.
