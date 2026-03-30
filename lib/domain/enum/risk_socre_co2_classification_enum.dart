enum RiskScoreCo2ClassificationEnum {
  error(0),
  neutral(1),
  capture(2),
  emission(3);

  final int value;

  const RiskScoreCo2ClassificationEnum(this.value);

  factory RiskScoreCo2ClassificationEnum.fromValue(int value) {
    return RiskScoreCo2ClassificationEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RiskScoreCo2ClassificationEnum.error,
    );
  }
}
