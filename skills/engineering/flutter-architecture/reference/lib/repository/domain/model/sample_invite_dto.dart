class SampleInviteDto {
  final String id;
  final String sampleId;
  final String title;
  final String fromName;

  /// The wire value of the invite's status (`PENDING`, `ACCEPTED`).
  final String status;

  SampleInviteDto({
    required this.id,
    required this.sampleId,
    required this.title,
    required this.fromName,
    required this.status,
  });

  factory SampleInviteDto.fromJson(Map<String, dynamic> json) =>
      SampleInviteDto(
        id: json['id'] as String? ?? '',
        sampleId: json['sampleId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        fromName: json['fromName'] as String? ?? '',
        status: json['status'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'sampleId': sampleId,
    'title': title,
    'fromName': fromName,
    'status': status,
  };
}
