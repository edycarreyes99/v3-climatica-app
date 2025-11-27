import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/domain/models/session_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';

class AuthService {
  final AuthController controller;
  final UserService userService;

  AuthService({required this.controller, required this.userService});

  /// Send OTP
  Future<bool> sendOtp({
    required String countryCode,
    required String phone,
  }) async {
    final SendOtpResponse response = await controller.sendOtp(
      countryCode: countryCode,
      phone: phone,
    );
    return response.success;
  }

  /// Verify OTP
  Future<SessionModel?> verifyOtp({
    required String countryCode,
    required String phone,
    required String code,
  }) async {
    final VerifyOtpResponse response = await controller.verifyOtp(
      countryCode: countryCode,
      phone: phone,
      code: code,
    );

    if (!response.success || response.data == null) {
      return null;
    }

    // Build User Entity
    final UserEntity newUser = UserEntity(
      userId: response.data!.userId,
      phoneNumber: phone,
      countryCode: countryCode,
      userTypeId: response.data!.userTypeId,
      userStateId: UserStatusEnum.verification.value,
      userOnboardingState: response.data!.userOnboardingState,
      languageId: response.data!.languageId,
      status: true,
      modified: false, // first login
    );

    // Save user locally
    await userService.insertUser(newUser);

    // Auto-advance onboarding if needed
    if (newUser.userOnboardingState ==
        UserOnboardingStateEnum.resgister.value) {
      await userService.updateUserOnboardingState(
        UserOnboardingStateEnum.chooseUserType.value,
      );
    }

    // Return Session Model
    return response.data;
  }

}
