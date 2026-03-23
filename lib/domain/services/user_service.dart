import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/helpers/register_event_helper.dart';
import 'package:v3_climatica_app/domain/models/register_event_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_to_new_phone_number_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_for_new_phone_number_response.dart';

class UserService {
  final UserRepository userRepository;
  final UserController userController;
  final UserCropRepository userCropRepository;
  final UserLivestockRepository userLivestockRepository;
  final UserPastureRepository userPastureRepository;
  final AuthPreferences authPreferences;
  final EventRepository eventRepository;

  UserService({
    required this.userRepository,
    required this.userController,
    required this.userCropRepository,
    required this.userLivestockRepository,
    required this.userPastureRepository,
    required this.authPreferences,
    required this.eventRepository,
  });

  /// Inserts a new user into the local database.
  Future<void> insertUser(UserEntity user) {
    return userRepository.insert(user);
  }

  /// Retrieves the onboarding state of the authenticated user.
  Future<UserModel> getUser() async {
    final userId = authPreferences.getUserId();
    if (userId == null) throw Exception("User ID not found");

    UserEntity userEntity = (await userRepository.getById(userId))!;

    return UserModel(
      userId: userEntity.userId,
      firstName: userEntity.firstName,
      lastName: userEntity.lastName,
      userOnboardingState: userEntity.userOnboardingState,
      phoneNumber: userEntity.phoneNumber,
      userTypeId: userEntity.userTypeId,
      gender: userEntity.gender,
      birthDate: userEntity.birthDate,
      departmentId: userEntity.departmentId,
      email: userEntity.email,
      dpi: userEntity.dpi,
      profileImageUrl: userEntity.profileImageUrl,
      resilienceLevelId: userEntity.resilienceLevelId,
      resilienceScore: userEntity.resilienceScore,
    );
  }

  /// Retrieves the onboarding state of the authenticated user.
  Future<int?> getUserOnboardingState() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return null;

