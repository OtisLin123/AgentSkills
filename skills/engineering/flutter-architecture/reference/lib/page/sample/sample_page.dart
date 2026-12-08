import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/layout/app_layout.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/router/route_exit_listener.dart';
import 'bloc/sample_page_bloc.dart';
import 'bloc/sample_page_state.dart';
import 'sample_page_factory.dart';

/// `/sample` and `/sample/:id`. The Page decides the layout:
/// - wide: list and detail side by side;
/// - narrow: the list, and the detail pushed on the Page's own Navigator.
///
/// The Page builds both module Views itself and hands them their Controllers
/// through the constructor, in either layout.
class SamplePage extends StatefulWidget {
  const SamplePage({super.key, required this.create, required this.routeId});

  /// Called once, in `initState`.
  final SamplePageControllers Function() create;

  /// The id in the URL. The Page owns the selection and keeps the URL in step
  /// with it; a change that did not come from the Page (a deep link) is
  /// applied here.
  final String? routeId;

  @override
  State<SamplePage> createState() => _SamplePageState();
}

class _SamplePageState extends State<SamplePage> {
  late final SamplePageControllers c = widget.create();
  final _narrowNavigatorKey = GlobalKey<NavigatorState>();

  static const _listPageKey = ValueKey('sample-list');
  static const _detailPageKey = ValueKey('sample-detail');

  @override
  void initState() {
    super.initState();
    c.page.init();
    c.list.init();
    c.detail.init();
    final id = widget.routeId;
    if (id != null) _applySelection(id); // cold deep link
  }

  @override
  void didUpdateWidget(SamplePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = widget.routeId;
    if (id == oldWidget.routeId || id == c.page.selectedId) return;
    _applySelection(id); // the URL changed from outside
  }

  @override
  void dispose() {
    c.page.dispose();
    c.list.dispose();
    c.detail.dispose();
    super.dispose();
  }

  void _applySelection(String? id) {
    c.page.select(id);
    c.list.setSelected(id);
    if (id != null) c.detail.load(id);
  }

  void _onItemTap(String id) {
    _applySelection(id);
    AppNavigator.showSampleDetail(context, sampleId: id);
  }

  /// Narrow: the detail was popped (AppBar back, Android back, iOS swipe).
  void _onNarrowPageRemoved(Page<Object?> page) {
    if (page.key != _detailPageKey) return;
    _applySelection(null);
    AppNavigator.showSampleList(context);
  }

  /// Clears the detail only once its page is off screen, so the page sliding
  /// out never shows an empty detail.
  void _onDetailRouteExit() {
    if (mounted && c.page.selectedId == null) c.detail.clear();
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
    if (AppLayout.isWide(context)) {
      return Scaffold(
        appBar: _appBar(context),
        body: Row(
          children: [
            Expanded(child: _listView()),
            Expanded(child: _detailView()),
          ],
        ),
      );
    }
    return BlocBuilder<SamplePageBloc, SamplePageState>(
      bloc: c.page.bloc,
      builder: (context, state) => NavigatorPopHandler(
        // Android back reaches this Page first; pop the detail if it is open.
        onPopWithResult: (_) => _narrowNavigatorKey.currentState?.maybePop(),
        child: Navigator(
          key: _narrowNavigatorKey,
          pages: [
            MaterialPage(
              key: _listPageKey,
              child: Scaffold(appBar: _appBar(context), body: _listView()),
            ),
            if (state.selectedId != null)
              MaterialPage(
                key: _detailPageKey,
                child: RouteExitListener(
                  onExit: _onDetailRouteExit,
                  child: Scaffold(
                    appBar: AppBar(
                      title: Text('sample_detail_title'.tr(context)),
                    ),
                    body: _detailView(),
                  ),
                ),
              ),
          ],
          onDidRemovePage: _onNarrowPageRemoved,
        ),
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

  Widget _listView() =>
      SampleListView(controller: c.list, onItemTap: _onItemTap);

  Widget _detailView() =>
      SampleDetailView(controller: c.detail, onEditTap: _onEditTap);
}
