import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_status_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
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
        final UserEntity? userFound = await userProvider.getUserById(
          userId: response.data!.userId,
        );

        if (userFound == null) {
          print('user not found insertint new one');
          final UserEntity newUser = UserEntity(
            userId: response.data!.userId,
            phoneNumber: phone,
            countryCode: countryCode,
            userType: UserTypeEnum.unassigned,
            userStateId: UserStatusEnum.verification,
            status: true,
          );

          await userProvider.insertUser(user: newUser);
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
