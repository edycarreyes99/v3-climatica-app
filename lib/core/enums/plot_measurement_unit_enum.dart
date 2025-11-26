enum PlotMeasurementUnitEnum {
  hectare(1),
  block(2);

  final int value;

  const PlotMeasurementUnitEnum(this.value);

  static PlotMeasurementUnitEnum fromValue(int v) =>
      PlotMeasurementUnitEnum.values.firstWhere(
        (e) => e.value == v,
        orElse: () => PlotMeasurementUnitEnum.hectare,
      );
}
