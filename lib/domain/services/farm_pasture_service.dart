import 'package:v3_climatica_app/data/db/repositories/farm_pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_pasture_model.dart';

class FarmPastureService {
  final FarmPastureRepository farmPastureRepository;

  FarmPastureService({required this.farmPastureRepository});

  Future<List<FarmPastureModel>> loadFarmPastures() async {
    final farmPastureEntities = await farmPastureRepository.getAll();

    return farmPastureEntities
        .map(
          (fc) => FarmPastureModel(
            farmId: fc.farmId,
            pastureId: fc.pastureId,
          ),
        )
        .toList();
  }
}
