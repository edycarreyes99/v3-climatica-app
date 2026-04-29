enum SowingDatePriorityEnum {
  firstPriority(1),
  secondPriority(2),
  thirdPriority(3),
  priority4(4),
  priority5(5),
  noRain(6),
  noResultsFound(7);

  final int value;
  const SowingDatePriorityEnum(this.value);

  static SowingDatePriorityEnum fromValue(int value) {
    return SowingDatePriorityEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SowingDatePriorityEnum.noResultsFound,
    );
  }
}
