import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_detail_bloc.dart';
import 'bloc/sample_detail_state.dart';
import 'sample_detail_controller.dart';

/// Shows one sample, or a placeholder when nothing is selected.
/// Reports the edit button through [onEditTap].
class SampleDetailView extends StatelessWidget {
  const SampleDetailView({
    super.key,
    required this.controller,
    required this.onEditTap,
  });

  final SampleDetailController controller;
  final ValueChanged<String> onEditTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleDetailBloc, SampleDetailState>(
      bloc: controller.bloc,
      builder: (context, state) {
        if (!state.hasSelection) {
          return Center(child: Text('sample_detail_placeholder'.tr(context)));
        }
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
        final item = state.item;
        if (item == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                key: const Key('sample-detail-title'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(item.someType.code),
              TextButton(
                onPressed: () => onEditTap(item.id),
                child: Text('sample_detail_edit'.tr(context)),
              ),
            ],
          ),
        );
      },
    );
  }
}
