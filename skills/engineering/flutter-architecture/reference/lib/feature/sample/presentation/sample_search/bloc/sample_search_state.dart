class SampleSearchState {
  /// What is typed in the keyword field. It becomes a query only when the
  /// user taps Search.
  final String text;

  SampleSearchState({this.text = ''});

  SampleSearchState copyWith({String? text}) {
    return SampleSearchState(text: text ?? this.text);
  }
}
