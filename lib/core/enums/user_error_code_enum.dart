enum UserErrorCodeEnum {
  userNotFound(1),
  userTypeMissingInRequest(2),
  userTypeNotAllowed(3),
  userDatabaseUpdateError(4),
  userPastureInterestNotFound(5),
  userCropInterestNotFound(6),
  userLivestockInterestNotFound(7),
  userOnboardingStateNotAllowed(8),
  userAlreadyExists(9),
  userPhoneNumberSame(10);

  final int value;
  const UserErrorCodeEnum(this.value);

  static UserErrorCodeEnum? fromValue(int? value) {
    if (value == null) return null;
    for (var enumValue in UserErrorCodeEnum.values) {
      if (enumValue.value == value) {
        return enumValue;
      }
    }
    return null;
  }
}
