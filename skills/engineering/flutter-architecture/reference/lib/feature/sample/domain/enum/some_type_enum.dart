enum SomeTypeEnum {
  type1(code: 'TYPE1'),
  type2(code: 'TYPE2');

  final String code;
  const SomeTypeEnum({required this.code});

  factory SomeTypeEnum.fromStr(String typeStr) {
    switch (typeStr) {
      case 'TYPE1':
        return SomeTypeEnum.type1;
      case 'TYPE2':
        return SomeTypeEnum.type2;
      default:
        throw ArgumentError('Invalid SomeTypeEnum: $typeStr');
    }
  }
}
