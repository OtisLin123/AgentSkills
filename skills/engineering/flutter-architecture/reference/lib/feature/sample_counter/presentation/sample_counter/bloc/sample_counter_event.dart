abstract class SampleCounterEvent {}

class SampleCounterAddEvent extends SampleCounterEvent {
  SampleCounterAddEvent({required this.value});
  final int value;
}

class SampleCounterMinusEvent extends SampleCounterEvent {
  SampleCounterMinusEvent({required this.value});
  final int value;
}
