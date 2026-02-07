import 'package:v3_climatica_app/data/db/repositories/pasture_manage_type_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_type_model.dart';

class PastureManageTypeService {
  final PastureManageTypeRepository repository;

  PastureManageTypeService({required this.repository});

  Future<List<PastureManageTypeModel>> loadPastureManageTypes() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => PastureManageTypeModel(
              pastureTypeManageId: e.pastureTypeManageId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }
}
