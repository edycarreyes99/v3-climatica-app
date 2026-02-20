import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/profile_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_phone_number_item_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class ProfileService {
  final ProfileController profileController;
  final UserRepository userRepository;
  final AuthPreferences authPreferences;

  ProfileService({
    required this.profileController,
    required this.userRepository,
    required this.authPreferences,
  });

  /// Updates the user's phone number after OTP verification.
  Future<bool> updateUserPhoneNumber(String newPhone) async {
    final isOnline = await NetworkUtil.hasConnection();
    if (!isOnline) {
      return false;
    }

    try {
      final UpdatePhoneNumberItemResponse response =
          await profileController.updatePhoneNumber(phoneNumber: newPhone);

      if (response.success && response.data) {
        // Update phone number in local database
        final userId = authPreferences.getUserId();
        if (userId != null) {
          final currentUserEntity = await userRepository.getById(userId);
          if (currentUserEntity != null) {
            final updatedEntity = UserEntity(
              userId: currentUserEntity.userId,
              firstName: currentUserEntity.firstName,
              lastName: currentUserEntity.lastName,
              phoneNumber: newPhone,
              userTypeId: currentUserEntity.userTypeId,
              userStateId: currentUserEntity.userStateId,
              userOnboardingState: currentUserEntity.userOnboardingState,
              languageId: currentUserEntity.languageId,
              languageCode: currentUserEntity.languageCode,
              status: currentUserEntity.status,
              gender: currentUserEntity.gender,
              birthDate: currentUserEntity.birthDate,
              departmentId: currentUserEntity.departmentId,
              email: currentUserEntity.email,
              dpi: currentUserEntity.dpi,
              profileImageUrl: currentUserEntity.profileImageUrl,
              needsSync: false,
            );
            await userRepository.updateProfile(updatedEntity);
          }
        }
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
