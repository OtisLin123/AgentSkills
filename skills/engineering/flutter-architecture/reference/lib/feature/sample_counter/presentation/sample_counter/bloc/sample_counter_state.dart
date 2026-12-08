class SampleCounterState {
  SampleCounterState({required this.value});

  final int value;

  SampleCounterState copyWith({int? value}) {
    return SampleCounterState(value: value ?? this.value);
  }
}
