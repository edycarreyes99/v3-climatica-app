enum UserOnboardingStateEnum  {
  resgister(1),
  chooseUserType(2),
  interest(3),
  addFirstFarm(4),
  completed (5);

  final int value;

  const UserOnboardingStateEnum(this.value);

}
