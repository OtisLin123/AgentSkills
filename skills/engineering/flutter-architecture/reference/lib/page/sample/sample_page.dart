import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/layout/app_layout.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_view.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/sample_search_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/router/route_exit_listener.dart';
import 'package:flutter_example/sheet/sample_edit/sample_edit_sheet.dart';
import 'package:flutter_example/widget/app_error_dialog.dart';
import 'package:flutter_example/widget/app_notice.dart';
import 'package:flutter_example/widget/loading_dialog.dart';
import 'bloc/sample_page_bloc.dart';
import 'bloc/sample_page_state.dart';
import 'sample_page_controller.dart';

/// `/sample` and `/sample/:id`. The Page decides the layout:
/// - wide: list and detail side by side;
/// - narrow: the list, and the detail pushed on the Page's own Navigator.
///
/// The Page builds every module View itself and hands them their Controllers
/// through the constructor, in either layout. The logic lives in
/// [SamplePageController]; this widget does only what needs a context.
///
/// Editing has two entry points here only so the reference can show one
/// module (Sample Edit) in both shells: the detail's edit button pushes the
/// full Sample Edit Page, a list row's edit button opens the Sample Edit
/// sheet. A real app picks one shell per flow and has one entry point.
class SamplePage extends StatefulWidget {
  const SamplePage({
    super.key,
    required this.create,
    required this.createEditSheet,
    required this.routeId,
  });

  /// Called once, in `initState`.
  final SamplePageController Function() create;

  /// Builds the Sample Edit sheet's Controller, once per opening. Bound by
  /// the route builder like [create]; handed to `SampleEditSheet.show`.
  final SampleEditController Function() createEditSheet;

  /// The id in the URL. The Page owns the selection and keeps the URL in step
  /// with it; a change that did not come from the Page (a deep link) is
  /// applied here.
  final String? routeId;

  @override
  State<SamplePage> createState() => _SamplePageState();
}

class _SamplePageState extends State<SamplePage> {
  late final SamplePageController controller = widget.create();
  final _narrowNavigatorKey = GlobalKey<NavigatorState>();

  static const _listPageKey = ValueKey('sample-list');
  static const _detailPageKey = ValueKey('sample-detail');

  @override
  void initState() {
    super.initState();
    controller.init();
    final id = widget.routeId;
    if (id != null) controller.select(id); // cold deep link
  }

  @override
  void didUpdateWidget(SamplePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = widget.routeId;
    if (id == oldWidget.routeId || id == controller.selectedId) return;
    controller.select(id); // the URL changed from outside
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onItemTap(String id) {
    controller.select(id);
    AppNavigator.showSampleDetail(context, sampleId: id);
  }

  /// Narrow: the detail was popped (AppBar back, Android back, iOS swipe).
  void _onNarrowPageRemoved(Page<Object?> page) {
    if (page.key != _detailPageKey) return;
    controller.select(null);
    AppNavigator.showSampleList(context);
  }

  /// Runs once the detail page is off screen, so the page sliding out never
  /// shows an empty detail.
  void _onDetailRouteExit() {
    if (mounted) controller.onDetailClosed();
  }

  /// Opens the full Sample Edit Page (one of the two demo entry points; see
  /// the class comment).
  Future<void> _onEditTap(String id) async {
    final result = await AppNavigator.openSampleEdit(context, sampleId: id);
    if (!mounted) return;
    // Each module shows its reload through state; nothing to decide here.
    if (result.isSaved) controller.refresh();
  }

  /// Opens the Sample Edit sheet (the other demo entry point; see the class
  /// comment). When anything was saved there, the modules load again from the server, keeping what they show meanwhile: no
  /// Loading, no error dialog.
  Future<void> _onItemEditTap(String id) async {
    final result = await SampleEditSheet.show(
      context,
      id: id,
      create: widget.createEditSheet,
    );
    if (!mounted) return;
    // Each module shows its reload through state; nothing to decide here.
    if (result.isChanged) controller.refresh();
  }

  Future<void> _onRefreshTap() async {
    showLoadingDialog(context);
    final result = await controller.refresh();
    if (!mounted) return;
    closeLoadingDialog(context);
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
    }
  }

  Future<void> _onCounterTap() async {
    final result = await AppNavigator.openSampleCounter(context);
    if (!mounted) return;
    AppNotice.show(
      context,
      message: 'sample_counter_result'.tr(context).re(['${result.value}']),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppLayout.isWide(context)) {
      return Scaffold(
        appBar: _appBar(context),
        body: Row(
          children: [
            Expanded(child: _listPane()),
            Expanded(child: _detailView()),
          ],
        ),
      );
    }
    return BlocBuilder<SamplePageBloc, SamplePageState>(
      bloc: controller.bloc,
      builder: (context, state) => NavigatorPopHandler(
        // Android back reaches this Page first; pop the detail if it is open.
        onPopWithResult: (_) => _narrowNavigatorKey.currentState?.maybePop(),
        child: Navigator(
          key: _narrowNavigatorKey,
          pages: [
            MaterialPage(
              key: _listPageKey,
              child: Scaffold(appBar: _appBar(context), body: _listPane()),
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
      IconButton(
        key: const Key('sample-refresh'),
        tooltip: 'sample_refresh'.tr(context),
        icon: const Icon(Icons.refresh),
        onPressed: _onRefreshTap,
      ),
      TextButton(
        onPressed: _onCounterTap,
        child: Text('sample_counter_title'.tr(context)),
      ),
    ],
  );

  /// The search above the list it filters, in either layout.
  Widget _listPane() => Column(
    children: [
      SampleSearchView(
        controller: controller.search,
        onSearch: controller.applySearch,
        onClear: controller.clearSearch,
      ),
      Expanded(
        child: SampleListView(
          controller: controller.list,
          onItemTap: _onItemTap,
          onEditTap: _onItemEditTap,
        ),
      ),
    ],
  );

  Widget _detailView() =>
      SampleDetailView(controller: controller.detail, onEditTap: _onEditTap);
}
