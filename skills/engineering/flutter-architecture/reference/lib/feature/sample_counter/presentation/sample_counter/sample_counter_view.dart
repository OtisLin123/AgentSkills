import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'bloc/sample_counter_bloc.dart';
import 'bloc/sample_counter_state.dart';
import 'sample_counter_controller.dart';

class SampleCounterView extends StatelessWidget {
  const SampleCounterView({super.key, required this.controller});

  final SampleCounterController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SampleCounterBloc, SampleCounterState>(
      bloc: controller.bloc,
      builder: (context, state) {
        return Column(
          children: [
            Text(
              state.value.toString(),
              key: const Key('sample-counter-value'),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: controller.minus,
                  child: Text('sample_counter_minus'.tr(context)),
                ),
                TextButton(
                  onPressed: controller.add,
                  child: Text('sample_counter_add'.tr(context)),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
