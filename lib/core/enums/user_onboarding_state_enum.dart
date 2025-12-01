enum UserOnboardingStateEnum  {
  resgister(1),
  chooseUserType(2),
  interest(3),
  addFirstPlot(4),
  completed (5);

  final int value;

  const UserOnboardingStateEnum(this.value);

}
