abstract class SamplePageEvent {}

class SamplePageSelectEvent extends SamplePageEvent {
  final String? id;

  SamplePageSelectEvent({required this.id});
}
