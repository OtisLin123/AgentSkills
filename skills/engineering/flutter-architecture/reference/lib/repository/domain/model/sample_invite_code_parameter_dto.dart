class SampleInviteCodeParameterDto {
  /// The tag of the user whose invite code it is.
  final String fromTag;

  SampleInviteCodeParameterDto({required this.fromTag});

  factory SampleInviteCodeParameterDto.fromJson(Map<String, dynamic> json) =>
      SampleInviteCodeParameterDto(fromTag: json['fromTag'] as String? ?? '');

  Map<String, dynamic> toJson() => {'fromTag': fromTag};
}
