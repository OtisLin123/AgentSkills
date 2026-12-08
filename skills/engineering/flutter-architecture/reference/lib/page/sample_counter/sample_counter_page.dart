import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_data.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_result_data.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/sample_counter_controller.dart';
import 'package:flutter_example/feature/sample_counter/presentation/sample_counter/sample_counter_view.dart';

class SampleCounterPage extends StatefulWidget {
  const SampleCounterPage({
    super.key,
    required this.create,
    required this.pageData,
  });

  final SampleCounterController Function() create;
  final SampleCounterPageData pageData;

  @override
  State<StatefulWidget> createState() => _SampleCounterPageState();
}

class _SampleCounterPageState extends State<SampleCounterPage> {
  late final SampleCounterController _controller = widget.create();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Runs after the route was popped by any way of leaving: the AppBar back
  /// button, Android back, iOS swipe back. `canPop` stays true, so native
  /// swipe back keeps working; this only listens.
  void _onPopped(bool didPop, Object? result) {
    if (!didPop) return;
    widget.pageData.holder.value = SampleCounterPageResultData(
      value: _controller.getValue(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: _onPopped,
      child: Scaffold(
        appBar: AppBar(title: Text('sample_counter_title'.tr(context))),
        body: SampleCounterView(controller: _controller),
      ),
    );
  }
}
