/// What an awaited Controller intent (a save, a submit) hands back to its View.
///
/// On failure, [errorKey] is the i18n key from the converter's `message()`;
/// the View shows it with `errorKey.tr(context)`.
class ActionResult {
  const ActionResult.success() : isSuccess = true, errorKey = '';
  const ActionResult.failure(this.errorKey) : isSuccess = false;

  final bool isSuccess;
  final String errorKey;
}
