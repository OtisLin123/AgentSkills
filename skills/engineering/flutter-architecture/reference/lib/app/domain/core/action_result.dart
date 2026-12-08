/// What an awaited Controller intent (a save, a reload) hands back to whoever
/// awaits it: the View for its own action, the Page when it coordinates.
///
/// On failure, [errorKey] is the i18n key from the converter's `message()`;
/// the caller shows it with `errorKey.tr(context)`.
class ActionResult {
  const ActionResult.success() : isSuccess = true, errorKey = '';
  const ActionResult.failure(this.errorKey) : isSuccess = false;

  final bool isSuccess;
  final String errorKey;
}
