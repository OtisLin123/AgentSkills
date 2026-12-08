import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_list_bloc.dart';
import 'bloc/sample_list_state.dart';
import 'sample_list_controller.dart';

/// Shows the sample list, with its loading, failure and empty states.
/// Reports a tapped item through [onItemTap].
class SampleListView extends StatelessWidget {
  const SampleListView({
    super.key,
    required this.controller,
    required this.onItemTap,
  });

  final SampleListController controller;
  final ValueChanged<String> onItemTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleListBloc, SampleListState>(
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
          return Center(child: Text('sample_list_empty'.tr(context)));
        }
        if (state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (context, index) {
            final item = state.items[index];
            return ListTile(
              key: Key('sample-item-${item.id}'),
              title: Text(item.title),
              selected: item.id == state.selectedId,
              onTap: () => onItemTap(item.id),
            );
          },
        );
      },
    );
  }
}
