import 'package:collection/collection.dart';
import 'package:v3_climatica_app/core/enums/farm_livestock_health_type.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/disease_livestock_symptom_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_damage_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/parasite_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_health_model.dart';

class FarmLivestockHealthService {
  final ParasiteLivestockRepository parasiteLivestockRepository;
  final ParasiteLivestockDamageRepository parasiteLivestockDamageRepository;
  final DiseaseLivestockRepository diseaseLivestockRepository;
  final DiseaseLivestockSymptomRepository diseaseLivestockSymptomRepository;

  FarmLivestockHealthService({
    required this.parasiteLivestockRepository,
    required this.parasiteLivestockDamageRepository,
    required this.diseaseLivestockRepository,
    required this.diseaseLivestockSymptomRepository,
  });

  Future<List<FarmLivestockHealthModel>> loadFarmLivestockHealths() async {
    List<ParasiteLivestockEntity> parasitesEntities = await parasiteLivestockRepository.getAll();
    List<DiseaseLivestockEntity> diseasesEntities = await diseaseLivestockRepository.getAll();
    parasitesEntities = parasitesEntities.shuffled().take(3).toList();
    diseasesEntities = diseasesEntities.shuffled().take(3).toList();

    List<FarmLivestockHealthModel> entities = [];

    for (var p in parasitesEntities) {
      List<ParasiteLivestockDamageEntity> damagesByLivestockId =
          await parasiteLivestockDamageRepository.getAllByParasiteLivestockId(
            p.parasiteLivestockId,
          );
      entities.add(
        FarmLivestockHealthModel(
          imageUrl: p.thumbnail ?? '',
          name: p.name,
          description: damagesByLivestockId.shuffled().first.description,
          type: FarmLivestockHealthType.parasite.value,
          id: p.parasiteLivestockId,
        ),
      );
    }

    for (var d in diseasesEntities) {
      List<DiseaseLivestockSymptomEntity> symptomsByLivestockId =
          await diseaseLivestockSymptomRepository.getByDiseaseLivestockId(d.diseaseLivestockId);
      entities.add(
        FarmLivestockHealthModel(
          imageUrl: d.thumbnail ?? '',
          name: d.name,
          description: symptomsByLivestockId.shuffled().first.description,
          type: FarmLivestockHealthType.disease.value,
          id: d.diseaseLivestockId,
        ),
      );
    }

    return entities.shuffled().toList();
  }
}
