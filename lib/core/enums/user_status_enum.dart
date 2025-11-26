enum UserStatusEnum {
  verification(1),
  active(2),
  suspended(3);

  final int value;

  const UserStatusEnum(this.value);
}
