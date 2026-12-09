import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample_invite/domain/entities/sample_invite_entities.dart';
import 'package:flutter_example/widget/app_confirm_dialog.dart';
import 'package:flutter_example/widget/app_error_dialog.dart';
import 'package:flutter_example/widget/loading_dialog.dart';
import 'bloc/sample_invite_list_bloc.dart';
import 'bloc/sample_invite_list_state.dart';
import 'sample_invite_list_controller.dart';

/// Shows the invites the user received, with their loading, failure and empty
/// states, and accepts or declines one. Reports a tapped invite's sample
/// through [onInviteTap], and a done write through [onAccepted] /
/// [onDeclined] with the invite's title.
class SampleInviteListView extends StatelessWidget {
  const SampleInviteListView({
    super.key,
    required this.controller,
    required this.onInviteTap,
    required this.onAccepted,
    required this.onDeclined,
  });

  final SampleInviteListController controller;
  final ValueChanged<String> onInviteTap;
  final ValueChanged<String> onAccepted;
  final ValueChanged<String> onDeclined;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleInviteListBloc, SampleInviteListState>(
      bloc: controller.bloc,
      builder: (context, state) {
        if (state.loadStatus == LoadStatus.failed) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.errorKey(state.error).tr(context)),
                TextButton(
                  onPressed: controller.retry,
                  child: Text('retry'.tr(context)),
                ),
              ],
            ),
          );
        }
        if (state.isEmpty) {
          return Center(child: Text('sample_invite_empty'.tr(context)));
        }
        if (state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        // The flows below run on this context, not the row's: a done write
        // takes the row off the list.
        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (_, index) {
            final item = state.items[index];
            return ListTile(
              key: Key('sample-invite-item-${item.id}'),
              title: Text(item.title),
              subtitle: Text(
                'sample_invite_from'.tr(context).re([item.fromName]),
              ),
              onTap: () => onInviteTap(item.sampleId),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: Key('sample-invite-decline-${item.id}'),
                    onPressed: () => _onDeclineTap(context, item),
                    child: Text('sample_invite_decline'.tr(context)),
                  ),
                  TextButton(
                    key: Key('sample-invite-accept-${item.id}'),
                    onPressed: () => _onAcceptTap(context, item),
                    child: Text('sample_invite_accept'.tr(context)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// No confirm: Loading → await → close Loading → on success, hand the
  /// result out first.
  Future<void> _onAcceptTap(
    BuildContext context,
    SampleInviteEntities item,
  ) async {
    showLoadingDialog(context);
    final result = await controller.accept(item.id);
    if (!context.mounted) return;
    closeLoadingDialog(context);
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
      return;
    }
    onAccepted(item.title);
  }

  /// Confirm first; dismissing it does nothing. Then the same flow as
  /// accept.
  Future<void> _onDeclineTap(
    BuildContext context,
    SampleInviteEntities item,
  ) async {
    final action = await AppConfirmDialog.show(
      context,
      content: 'sample_invite_decline_confirm'.tr(context).re([item.title]),
      buttons: ConfirmButtons.cancelConfirm,
    );
    if (action != ConfirmAction.confirm || !context.mounted) return;
    showLoadingDialog(context);
    final result = await controller.decline(item.id);
    if (!context.mounted) return;
    closeLoadingDialog(context);
    if (!result.isSuccess) {
      AppErrorDialog.show(context, message: result.errorKey.tr(context));
      return;
    }
    onDeclined(item.title);
  }
}
