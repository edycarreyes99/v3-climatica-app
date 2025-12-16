enum GenderEnum {
  male('M'),
  female('F');

  final String value;

  const GenderEnum(this.value);

  static GenderEnum? fromValue(String? value) {
    try {
      return GenderEnum.values.firstWhere((e) => e.value == value);
    } catch (_) {
      return null;
    }
  }
}
