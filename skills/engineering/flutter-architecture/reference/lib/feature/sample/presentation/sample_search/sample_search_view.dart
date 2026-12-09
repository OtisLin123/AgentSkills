import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'sample_search_controller.dart';
import 'widget/sample_search_field.dart';

/// The keyword field with Search and Clear. Reports the typed text through
/// [onSearch] and a clear through [onClear]; it queries nothing itself.
///
/// Nothing here is drawn from state: the field shows the Controller's
/// editing buffer, so there is no BlocBuilder.
class SampleSearchView extends StatelessWidget {
  const SampleSearchView({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onClear,
  });

  final SampleSearchController controller;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SampleSearchField(
              textController: controller.textController,
              focusNode: controller.focusNode,
              hint: 'sample_search_hint'.tr(context),
              onChanged: controller.changeText,
            ),
          ),
          TextButton(
            onPressed: () => onSearch(controller.text),
            child: Text('sample_search_button'.tr(context)),
          ),
          TextButton(
            onPressed: onClear,
            child: Text('sample_search_clear'.tr(context)),
          ),
        ],
      ),
    );
  }
}
