enum UserOnboardingStepEnum  {
  loggedIn(1),
  chooseUserType(2),
  interest(3),
  completed (4);

  final int value;

  const UserOnboardingStepEnum(this.value);

}
