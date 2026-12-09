/// A category the server sends as a string. Every enum read from the server
/// has [unknown]: a value this app version does not know (the server added
/// one later) becomes [unknown] instead of throwing, and the UI shows the
/// item without anything that depends on its type.
enum SomeTypeEnum {
  type1(code: 'TYPE1'),
  type2(code: 'TYPE2'),
  unknown(code: '');

  final String code;
  const SomeTypeEnum({required this.code});

  factory SomeTypeEnum.fromStr(String typeStr) {
    switch (typeStr) {
      case 'TYPE1':
        return SomeTypeEnum.type1;
      case 'TYPE2':
        return SomeTypeEnum.type2;
      default:
        return SomeTypeEnum.unknown;
    }
  }
}
