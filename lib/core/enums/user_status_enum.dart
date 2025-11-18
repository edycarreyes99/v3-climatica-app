enum UserStatusEnum {
  verification(1),
  active(2),
  suspended(3);

  final int value;

  const UserStatusEnum(this.value);

  static UserStatusEnum fromValue(int v) => UserStatusEnum.values.firstWhere(
    (e) => e.value == v,
    orElse: () => UserStatusEnum.verification,
  );
}
