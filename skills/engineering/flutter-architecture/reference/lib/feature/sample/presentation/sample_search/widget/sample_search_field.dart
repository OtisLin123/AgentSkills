import 'package:flutter/material.dart';

/// Leaf widget: owns the editing buffer and forwards every change.
/// The text itself lives in the BLoC.
class SampleSearchField extends StatefulWidget {
  const SampleSearchField({
    super.key,
    required this.text,
    required this.hint,
    required this.onChanged,
  });

  final String text;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<SampleSearchField> createState() => _SampleSearchFieldState();
}

class _SampleSearchFieldState extends State<SampleSearchField> {
  late final TextEditingController _textController = TextEditingController(
    text: widget.text,
  );

  /// Follows a change of [SampleSearchField.text] that did not come from
  /// typing, such as Clear. Typing reaches [SampleSearchField.text] too, a
  /// frame later, when the buffer already holds it: writing it back would
  /// move the cursor to the end, break an IME composition, and drop what was
  /// typed meanwhile. A rebuild that does not change the text is ignored, so
  /// a lagging value never overwrites the buffer.
  @override
  void didUpdateWidget(SampleSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text && widget.text != _textController.text) {
      _textController.text = widget.text;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('sample-search-field'),
      controller: _textController,
      decoration: InputDecoration(hintText: widget.hint),
      onChanged: widget.onChanged,
    );
  }
}
