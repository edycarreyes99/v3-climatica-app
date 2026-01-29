import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_control_type_repository.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';

class ParasiteLivestockControlTypeService {
  final ParasiteLivestockControlTypeRepository parasiteLivestockControlTypeRepository;

  ParasiteLivestockControlTypeService({required this.parasiteLivestockControlTypeRepository});

  Future<List<ParasiteLivestockControlTypeModel>> loadParasiteLivestockControlTypes() async {
    final entities = await parasiteLivestockControlTypeRepository.getAll();
    return entities
        .map(
          (e) => ParasiteLivestockControlTypeModel(
            parasiteLivestockControlTypeId: e.parasiteLivestockControlTypeId,
            name: e.name,
            status: e.status,
          ),
        )
        .toList();
  }
}
