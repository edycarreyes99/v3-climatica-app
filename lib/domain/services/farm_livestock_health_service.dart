import 'package:collection/collection.dart';
import 'package:v3_climatica_app/core/enums/farm_livestock_health_type.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_disease_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_parasite_query.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_health_model.dart';

class FarmLivestockHealthService {
  final ParasiteLivestockRepository parasiteLivestockRepository;
  final DiseaseLivestockRepository diseaseLivestockRepository;

  FarmLivestockHealthService({
    required this.parasiteLivestockRepository,
    required this.diseaseLivestockRepository,
  });

  Future<List<FarmLivestockHealthModel>> loadFarmLivestockHealths() async {
    List<FarmLivestockHealthModel> farmLivestockHealths = [];
    List<FarmLivestockHealthDiseaseQuery> diseaseLivestockHealths = await diseaseLivestockRepository
        .getFarmLivestockHealthDiseases();
    List<FarmLivestockHealthParasiteQuery> parasiteLivestockHealths =
        await parasiteLivestockRepository.getFarmLivestockHealthParasites();

    diseaseLivestockHealths = diseaseLivestockHealths.shuffled().take(3).toList();

    parasiteLivestockHealths = parasiteLivestockHealths.shuffled().take(3).toList();

    for (var diseaseLivestockHealth in diseaseLivestockHealths) {
      farmLivestockHealths.add(
        FarmLivestockHealthModel(
          imageUrl: diseaseLivestockHealth.thumbnail,
          name: diseaseLivestockHealth.diseaseLivestockName,
          description: diseaseLivestockHealth.diseaseLivestockSymptomDescription,
          type: FarmLivestockHealthType.disease.value,
          id: diseaseLivestockHealth.diseaseLivestockId,
        ),
      );
    }
    for (var parasiteLivestockHealth in parasiteLivestockHealths) {
      farmLivestockHealths.add(
        FarmLivestockHealthModel(
          imageUrl: parasiteLivestockHealth.thumbnail,
          name: parasiteLivestockHealth.parasiteLivestockName,
          description: parasiteLivestockHealth.parasiteLivestockDamageDescription,
          type: FarmLivestockHealthType.parasite.value,
          id: parasiteLivestockHealth.parasiteLivestockId,
        ),
      );
    }

    return farmLivestockHealths.shuffled().toList();
  }
}
