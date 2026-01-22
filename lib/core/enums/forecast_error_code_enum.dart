enum ForecastErrorCodeEnum {
  noDataTenDayFound(4),
  noDataThreeMonthFound(5);

  final int value;
  const ForecastErrorCodeEnum(this.value);
}
