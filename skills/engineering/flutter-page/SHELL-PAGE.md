# Shell Page (master-detail drill-down)

Use this for a route family such as `/news` + `/news/:id`, served by **one Page instance**: in narrow layout it drills down through a child Navigator (native transitions, iOS swipe-back, TabBar kept); in wide layout it shows the modules side by side. This shape was verified by prototype; see ARCHITECTURE.md section 11.

| | no id | id |
|---|---|---|
| **Narrow** | list | detail |
| **Wide** | list + detail (placeholder) | list + detail (selected) |

## Router

```dart
ShellRoute(
  navigatorKey: newsShellKey,
  builder: (context, state, child) => NewsPage(
    deps: deps,
    routeId: state.pathParameters['id'],   // input, not source of truth
    child: child,
  ),
  routes: [
    GoRoute(
      path: AppRoutePath.news,
      pageBuilder: (context, s) => GoRouterPage.noTransition(s,
        Builder(builder: (context) => NewsPageScope.of(context).buildList(context))),
      routes: [
        GoRoute(
          path: ':id',
          pageBuilder: (context, s) => GoRouterPage.material(s,   // native push, iOS swipe-back
            Builder(builder: (context) => NewsPageScope.of(context).buildDetail(context))),
        ),
      ],
    ),
  ],
)
```

Routes use the shell's `GoRouterPage` (`lib/router/go_router_page.dart`) like every other route: `noTransition` for the list (the shell root) and `material` for the detail. The `Builder` makes the scope lookup run inside the route's own subtree, so a new set of builders from the Page reaches an already-built route.

The builder re-runs on every navigation inside the shell. It builds only the widget; Controllers come from the factory, called once in `State` (R-COMP-2).

The router may not import feature code (R-DEP-1), so it never builds a module View itself. The Page hands its child routes **builders** through its scope, `lib/page/news/news_page_scope.dart`, the one sanctioned lookup (R-COMP-5):

```dart
class NewsPageScope extends InheritedWidget {
  const NewsPageScope({super.key, required this.buildList, required this.buildDetail, required super.child});
  final WidgetBuilder buildList;
  final WidgetBuilder buildDetail;
  static NewsPageScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NewsPageScope>();
    if (scope == null) throw FlutterError('NewsPageScope.of() outside the News shell');   // no `!` (R-EITHER-2)
    return scope;
  }
  @override
  bool updateShouldNotify(NewsPageScope old) => buildList != old.buildList || buildDetail != old.buildDetail;
}
```

## Page state

The factory returns a plain bundle (`NewsPageControllers` with `page`, `list`, `detail`). The Page calls `init()` and `dispose()` on each Controller itself.

