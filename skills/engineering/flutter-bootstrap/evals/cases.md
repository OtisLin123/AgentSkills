# flutter-bootstrap cases

## shell

fixture: empty directory
allowed_skills: flutter-bootstrap
related: flutter-architecture

prompt:
建立一個新的 Flutter App 骨架。

- package name: news_app
- app title: News
- platforms: ios, android
- flutter_either: path `/Users/linyide/work/flutter_either`
- TabBar 兩個分頁：News（`/news`，初始分頁）、Settings（`/settings`，先放一個寫著 "Settings" 的靜態頁）
- Splash 顯示後進入第一個分頁
- `AppDependencies` 目前沒有任何 repository，之後的功能會往裡面加
- App 的根 widget 要能從外部傳入 `AppDependencies` 和初始路徑，方便測試直接啟動，例如 `App(deps: deps, initialLocation: '/news')`
