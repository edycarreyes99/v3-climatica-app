import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_model.dart';

class UserLivestockService {
  final UserLivestockRepository userLivestockRepository;
  final AuthPreferences authPreferences;

  UserLivestockService({
    required this.userLivestockRepository,
    required this.authPreferences,
  });

  /// Loads user livestock from local database and maps to domain models.
  Future<List<UserLivestockModel>> loadUserLivestock() async {
    final entities = await userLivestockRepository.getAll();

    return entities.map((e) {
      return UserLivestockModel(
        userId: e.userId,
        livestockId: e.livestockId,
        status: e.status,
      );
    }).toList();
  }

  /// Updates the livestock list for the currently authenticated user.
  Future<bool> updateUserLivestock(List<int> livestockIds) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    final List<UserLivestockEntity> list = livestockIds
        .map(
          (id) => UserLivestockEntity(
            userId: userId,
            livestockId: id,
            status: true,
          ),
        )
        .toList();

    await userLivestockRepository.updateUserLivestock(list);
    return true;
  }
}
