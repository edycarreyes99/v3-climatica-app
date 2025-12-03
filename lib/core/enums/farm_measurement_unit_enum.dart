enum FarmMeasurementUnitEnum {
  hectare(1),
  block(2);

  final int value;

  const FarmMeasurementUnitEnum(this.value);

  static FarmMeasurementUnitEnum fromValue(int v) =>
      FarmMeasurementUnitEnum.values.firstWhere(
        (e) => e.value == v,
        orElse: () => FarmMeasurementUnitEnum.hectare,
      );
}
