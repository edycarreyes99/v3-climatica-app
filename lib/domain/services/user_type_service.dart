import 'package:v3_climatica_app/data/db/repositories/user_type_repository.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class UserTypeService {
  final UserTypeRepository repository;

  UserTypeService({required this.repository});

  /// Loads user types from local database and maps to domain models.
  Future<List<UserTypeModel>> loadUserType() async {
    final entities = await repository.getAll();

    return entities.map((e) {
      return UserTypeModel(
        userTypeId: e.userTypeId,
        name: e.name,
        description: e.description,
        imageUrl: e.imageUrl,
        status: e.status,
      );
    }).toList();
  }

}
