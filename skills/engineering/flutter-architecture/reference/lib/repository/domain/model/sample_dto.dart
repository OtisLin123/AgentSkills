class SampleDto {
  final String id;
  final String title;
  final String someType;

  SampleDto({required this.id, required this.title, required this.someType});

  factory SampleDto.fromJson(Map<String, dynamic> json) => SampleDto(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    someType: json['someType'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'someType': someType,
  };

  SampleDto copyWith({String? id, String? title, String? someType}) =>
      SampleDto(
        id: id ?? this.id,
        title: title ?? this.title,
        someType: someType ?? this.someType,
      );
}
