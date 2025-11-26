enum PlotTenureEnum {
  owned(1),
  rented(2),
  borrowed(3);

  final int value;

  const PlotTenureEnum(this.value);

  static PlotTenureEnum fromValue(int v) => PlotTenureEnum.values.firstWhere(
    (e) => e.value == v,
    orElse: () => PlotTenureEnum.owned,
  );
}
