/// What the Sample Edit sheet returns, on every way of closing it: whether
/// any save succeeded while it was open. The caller reloads what it shows
/// from the server when it did.
class SampleEditSheetResult {
  /// At least one save succeeded.
  const SampleEditSheetResult.changed() : isChanged = true;

  /// Closed without a successful save.
  const SampleEditSheetResult.unchanged() : isChanged = false;

  final bool isChanged;
}
