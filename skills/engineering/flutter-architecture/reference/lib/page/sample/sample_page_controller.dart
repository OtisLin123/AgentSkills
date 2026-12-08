import 'package:flutter_example/app/domain/core/action_result.dart';
import 'package:flutter_example/feature/sample/presentation/sample_detail/sample_detail_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_list/sample_list_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_search/sample_search_controller.dart';
import 'bloc/sample_page_bloc.dart';
import 'bloc/sample_page_event.dart';

/// The Page's logic: it owns the selection and coordinates the search, list
/// and detail modules. The Page widget keeps only what needs a `BuildContext`:
/// layout, navigation, Loading and dialogs.
///
/// It owns the module Controllers: [init] and [dispose] cover them too. The
/// Page widget reads [search], [list] and [detail] only to hand them to their
/// Views.
class SamplePageController {
  SamplePageController({
    required this.bloc,
    required this.list,
    required this.detail,
    required this.search,
  });

  final SamplePageBloc bloc;
  final SampleListController list;
  final SampleDetailController detail;
  final SampleSearchController search;

  void init() {
    list.init();
    detail.init();
    search.init();
  }

  void dispose() {
    bloc.close();
    list.dispose();
    detail.dispose();
    search.dispose();
  }

  /// Selects [id] (or nothing): the list highlights it, the detail loads it.
  void select(String? id) {
    bloc.add(SamplePageSelectEvent(id: id));
    list.setSelected(id);
    if (id != null) detail.load(id);
  }

  /// Shows a [select] only after the BLoC handled it: read it in a later
  /// callback, never right after calling [select].
  String? get selectedId => bloc.state.selectedId;

  /// Reloads the list, and the detail if one is selected. Each module shows
  /// its own outcome through state; the result is the first failure, so the
  /// caller shows one error whichever module failed.
  Future<ActionResult> refresh() async {
    final results = await Future.wait([
      list.reload(),
      if (selectedId != null) detail.reload(),
    ]);
    return results.firstWhere(
      (result) => !result.isSuccess,
      orElse: () => const ActionResult.success(),
    );
  }

  /// The search module's Search: the list queries [keyword]. The list keeps
  /// it, so its retry and [refresh] repeat it.
  Future<ActionResult> applySearch(String keyword) {
    return list.search(keyword);
  }

  /// The search module's Clear: empties the field and lists everything.
  Future<ActionResult> clearSearch() {
    search.clear();
    return list.search(null);
  }

  /// The narrow detail page is off screen. Clears the detail unless
  /// something was selected again meanwhile.
  void onDetailClosed() {
    if (selectedId == null) detail.clear();
  }
}
