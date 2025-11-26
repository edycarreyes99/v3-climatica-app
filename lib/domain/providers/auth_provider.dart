import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/domain/models/session_model.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';

class AuthProvider extends ChangeNotifier {
  final AuthController controller;
  final UserProvider userProvider;

  AuthProvider({required this.controller, required this.userProvider});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<bool> sendOtp(countryCode, phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      final SendOtpResponse response = await controller.sendOtp(
        countryCode: countryCode,
        phone: phone,
      );
      return response.success;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SessionModel?> verifyOtp({
    required String countryCode,
    required String phone,
    required String code,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final VerifyOtpResponse response = await controller.verifyOtp(
        countryCode: countryCode,
        phone: phone,
        code: code,
      );

      if (response.success) {
        final UserEntity newUser = UserEntity(
          userId: response.data!.userId,
          phoneNumber: phone,
          countryCode: countryCode,
          userTypeId: response.data!.userTypeId,
          userStateId: UserStatusEnum.verification.value,
          userOnboardingState: response.data!.userOnboardingState,
          languageId: response.data!.languageId,
          status: true,
          modified: false, // first time
        );

        await userProvider.insertUser(user: newUser);

        if (newUser.userOnboardingState ==
            UserOnboardingStateEnum.resgister.value) {
          await userProvider.updateUserOnboardingState(
            UserOnboardingStateEnum.chooseUserType.value,
          );
        }

        return response.data;
      }

      return null;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    notifyListeners();
  }
}
