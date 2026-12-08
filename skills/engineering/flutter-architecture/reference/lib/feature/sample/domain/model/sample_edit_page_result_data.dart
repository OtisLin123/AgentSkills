/// What the sample editor returns, on every way of leaving it.
class SampleEditPageResultData {
  const SampleEditPageResultData.saved({required this.sampleId})
    : isSaved = true;

  /// Plain back without saving.
  const SampleEditPageResultData.unchanged() : isSaved = false, sampleId = '';

  final bool isSaved;
  final String sampleId;
}
