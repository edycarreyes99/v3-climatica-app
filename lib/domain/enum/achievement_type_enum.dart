/// Defines events.
enum AchievementTypeEnum {
  progress(1),
  streak(2),
  action(3);

  final int value;

  const AchievementTypeEnum(this.value);

  static AchievementTypeEnum fromValue(int value) {
    return AchievementTypeEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => AchievementTypeEnum.progress,
    );
  }
}
