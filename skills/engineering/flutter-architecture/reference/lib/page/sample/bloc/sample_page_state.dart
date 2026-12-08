class SamplePageState {
  /// The selected item, shared by the list (highlight) and the detail.
  final String? selectedId;

  SamplePageState({this.selectedId});

  SamplePageState copyWith({String? Function()? selectedId}) {
    return SamplePageState(
      selectedId: selectedId != null ? selectedId() : this.selectedId,
    );
  }
}
