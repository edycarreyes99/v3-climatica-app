import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_crop_model.dart';

class UserCropService {
  final UserCropRepository userCropRepository;
  final AuthPreferences authPreferences;

  UserCropService({
    required this.userCropRepository,
    required this.authPreferences,
  });

  /// Loads user crops from the local database and converts to domain models.
  Future<List<UserCropModel>> loadUserCrop() async {
    final entities = await userCropRepository.getAll();

    return entities.map((e) {
      return UserCropModel(
        userId: e.userId,
        cropId: e.cropId,
        status: e.status,
      );
    }).toList();
  }
  
  /// Updates the list of crops selected by the authenticated user.
  Future<bool> updateUserCrop(List<int> cropIds) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    final List<UserCropEntity> list = cropIds
        .map(
          (id) => UserCropEntity(
            userId: userId,
            cropId: id,
            status: true,
          ),
        )
        .toList();

    await userCropRepository.updateUserCrop(list);
    return true;
  }
}
