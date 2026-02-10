import 'package:collection/collection.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_productivity_model.dart';

class FarmLivestockProductivityService {
  final FarmRepository farmRepository;

  FarmLivestockProductivityService({required this.farmRepository});

  Future<List<FarmLivestockProductivityModel>> loadLivestockProductivity() async {
    final entities = await farmRepository.getLivestockProductivity();
    final livestockGroups = groupBy(entities, (e) => e.livestockId);

    final list = livestockGroups.entries.map((entry) {
      final firstEntity = entry.value.first;

      return FarmLivestockProductivityModel(
        livestockId: entry.key,
        name: firstEntity.name,
        thumbnail: firstEntity.thumbnail,
        productivity: entry.value
            .map(
              (e) => FarmLivestockProductivityItemModel(
                genderName: e.genderName,
                genderId: e.genderId,
                purposeId: e.purposeId,
                purposeName: e.purposeName,
                min: e.min,
                max: e.max,
                measurementUnitAbbreviation: e.measurementUnitAbbreviation,
              ),
            )
            .toList(),
      );
    }).toList();

    list.shuffle();

    return list.take(5).toList();
  }
}
