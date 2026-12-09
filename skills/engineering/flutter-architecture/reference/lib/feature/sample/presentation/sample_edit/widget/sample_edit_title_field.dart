import 'package:flutter/material.dart';

/// Leaf widget: shows the Controller's editing buffer and forwards every
/// change. The title itself lives in the BLoC; the [textController] belongs
/// to the module Controller (R-CTRL-8).
class SampleEditTitleField extends StatelessWidget {
  const SampleEditTitleField({
    super.key,
    required this.textController,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController? textController;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('sample-edit-title'),
      controller: textController,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }
}
