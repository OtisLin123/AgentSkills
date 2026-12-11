class SampleInviteCodeDto {
  /// The text the code stands for.
  final String code;

  SampleInviteCodeDto({required this.code});

  factory SampleInviteCodeDto.fromJson(Map<String, dynamic> json) =>
      SampleInviteCodeDto(code: json['code'] as String? ?? '');

  Map<String, dynamic> toJson() => {'code': code};
}
