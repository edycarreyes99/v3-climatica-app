import 'package:v3_climatica_app/data/db/repositories/livestock_characteristic_type_repository.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';

class LivestockCharacteristicTypeService {
  final LivestockCharacteristicTypeRepository livestockCharacteristicTypeRepository;

  LivestockCharacteristicTypeService({required this.livestockCharacteristicTypeRepository});

  Future<List<LivestockCharacteristicTypeModel>> loadLivestockCharacteristicTypes() async {
    final entities = await livestockCharacteristicTypeRepository.getAll();
    return entities
        .map(
          (e) => LivestockCharacteristicTypeModel(
            livestockCharacteristicTypeId: e.livestockCharacteristicTypeId,
            name: e.name,
            status: e.status,
          ),
        )
        .toList();
  }
}
