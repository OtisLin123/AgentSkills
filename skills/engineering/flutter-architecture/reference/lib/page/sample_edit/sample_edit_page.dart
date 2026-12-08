import 'package:flutter/material.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_data.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_result_data.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_controller.dart';
import 'package:flutter_example/feature/sample/presentation/sample_edit/sample_edit_view.dart';
import 'package:flutter_example/router/app_navigator.dart';
import 'package:flutter_example/widget/app_confirm_dialog.dart';

class SampleEditPage extends StatefulWidget {
  const SampleEditPage({
    super.key,
    required this.create,
    required this.pageData,
  });

  final SampleEditController Function() create;
  final SampleEditPageData pageData;

  @override
  State<SampleEditPage> createState() => _SampleEditPageState();
}

class _SampleEditPageState extends State<SampleEditPage> {
  late final SampleEditController _controller = widget.create();

  @override
  void initState() {
    super.initState();
    _controller.init();
    _controller.load(widget.pageData.sampleId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('sample_edit_title'.tr(context))),
      body: SampleEditView(controller: _controller, onSaved: _onSaved),
    );
  }

  /// First write the result into the holder, then decide what follows.
  /// This Page shows a success dialog and leaves; another Page may stay.
  Future<void> _onSaved() async {
    final result = SampleEditPageResultData.saved(
      sampleId: widget.pageData.sampleId,
    );
    widget.pageData.holder.value = result;

    await AppConfirmDialog.show(
      context,
      content: 'sample_edit_saved'.tr(context),
      buttons: ConfirmButtons.gotIt,
    );
    if (!mounted) return;
    AppNavigator.closeSampleEdit(context, result);
  }
}
