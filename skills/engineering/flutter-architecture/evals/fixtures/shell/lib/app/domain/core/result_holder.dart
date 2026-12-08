/// Created by `AppNavigator` for each push of a Page that returns a result,
/// and handed to that Page through its PageData.
///
/// The Page writes its current result here as soon as it changes. When the
/// push completes with `null` (Android back, iOS swipe back), `AppNavigator`
/// returns [value], or the Page's declared back value when [value] is empty.
class ResultHolder<T> {
  T? value;
}
