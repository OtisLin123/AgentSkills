import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_search_bloc.dart';
import 'bloc/sample_search_state.dart';
import 'sample_search_controller.dart';
import 'widget/sample_search_field.dart';

/// The keyword field with Search and Clear. Reports the typed text through
/// [onSearch] and a clear through [onClear]; it queries nothing itself.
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
    return BlocBuilder<SampleSearchBloc, SampleSearchState>(
      bloc: controller.bloc,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: SampleSearchField(
                  text: state.text,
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
      },
    );
  }
}
