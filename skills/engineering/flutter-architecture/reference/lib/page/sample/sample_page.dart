import 'package:flutter/material.dart';
import 'package:flutter_example/app/layout/app_layout.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/router/route_exit_listener.dart';
import 'sample_page_factory.dart';
import 'sample_page_scope.dart';

/// Shell Page for `/sample` and `/sample/:id`: one instance serves both
/// layouts. Narrow drills down through the child Navigator ([child]); wide
/// shows list and detail side by side.
class SamplePage extends StatefulWidget {
  const SamplePage({
    super.key,
    required this.create,
    required this.routeId,
    required this.child,
  });

  /// Called once, in `initState`. The route builder re-runs on every
  /// navigation inside the shell; this never does.
  final SamplePageControllers Function() create;

  /// Input from the route, not the source of truth: the Page owns the
  /// selection.
  final String? routeId;
  final Widget child;

  @override
  State<SamplePage> createState() => _SamplePageState();
}

class _SamplePageState extends State<SamplePage> {
  late final SamplePageControllers c = widget.create();
  bool? _wasWide;

  @override
  void initState() {
    super.initState();
    c.page.init();
    c.list.init();
    c.detail.init();
    final id = widget.routeId;
    if (id != null) _select(id, navigate: false); // cold deep link
  }

  @override
  void didUpdateWidget(SamplePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = widget.routeId;
    if (id == oldWidget.routeId) return;
    if (id != null && id != c.page.selectedId) {
      _select(id, navigate: false); // deep link while alive
    } else if (id == null && _wasWide == false) {
      // Narrow back from the detail. The detail clears after its route left.
      c.page.select(null);
      c.list.setSelected(null);
    }
  }

  @override
  void dispose() {
    c.page.dispose();
    c.list.dispose();
    c.detail.dispose();
    super.dispose();
  }

  void _select(String id, {required bool navigate}) {
    // Pass `id` on; `c.page.selectedId` shows it only after the BLoC ran.
    c.page.select(id);
    c.detail.load(id);
    c.list.setSelected(id);
    if (navigate && _wasWide == false) {
      AppNavigator.showSampleDetail(context, sampleId: id);
    }
  }

  void _onDetailRouteExit() {
    if (mounted && c.page.selectedId == null) c.detail.clear();
  }

  void _onLayoutChanged(bool wide) {
    if (!mounted || wide) return;
    final selected = c.page.selectedId;
    if (selected == widget.routeId) return;
    if (selected == null) {
      AppNavigator.showSampleList(context);
    } else {
      AppNavigator.showSampleDetail(context, sampleId: selected);
    }
  }

  Future<void> _onEditTap(String id) async {
    final result = await AppNavigator.openSampleEdit(context, sampleId: id);
    if (!mounted) return;
    if (result.isSaved) {
      c.list.reload();
      c.detail.reload();
    }
  }

  Future<void> _onCounterTap() async {
    final result = await AppNavigator.openSampleCounter(context);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'sample_counter_result'.tr(context).re(['${result.value}']),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = AppLayout.isWide(context);
    if (_wasWide != null && _wasWide != wide) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onLayoutChanged(wide),
      );
    }
    _wasWide = wide;

    return SamplePageScope(
      buildList: (context) =>
          Scaffold(appBar: _appBar(context), body: _listView()),
      buildDetail: (context) => RouteExitListener(
        onExit: _onDetailRouteExit,
        child: Scaffold(
          appBar: AppBar(title: Text('sample_detail_title'.tr(context))),
          body: _detailView(),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Keep the child Navigator mounted in wide: unmounted, a system
          // back in wide throws inside go_router.
          Offstage(
            offstage: wide,
            child: TickerMode(enabled: !wide, child: widget.child),
          ),
          if (wide)
            Scaffold(
              appBar: _appBar(context),
              body: Row(
                children: [
                  Expanded(child: _listView()),
                  Expanded(child: _detailView()),
                ],
              ),
            ),
        ],
      ),
    );
  }

  AppBar _appBar(BuildContext context) => AppBar(
    title: Text('sample_title'.tr(context)),
    actions: [
      TextButton(
        onPressed: _onCounterTap,
        child: Text('sample_counter_title'.tr(context)),
      ),
    ],
  );

  Widget _listView() => SampleListView(
    controller: c.list,
    onItemTap: (id) => _select(id, navigate: true),
  );

  Widget _detailView() =>
      SampleDetailView(controller: c.detail, onEditTap: _onEditTap);
}
