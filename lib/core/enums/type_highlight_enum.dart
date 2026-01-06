enum TypeHighlightEnum {
  pest(1),
  disease(2);

  final int value;

  const TypeHighlightEnum(this.value);

  static TypeHighlightEnum? fromValue(int v) {
    try {
      return TypeHighlightEnum.values.firstWhere((e) => e.value == v);
    } catch (_) {
      return null;
    }
  }
}
