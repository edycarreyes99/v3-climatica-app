import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_model.dart';

class UserPastureService {
  final UserPastureRepository repository;
  final AuthPreferences authPreferences;

  UserPastureService({
    required this.repository,
    required this.authPreferences,
  });

  /// Loads user pasture entries from the local database and maps them to domain models.
  Future<List<UserPastureModel>> loadUserPasture() async {
    final entities = await repository.getAll();

    return entities.map((e) {
      return UserPastureModel(
        userId: e.userId,
        pastureId: e.pastureId,
        status: e.status,
      );
    }).toList();
  }

  /// Updates the user's pasture selections.
  Future<bool> updateUserPasture(List<int> pastureIds) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    final List<UserPastureEntity> list = pastureIds
        .map(
          (id) =>
              UserPastureEntity(userId: userId, pastureId: id, status: true),
        )
        .toList();

    await repository.updateUserPasture(list);
    return true;
  }
}
