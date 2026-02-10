import 'package:collection/collection.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_pasture_performance_model.dart';

class FarmPasturePerformanceService {
  final FarmRepository farmRepository;

  FarmPasturePerformanceService({required this.farmRepository});

  Future<List<FarmPasturePerformanceModel>> loadFarmPasturePerformance() async {
    final entities = await farmRepository.getFarmPasturePerformance();

    return entities
        .map(
          (e) => FarmPasturePerformanceModel(
            pastureId: e.pastureId,
            name: e.name,
            thumbnail: e.thumbnail,
            minYield: e.minYield,
            maxYield: e.maxYield,
          ),
        )
        .shuffled()
        .take(5)
        .toList();
  }
}
