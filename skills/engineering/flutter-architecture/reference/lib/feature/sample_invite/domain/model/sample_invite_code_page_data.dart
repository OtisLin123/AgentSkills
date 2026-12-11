import 'package:flutter_example/app/domain/core/result_holder.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_result_data.dart';

class SampleInviteCodePageData {
  SampleInviteCodePageData({required this.holder});

  final ResultHolder<SampleInviteCodePageResultData> holder;

  /// A cold deep link has no `extra`, so it gets a fresh holder nobody reads.
  factory SampleInviteCodePageData.fromJson(Map<String, dynamic>? json) {
    return SampleInviteCodePageData(
      holder:
          json?['holder'] as ResultHolder<SampleInviteCodePageResultData>? ??
          ResultHolder<SampleInviteCodePageResultData>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'holder': holder};
  }
}
