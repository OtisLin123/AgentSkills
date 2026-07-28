---
name: flutter-bootstrap
description: Bootstrap a Flutter app shell from FlutterSample. Use when greenfield Flutter app, bare flutter create needs the shell, project lacks lib/app|service|router, or /flutter-bootstrap. For one feature inside an existing shell, use the feature vertical instead.
---

# Bootstrap Flutter App

Scaffold a **shell** so feature skills have a place to land. **Adapt** [FlutterSample](https://github.com/OtisLin123/FlutterSample) — same folder roles and conventions; rename the package, do not redesign.

Run-once (or rare retrofit). After the shell is navigable, **handoff** to the feature vertical.

## Branch

| Branch | When |
|--------|------|
| **Greenfield** | New package; `flutter create` then align to sample |
| **Retrofit** | Existing app missing `lib/app`, `lib/service`, or `lib/router` |

**Done when:** branch chosen; package name, Either resolution, and demo-vs-shell-only decided.

## Steps

### 1. Inputs
Collect only what still blocks scaffold:

* package `name`, app title, platforms as needed
* `flutter_either` as path/git/host package the team already uses (one Either stack for the app)
* demo feature kept (`sample` / `sample_counter`) or splash-only shell

**Done when:** inputs recorded; Either strategy fixed.

### 2. Project root
* Greenfield: `flutter create <name>`; work in that tree
* Retrofit: stay in the existing root; confirm before removing user screens
* Prefer repo FVM pin when present

**Done when:** `pubspec.yaml` exists and `flutter pub get` can run.

### 3. Deps & assets
Match the sample stack (versions may track current stable): `flutter_bloc`, `go_router`, `dio`, `flutter_localizations`, `flutter_either`, `flutter_lints`; register `assets/i18n/` stubs; `flutter pub get`.

**Done when:** pub resolve succeeds; i18n assets registered.

### 4. Shell layers (adapt sample, rewrite imports to the new package)

Port these layers from FlutterSample until each completion line holds:

| Layer | Contains | Done when |
|-------|----------|-----------|
| **app** | `LoadStatus` (`lib/app/domain/core/`), AppShell bloc, `AppController`, locale, `main` → `MaterialApp.router` | App widget analyzes; shell owns locale |
| **service** | `ApiService`, `ApiConfig`, `ApiResult`, `ApiFailure`, default error converters | A repo can call `post`/`get` with a converter; auth headers are placeholders only |
| **router** | `GoRouterPage`, `AppGoRouter`, `go_router_config` as **composition root**, `PageResult` if sample has it | Cold start → splash; helpers analyze |
| **feature** | splash; optional demo or minimal Controller-pattern placeholder | First screen navigable without crash |

Config (`apiBaseUrl`, etc.) stays placeholder — never commit live secrets.

**Done when:** every row’s “Done when” is true.

### 5. Verify
`flutter analyze` clean on shell code. Run tests if ported. `flutter run` when a device is available.

**Done when:** failures are environment-only (no device), not missing shell pieces.

### 6. Handoff
Tell the user the shell is ready. Next product work uses the **feature vertical** (not this skill again):

1. `/flutter-repository` → 2. `/flutter-usecase` → 3. `/flutter-bloc` → 4. `/flutter-create-page` → 5. `/flutter-code-review`

New screens wire at the **composition root** (route builder). Remote vs mock = swap the `I…Repository` implementation there.

**Done when:** user has that chain.

## Layout (reference)

```
lib/
  main.dart, configurations.dart
  app/          # shell, locale, LoadStatus
  service/      # Api*
  router/       # composition root
  repository/   # empty or demo
  feature/splash/ (+ optional demo)
  helper/
assets/i18n/
```
