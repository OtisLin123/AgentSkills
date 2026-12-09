import 'package:flutter/material.dart';

/// Leaf widget: shows the Controller's editing buffer and forwards every
/// change. The text itself lives in the BLoC; the [textController] and
/// [focusNode] belong to the module Controller (R-CTRL-8).
class SampleSearchField extends StatelessWidget {
  const SampleSearchField({
    super.key,
    required this.textController,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController textController;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('sample-search-field'),
      controller: textController,
      focusNode: focusNode,
      decoration: InputDecoration(hintText: hint),
      // Search text is names and IDs, not words: no autocorrect.
      autocorrect: false,
      enableSuggestions: false,
      onChanged: onChanged,
    );
  }
}
