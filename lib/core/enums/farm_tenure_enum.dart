enum FarmTenureEnum {
  owned(1),
  rented(2),
  borrowed(3);

  final int value;

  const FarmTenureEnum(this.value);

  static FarmTenureEnum fromValue(int v) => FarmTenureEnum.values.firstWhere(
    (e) => e.value == v,
    orElse: () => FarmTenureEnum.owned,
  );
}
