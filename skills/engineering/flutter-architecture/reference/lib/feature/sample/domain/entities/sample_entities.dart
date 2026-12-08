import 'package:flutter_example/feature/sample/domain/enum/some_type_enum.dart';

class SampleEntities {
  final String id;
  final String title;
  final SomeTypeEnum someType;

  SampleEntities({
    required this.id,
    required this.title,
    required this.someType,
  });
}
