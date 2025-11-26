enum UserOnboardingStateEnum  {
  resgister(1),
  chooseUserType(2),
  interest(3),
  completed (4);

  final int value;

  const UserOnboardingStateEnum(this.value);

}