```dart
class _NewsPageState extends State<NewsPage> {
  late final c = NewsPageFactory.create(widget.deps);   // once per Page instance
  bool? _wasWide;

  @override
  void initState() {
    super.initState();
    c.page.init();
    c.list.init();
    c.detail.init();
    final id = widget.routeId;
    if (id != null) _select(id, navigate: false);       // cold deep link
  }

  @override
  void didUpdateWidget(NewsPage old) {                  // R-NAV-2
    super.didUpdateWidget(old);
    final id = widget.routeId;
    if (id == old.routeId) return;
    if (id != null && id != c.page.selectedId) {
      _select(id, navigate: false);                     // deep link while alive
    } else if (id == null && _wasWide == false) {
      c.page.select(null);                              // narrow back from detail:
      c.list.setSelected(null);                         // the detail clears in _onDetailRouteExit
    }
  }

  @override
  void dispose() {
    c.page.dispose();
    c.list.dispose();
    c.detail.dispose();
    super.dispose();
  }

  void _select(String id, {required bool navigate}) {   // coordination (R-NAV-3)
    c.page.select(id);
    c.detail.load(id);                                  // one intent per method (R-CTRL-3)
    c.list.setSelected(id);
    if (navigate && _wasWide == false) {
      AppNavigator.showNewsDetail(context, newsId: id); // child route, narrow only
    }
  }

  /// The narrow detail route has fully left (pop animation or iOS swipe done).
  /// Clearing the detail earlier would flash the placeholder on the leaving page.
  void _onDetailRouteExit() {
    if (mounted && c.page.selectedId == null) c.detail.clear();
  }

  void _onLayoutChanged(bool wide) {                    // R-NAV-3b
    if (!mounted || wide) return;
    final sel = c.page.selectedId;
    if (sel == widget.routeId) return;
    if (sel == null) {
      AppNavigator.showNewsList(context);
    } else {
      AppNavigator.showNewsDetail(context, newsId: sel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = AppLayout.isWide(context);
    if (_wasWide != null && _wasWide != wide) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onLayoutChanged(wide));
    }
    _wasWide = wide;

    return NewsPageScope(
      buildList: (context) => Scaffold(                 // narrow child routes: each has its own AppBar
        appBar: AppBar(title: Text(context.tr('news.title'))),
        body: _listView(),
      ),
      buildDetail: (context) => RouteExitListener(
        onExit: _onDetailRouteExit,
        child: Scaffold(                                // back arrow comes from the child Navigator
          appBar: AppBar(title: Text(context.tr('news.detailTitle'))),
          body: _detailView(),
        ),
      ),
      child: Stack(fit: StackFit.expand, children: [
        Offstage(                                       // child Navigator stays mounted in wide (R-NAV-1):
          offstage: wide,                               // unmounted, a system back in wide throws in go_router
          child: TickerMode(enabled: !wide, child: widget.child),
        ),
        if (wide)
          Scaffold(                                     // wide: one AppBar over both panes
            appBar: AppBar(title: Text(context.tr('news.title'))),
            body: Row(children: [
              Expanded(child: _listView()),
              Expanded(child: _detailView()),
            ]),
          ),
      ]),
    );
  }

  Widget _listView() =>
      NewsListView(controller: c.list, onNewsSelected: (id) => _select(id, navigate: true));

  Widget _detailView() => NewsDetailView(controller: c.detail);
}
```

`AppNavigator.showNewsList(context)` and `AppNavigator.showNewsDetail(context, newsId: id)` are static methods wrapping `AppGoRouter.go(context, AppRoutePath.news)` and `AppGoRouter.go(context, AppRoutePath.newsDetail(id))`. They take the route id directly; a shell Page has no PageData (R-NAV-6). Note R-CTRL-9: `_select` passes `id` on rather than reading `c.page.selectedId` back, because the getter shows the new value only after the Page BLoC has handled the event. The later reads (`didUpdateWidget`, `_onLayoutChanged`, `_onDetailRouteExit`) run in later callbacks. `bool? _wasWide` is the one mutable field a Page may keep (R-LOCAL-1). **AppBars.** Each narrow child route's builder returns its own `Scaffold` with an `AppBar`, so the AppBar slides with its route and the child Navigator adds the back arrow on the detail. Wide has one `Scaffold` and AppBar over both panes. The shell Page itself never wraps `widget.child` in a Scaffold: an outer AppBar would stay put during the drill-down and show no back arrow. The module Views stay Scaffold-free: a module knows nothing about where it is placed (section 1). `RouteExitListener` comes from the shell (`lib/router/route_exit_listener.dart`); its `onExit` runs when the route's content is disposed, which is after the exit transition, never during it.

## Checks

* Narrow: tap → detail; back (button, Android back, iOS swipe) → list with the selection cleared.
* Narrow back: **during** the pop animation the leaving page still shows the item, not the placeholder.
* Narrow detail → wide: list + detail, same item, **one** Controller set, no refetch.
* Wide: select another item → URL unchanged; → narrow: shows that item (reconciled).
* Wide: system back (`handlePopRoute`) does not throw, and both panes stay.
* Deep link while the Page is alive, and from a cold start; back lands on the list.
