import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/domain/core/load_status.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_list_bloc.dart';
import 'bloc/sample_list_state.dart';
import 'sample_list_controller.dart';

/// Shows the sample list, with its loading, failure and empty states.
/// Reports a tapped item through [onItemTap], and an item's edit button
/// through [onEditTap]. The edit button exists only so the reference can show
/// the Sample Edit sheet next to the Sample Edit Page (see SamplePage); a
/// real list adds one only when the design has it.
class SampleListView extends StatelessWidget {
  const SampleListView({
    super.key,
    required this.controller,
    required this.onItemTap,
    required this.onEditTap,
  });

  final SampleListController controller;
  final ValueChanged<String> onItemTap;
  final ValueChanged<String> onEditTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleListBloc, SampleListState>(
      bloc: controller.bloc,
      builder: (context, state) {
        if (state.loadStatus == LoadStatus.failed) {
          // A fixed heading the View owns (the design's own words), then
          // the reason, which comes from the converter (R-CTRL-5).
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'sample_list_load_failed'.tr(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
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
        // A spinner only while nothing has loaded yet: a reload keeps what
        // is on screen.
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
              trailing: IconButton(
                key: Key('sample-item-edit-${item.id}'),
                tooltip: 'sample_list_edit'.tr(context),
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => onEditTap(item.id),
              ),
            );
          },
        );
      },
    );
  }
}
