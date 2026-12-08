import 'package:flutter_example/app/domain/core/result_holder.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_result_data.dart';

class SampleCounterPageData {
  SampleCounterPageData({required this.holder});

  final ResultHolder<SampleCounterPageResultData> holder;

  factory SampleCounterPageData.fromJson(Map<String, dynamic>? json) {
    return SampleCounterPageData(
      holder:
          json?['holder'] as ResultHolder<SampleCounterPageResultData>? ??
          ResultHolder<SampleCounterPageResultData>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'holder': holder};
  }
}
