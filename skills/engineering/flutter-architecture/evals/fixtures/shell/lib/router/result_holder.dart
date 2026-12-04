/// Handed to a pushed Page through its PageData (R-NAV-7).
///
/// The Page writes its current result here whenever it changes. When the push
/// completes with `null` (system back, swipe back), `AppNavigator` returns
/// [value], or the Page's declared back value when [value] is also empty.
class ResultHolder<T> {
  T? value;
}
