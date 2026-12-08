abstract class SampleSearchEvent {}

/// The keyword field changed.
class SampleSearchTextChangeEvent extends SampleSearchEvent {
  final String text;

  SampleSearchTextChangeEvent({required this.text});
}

/// Empty the keyword field.
class SampleSearchClearEvent extends SampleSearchEvent {}
