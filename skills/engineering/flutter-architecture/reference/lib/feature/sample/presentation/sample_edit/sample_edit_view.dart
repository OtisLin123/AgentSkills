import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/widget/app_error_dialog.dart';
import 'package:flutter_example/widget/bottom_action_bar.dart';
import 'package:flutter_example/widget/loading_dialog.dart';
import 'bloc/sample_edit_bloc.dart';
import 'bloc/sample_edit_state.dart';
import 'sample_edit_controller.dart';
import 'widget/sample_edit_title_field.dart';

/// Edits one sample's title, with Save in a [BottomActionBar]. Reports a
/// successful save through [onSaved].
class SampleEditView extends StatelessWidget {
  const SampleEditView({
    super.key,
    required this.controller,
    required this.onSaved,
  });

  final SampleEditController controller;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleEditBloc, SampleEditState>(
      bloc: controller.bloc,
      builder: (context, state) {
        final item = state.item;
        if (item == null) {
          if (state.loadStatus == LoadStatus.failed) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.errorKey(state.error).tr(context)),
                  TextButton(
                    key: const Key('sample-edit-retry'),
                    onPressed: controller.retry,
                    child: Text('retry'.tr(context)),
                  ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                // Scrolls only when the form does not fit. Without a physics
                // of its own a vertical ListView always takes drags (and
                // bounces on iOS) even when everything fits, which also keeps
                // a sheet around it from being dragged down by its content
                // (R-VIEW-8).
                physics: const ScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  SampleEditTitleField(
                    textController: controller.titleController,
                    label: 'sample_edit_field_label'.tr(context),
                    onChanged: controller.changeTitle,
                  ),
                ],
              ),
            ),
            BottomActionBar(
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('sample-edit-save'),
                  onPressed: () => _onSaveTap(context),
                  child: Text('sample_edit_save'.tr(context)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Loading → await → close Loading → on success, hand the result out first.
  Future<void> _onSaveTap(BuildContext context) async {
    showLoadingDialog(context);
    final result = await controller.save();
    if (!context.mounted) return;
    closeLoadingDialog(context);
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
      return;
    }
    onSaved();
  }
}
