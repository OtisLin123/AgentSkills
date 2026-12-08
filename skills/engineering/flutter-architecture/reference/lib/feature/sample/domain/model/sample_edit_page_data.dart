import 'package:flutter_example/app/domain/core/result_holder.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_result_data.dart';

class SampleEditPageData {
  SampleEditPageData({required this.sampleId, required this.holder});

  final String sampleId;
  final ResultHolder<SampleEditPageResultData> holder;

  /// A cold deep link has no `extra`, so it gets a fresh holder nobody reads.
  factory SampleEditPageData.fromJson(Map<String, dynamic>? json) {
    return SampleEditPageData(
      sampleId: json?['sampleId'] as String? ?? '',
      holder:
          json?['holder'] as ResultHolder<SampleEditPageResultData>? ??
          ResultHolder<SampleEditPageResultData>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'sampleId': sampleId, 'holder': holder};
  }
}
