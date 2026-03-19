import 'package:v3_climatica_app/core/enums/country_code_enum.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/auth_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/get_session_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/data/db/entities/country_service_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/country_service_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/session_model.dart';

class AuthService {
  final AuthController controller;
  final UserRepository userRepository;
  final CountryServiceRepository countryServiceRepository;

  AuthService({
    required this.controller,
    required this.userRepository,
    required this.countryServiceRepository,
  });

  /// Send OTP
  Future<bool> sendOtp({
    required int entryNumber,
    required String phone,
  }) async {
    final SendOtpResponse response = await controller.sendOtp(
      entryNumber: entryNumber,
      phone: phone,
    );
    return response.success;
  }

  /// Verify OTP
  Future<bool> verifyOtp({
    required int entryNumber,
    required String phone,
    required String code,
  }) async {
    final VerifyOtpResponse response = await controller.verifyOtp(
      entryNumber: entryNumber,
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
      firstName: sessionModel.firstName,
      lastName: sessionModel.lastName,
      phoneNumber: sessionModel.userName,
      userTypeId: sessionModel.userTypeId,
      userStateId: UserStatusEnum.verification.value,
      userOnboardingState: sessionModel.userOnboardingState,
      languageId: sessionModel.languageId,
      languageCode: sessionModel.languageCode,
      status: true,
      gender: sessionModel.gender,
      birthDate: sessionModel.birthDate.toString(),
      departmentId: sessionModel.departmentId,
      email: sessionModel.email,
      dpi: sessionModel.dpi,
      profileImageUrl: sessionModel.profileImageUrl,
      resilienceLevelId: sessionModel.resilienceLevelId,
      resilienceScore: sessionModel.resilienceScore,
      needsSync: false,
    );

    // Save user locally
    await userRepository.insert(newUser);
    final prefs = await AuthPreferences.getInstance();
    await prefs.saveSession(sessionModel.token);
    await prefs.saveLocale(sessionModel.languageCode);
    await prefs.setUserId(sessionModel.userId);
    await prefs.setCountryId(sessionModel.countryId);
    bool isGlobal = sessionModel.isoAlpha2Code.toUpperCase() != CountryCodeEnum.GT.value;
    await prefs.setIsGlobalAPP(isGlobal);


    //Save user service country
    List<CountryServiceEntity> countryServices = sessionModel.countryServices.map((e) {
      return CountryServiceEntity(
        serviceId: e.serviceId,
        name: e.name,
        nameKey: e.nameKey
      );
    }).toList();
    await countryServiceRepository.syncContryService(countryServices);

    return true;
  }
}
