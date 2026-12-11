---
name: flutter-bootstrap
description: Bootstrap a Flutter app shell by porting the flutter-architecture reference app's shell — app, service, router (TabBar shell, AppNavigator, ResultHolder), app_dependencies, AppLayout, i18n, shared dialogs, a splash Page, and the test helpers. Use when starting a greenfield Flutter app, when bare flutter create output needs the shell, when a project lacks lib/app, lib/service, lib/router, or lib/page, or on /flutter-bootstrap. For one feature inside an existing shell, use the feature chain instead.
---

# Bootstrap Flutter App

Scaffold the **shell** that every later skill lands in, by **porting** the reference app's shell. Rename the package; do not redesign. Run once (or as a rare retrofit), then hand off to the feature chain.

Run `/flutter-architecture` first. The shell to port is the [reference app](../flutter-architecture/reference/) minus its `sample` features. Every other flutter skill copies code written against this shell, so keep its file names, class names and signatures.

## Branch

| Branch | When |
|--------|------|
| **Greenfield** | New package: `flutter create`, then port the shell |
| **Retrofit** | Existing app missing `lib/app`, `lib/service`, `lib/router`, or `lib/page` |

**Done when:** the branch is chosen.

## Steps

### 1. Inputs

Collect only what still blocks the port:

* package `name`, app title, platforms
* `flutter_either` source (path, git, or hosted package the team already uses)
* the top-level tabs (names, icons, initial tab), or none
* the API base URLs per environment, if known (placeholders otherwise)
* the design (a Figma file, for example): the palette, the type scale, and how it draws a confirm dialog, an error dialog, a toast or notice, Loading, and its buttons, as far as it shows them

**Done when:** inputs are recorded.

### 2. Project root

* Greenfield: `flutter create <name>`, then work in that tree.
* Retrofit: stay in the existing root, and confirm before removing any user screens.
* Use the repo's FVM pin when one exists.

**Done when:** `pubspec.yaml` exists and `flutter pub get` runs.

### 3. Dependencies

Copy the dependencies, dev dependencies and `assets/i18n/` registration from the reference [pubspec.yaml](../flutter-architecture/reference/pubspec.yaml), with the team's `flutter_either` source. Copy [analysis_options.yaml](../flutter-architecture/reference/analysis_options.yaml).

**Done when:** `flutter pub get` resolves.

### 4. Port the shell

Copy these from the reference app, replacing the package name `flutter_example` with the app's:

| Copy | Change |
|---|---|
| `lib/main.dart`, `lib/configurations.dart`, `lib/helper/` | app title |
| `lib/app/` | `AppDependencies` starts with no repositories; `/flutter-repository` adds them. `theme/color_style.dart` gets the app's palette (from the design or the team's existing app); keep `app_theme.dart`'s shape and adjust its widget styles to the design |
| `lib/service/` | drop `sample_api_error.dart` and its converter; keep `ApiService`, `ApiFailure`, `ApiConfig` (base URLs as placeholders), the HTTP and generic error converters |
| `lib/router/` | `GoRouterPage`: splash plus one entry per tab. `AppTabShell`'s `AppTab`: the app's tabs. `go_router_config.dart`: splash and one branch per tab. `AppNavigator`: `openXxx` for the first tab only. Keep `AppGoRouter` (its `popAllDialog` closes dialogs only, so Loading never closes a bottom sheet) and `RouteExitListener` unchanged, except doc comments that name sample code |
| `lib/widget/` | keep every class, `show` signature and behaviour: Loading, confirm and error dialogs, the success notice (`AppNotice`) and the bottom action bar (`BottomActionBar`) are shared by every feature. Restyle each one the design draws to look as drawn; keep the reference look for the rest |
| `lib/page/splash/` | navigates to the first tab |
| `lib/page/setting/` | as the shape of each static tab Page: one `lib/page/<tab>/<tab>_page.dart` per tab, no factory |
| `assets/i18n/en_US.json`, `zh_TW.json` | keep the shell keys (`splash`, `tab_<name>`, `server_error`, `retry`, `error_title`, `common_*` dialog buttons, and the `<tab>_title` of each tab Page); drop `sample_*` |
| `test/flutter_test_config.dart`, `test/helpers/` | `boot_app.dart` takes the app's `AppDependencies` instead of a sample fake |
| `test/app/app_test.dart` | the app's tabs: splash leads to the first tab, and each tab opens its Page |
| `test/router/app_go_router_test.dart` | nothing |

Do not rename, merge or "improve" the structure of what you copy (its look follows the design): the singleton `AppGoRouter.instance`, `'key'.tr(context)`, `ApiFailure`, the dialog helpers, `ResultHolder` and `ActionResult` are the shapes the other skills write against. Config values stay placeholders; never commit live secrets (R-SEC-1).

**Done when:** no `sample` name is left under `lib/` or `test/`, every copied file analyzes, and each shared widget either looks as the design draws it or is listed as not in the design.

### 5. Verify

Run `flutter analyze`, `flutter test`, and [check_rules.py](../flutter-architecture/scripts/check_rules.py) `<project-root>`. Run the app with `--dart-define=USE_MOCK=true` if a device or simulator is available: splash should lead to the first tab, and every tab should open.

**Done when:** analyze is clean, the checker passes, and any remaining failure is environment-only (no device).

### 6. Handoff

Tell the user the shell is ready. Product work now uses the feature chain, not this skill:

`/flutter-repository` → `/flutter-usecase` → `/flutter-bloc` → `/flutter-module` → `/flutter-page` → `/flutter-code-review`

**Done when:** the user has that chain.