    return await userRepository.getUserOnboardingState(userId);
  }

  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = p.join(
      dir.path,
      "temp_${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 85,
      format: CompressFormat.jpeg,
    );
    return File(result!.path);
  }

  Future<String?> _saveImageToDisk(File image) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final extension = p.extension(image.path);
      final fileName =
          'profile_offline_${authPreferences.getUserId()}_${DateTime.now().millisecondsSinceEpoch}$extension';
      final savedImage = await image.copy(p.join(directory.path, fileName));
      return savedImage.path;
    } catch (e) {
      return null;
    }
  }

  Future<void> saveUserLocally(
    UserModel userModel, {
    File? imageFile,
    String? cdnUrl,
    required bool needsSync,
  }) async {
    String? finalImagePath = userModel.profileImageUrl;

    if (cdnUrl != null) {
      finalImagePath = cdnUrl;
    } else if (imageFile != null) {
      if (!imageFile.path.startsWith('http')) {
        finalImagePath = await _saveImageToDisk(imageFile);
      }
    }

    final currentUserEntity = await userRepository.getById(userModel.userId);
    if (currentUserEntity == null) return;

    final updatedEntity = UserEntity(
      userId: currentUserEntity.userId,
      firstName: userModel.firstName,
      lastName: userModel.lastName,
      gender: userModel.gender,
      birthDate: userModel.birthDate.toString(),
      departmentId: userModel.departmentId,
      email: userModel.email,
      dpi: userModel.dpi,
      profileImageUrl: finalImagePath,
      needsSync: needsSync,
      phoneNumber: currentUserEntity.phoneNumber,
      userTypeId: currentUserEntity.userTypeId,
      userStateId: currentUserEntity.userStateId,
      userOnboardingState: currentUserEntity.userOnboardingState,
      languageId: currentUserEntity.languageId,
      languageCode: currentUserEntity.languageCode,
      status: currentUserEntity.status,
      resilienceLevelId: userModel.resilienceLevelId,
      resilienceScore: userModel.resilienceScore,
    );

    await userRepository.updateProfile(updatedEntity);
  }

  Future<bool> updateProfile(UserModel userModel, {File? image}) async {
    final isOnline = await NetworkUtil.hasConnection();

    if (!isOnline) {
      await saveUserLocally(userModel, imageFile: image, needsSync: true);
      return true;
    }

    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    try {
      String? finalCdnUrl = userModel.profileImageUrl;

      if (image != null) {
        File compressedImage = await _compressImage(image);
        final uploadResponse = await userController.uploadImageToCdn(
          compressedImage,
        );

        if (uploadResponse.field != null) {
          final cdnBaseUrl = dotenv.env['CDN_BASE_URL']!;
          finalCdnUrl = '$cdnBaseUrl${uploadResponse.field}';
        } else {
          throw Exception("Failed to upload image to CDN");
        }
      }

      final response = await userController.updateUserProfile(
        firstName: userModel.firstName,
        lastName: userModel.lastName,
        gender: userModel.gender,
        birthDate: userModel.birthDate,
        departmentId: userModel.departmentId,
        email: userModel.email,
        dpi: userModel.dpi,
        profileImageUrl: finalCdnUrl,
      );

      if (response.success) {
        RegisterEventResult eventResult = RegisterEventHelper.mapToEntities(
          response.data,
          userId,
        );
        eventRepository.registerEvent(
          eventResult.userAchievementEvents,
          eventResult.userAchievements,
        );

        await saveUserLocally(userModel, cdnUrl: finalCdnUrl, needsSync: false);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateUserInformation(
    int userTypeId,
    int userOnboardingState, {
    int? resilienceLevelId,
    int? resilienceScore,
  }) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    final user = await userRepository.getById(userId);
    if (user == null) return false;

    // Only sync if user is marked as modified
    if (await NetworkUtil.hasConnection()) {
      final currentUser = await getUser();

      final response = await userController.updateUserInformation(
        userTypeId: userTypeId,
        userOnboardingState: userOnboardingState,
        resilienceLevelId: resilienceLevelId ?? currentUser.resilienceLevelId,
        resilienceScore: resilienceScore ?? currentUser.resilienceScore,
      );

      if (!response.success) return false;

      await userRepository.updateUserInformation(
        userId,
        userTypeId,
        userOnboardingState,
        resilienceLevelId ?? currentUser.resilienceLevelId,
        resilienceScore ?? currentUser.resilienceScore,
      );
    } else {
      return false;
    }

    return true;
  }

  /// Sends all user interest selections (crops, livestock, pasture) to the API.
  Future<bool> updateUserInterest(bool updateFavorite) async {
    if (!await NetworkUtil.hasConnection()) {
      return false;
    }

    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    // Load selections from local DB
    final cropIds = await userCropRepository.getAll().then(
      (list) => list.map((e) => e.cropId).toList(),
    );

    final livestockIds = await userLivestockRepository.getAll().then(
      (list) => list.map((e) => e.livestockId).toList(),
    );

    final pastureIds = await userPastureRepository.getAll().then(
      (list) => list.map((e) => e.pastureId).toList(),
    );

    final response = await userController.updateUserInterest(
      updateFavorite: updateFavorite,
      cropIds: cropIds,
      livestockIds: livestockIds,
      pastureIds: pastureIds,
    );

    if (response.success) {
      RegisterEventResult eventResult = RegisterEventHelper.mapToEntities(
        response.data,
        userId,
      );
      eventRepository.registerEvent(
        eventResult.userAchievementEvents,
        eventResult.userAchievements,
      );
    }

    if (updateFavorite) {
      await userRepository.updateUserFavorite(
        userId,
        cropIds,
        livestockIds,
        pastureIds,
      );
    }

    return response.success;
  }

  Future<bool> updateUserPhoneNumber(String newPhone) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId != null) {
        await userRepository.updatePhoneNumber(userId, newPhone);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<SendOtpToNewPhoneNumberResponse?> sendOtpToNewPhoneNumber({
    required String newPhone,
  }) async {
    try {
      final SendOtpToNewPhoneNumberResponse response = await userController
          .sendOtpToNewPhoneNumber(newPhoneNumber: newPhone);
      return response;
    } catch (_) {
      return null;
    }
  }

  Future<bool> verifyOtpForNewPhoneNumber({
    required String newPhone,
    required String code,
  }) async {
    try {
      final VerifyOtpForNewPhoneNumberResponse response = await userController
          .verifyOtpForNewPhoneNumber(newPhoneNumber: newPhone, codeOtp: code);

      if (!response.success || response.data == null) {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
