import 'package:flutter/material.dart';

/// Leaf widget: owns the editing buffer and forwards every change.
/// The title itself lives in the BLoC.
class SampleEditTitleField extends StatefulWidget {
  const SampleEditTitleField({
    super.key,
    required this.initialText,
    required this.label,
    required this.onChanged,
  });

  final String initialText;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  State<SampleEditTitleField> createState() => _SampleEditTitleFieldState();
}

class _SampleEditTitleFieldState extends State<SampleEditTitleField> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('sample-edit-title'),
      controller: _textController,
      decoration: InputDecoration(labelText: widget.label),
      onChanged: widget.onChanged,
    );
  }
}
