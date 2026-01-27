import 'package:v3_climatica_app/data/db/repositories/management_type_repository.dart';
import 'package:v3_climatica_app/domain/models/management_type_model.dart';

class ManagementTypeService {
  final ManagementTypeRepository managementTypeRepository;

  ManagementTypeService({required this.managementTypeRepository});

  Future<List<ManagementTypeModel>> loadManagementTypes() async {
    final entities = await managementTypeRepository.getAll();
    return entities
        .map(
          (e) => ManagementTypeModel(managementTypeId: e.managementTypeId, name: e.name, status: e.status),
        )
        .toList();
  }
}
