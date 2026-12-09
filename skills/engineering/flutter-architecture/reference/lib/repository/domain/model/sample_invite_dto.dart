class SampleInviteDto {
  final String id;
  final String sampleId;
  final String title;
  final String fromName;

  SampleInviteDto({
    required this.id,
    required this.sampleId,
    required this.title,
    required this.fromName,
  });

  factory SampleInviteDto.fromJson(Map<String, dynamic> json) =>
      SampleInviteDto(
        id: json['id'] as String? ?? '',
        sampleId: json['sampleId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        fromName: json['fromName'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'sampleId': sampleId,
    'title': title,
    'fromName': fromName,
  };
}
