import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/get_session_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/data/db/entities/service_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/service_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/session_model.dart';

class AuthService {
  final AuthController controller;
  final UserRepository userRepository;
  final ServiceRepository serviceRepository;

  AuthService({
    required this.controller,
    required this.userRepository,
    required this.serviceRepository,
  });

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
  Future<bool> verifyOtp({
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
      return false;
    }

    //Update session token
    return saveUserSession(sessionModel: response.data!);
  }

  Future<bool> refreshUserSession() async {
    try {
      final GetSessionResponse response = await controller.getSession();

      if (!response.success || response.data == null) {
        return false;
      }
      //Update session token
      return saveUserSession(sessionModel: response.data!);
    } catch (_) {
      return false;
    }
  }

  Future<bool> saveUserSession({required SessionModel sessionModel}) async {
    // Build User Entity
    final UserEntity newUser = UserEntity(
      userId: sessionModel.userId,
      name: sessionModel.name,
      phoneNumber: sessionModel.phoneNumber,
      userTypeId: sessionModel.userTypeId,
      userStateId: UserStatusEnum.verification.value,
      userOnboardingState: sessionModel.userOnboardingState,
      languageId: sessionModel.languageId,
      languageCode: sessionModel.languageCode,
      status: true,
    );

    // Save user locally
    await userRepository.insert(newUser);
    final prefs = await AuthPreferences.getInstance();
    await prefs.saveSession(sessionModel.token);
    await prefs.saveLocale(sessionModel.languageCode);
    await prefs.setUserId(sessionModel.userId);

    //Save user service country
    List<ServiceEntity> serviceList = sessionModel.serviceList.map((e) {
      return ServiceEntity(
        serviceId: e.serviceId,
        name: e.name,
        nameKey: e.nameKey,
        status: e.status,
      );
    }).toList();
    await serviceRepository.syncService(serviceList);

    // Return Session Model
    return true;
  }
}
