import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_sheet_result.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_view.dart';
import 'package:flutter_example/widget/app_notice.dart';

/// The sample editor as a bottom sheet over everything, TabBar included
/// (drag handle, rounded top). A shell, like a Page but not a route: it hosts
/// the same module SampleEditPage hosts, owns its Controller while the sheet
/// is open, reports each save with `AppNotice` and stays, and [show] returns
/// whether anything was saved however the sheet closes (drag down, tap
/// outside, back).
class SampleEditSheet extends StatefulWidget {
  const SampleEditSheet._({
    required this.id,
    required this.create,
    required this.onChanged,
  });

  /// The item to edit: loaded once the Controller exists.
  final String id;

  /// Called once, in `initState`.
  final SampleEditController Function() create;

  /// Called on every successful save, before its notice.
  final VoidCallback onChanged;

  /// Opens the sheet for [id]. [create] is the factory the caller's route
  /// builder bound to the app's dependencies
  /// (`createSampleEditSheetController`); the sheet creates the Controller
  /// with it and then loads [id].
  ///
  /// Returns [SampleEditSheetResult.changed] when any save succeeded, else
  /// [SampleEditSheetResult.unchanged]; never `null`. Nothing in the sheet
  /// pops with a value: each save sets one local, and that local is returned
  /// once the sheet is gone, so every way of closing returns the same thing.
  static Future<SampleEditSheetResult> show(
    BuildContext context, {
    required String id,
    required SampleEditController Function() create,
  }) async {
    var result = const SampleEditSheetResult.unchanged();
    // Close the keyboard for good before the sheet rises. Left open, it
    // closes under the rising sheet, and when the sheet goes the field
    // behind gets focus back and the keyboard rises again mid-drag; both
    // resize the screen while the sheet animates (R-SHEET-2).
    FocusManager.instance.primaryFocus?.unfocus();
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => SampleEditSheet._(
        id: id,
        create: create,
        onChanged: () => result = const SampleEditSheetResult.changed(),
      ),
    );
    return result;
  }

  @override
  State<SampleEditSheet> createState() => _SampleEditSheetState();
}

class _SampleEditSheetState extends State<SampleEditSheet> {
  late final SampleEditController _controller = widget.create();

  @override
  void initState() {
    super.initState();
    _controller.init();
    _controller.load(widget.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A Scaffold of its own, so the notice shows on the sheet, above the
    // barrier. Transparent, so the sheet's colour and rounded top show.
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SampleEditView(controller: _controller, onSaved: _onSaved),
      ),
    );
  }

  /// First record that something was saved, then say so. The sheet stays:
  /// the View already shows the saved title.
  void _onSaved() {
    widget.onChanged();
    // Sample Edit keeps Save in a BottomActionBar: float above it.
    AppNotice.show(
      context,
      message: 'sample_edit_saved'.tr(context),
      aboveBottomActionBar: true,
    );
  }
}
