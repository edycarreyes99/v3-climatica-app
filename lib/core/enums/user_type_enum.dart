enum UserTypeEnum {
  producer(1),
  advisorOrPromoter(2),
  unassigned(3);

  final int value;

  const UserTypeEnum(this.value);

  static UserTypeEnum fromValue(int v) => UserTypeEnum.values.firstWhere(
    (e) => e.value == v,
    orElse: () => UserTypeEnum.unassigned,
  );
}
