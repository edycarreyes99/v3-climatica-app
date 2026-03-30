import 'package:v3_climatica_app/data/db/repositories/irrigation_water_source_repository.dart';
import 'package:v3_climatica_app/domain/models/irrigation_water_source_model.dart';

class IrrigationWaterSourceService {
  final IrrigationWaterSourceRepository repository;

  IrrigationWaterSourceService({required this.repository});

  Future<List<IrrigationWaterSourceModel>> loadIrrigationWaterSources() async {
    final entities = await repository.getAll();
    return entities
        .map(
          (e) => IrrigationWaterSourceModel(
            irrigationWaterSourceId: e.irrigationWaterSourceId,
            name: e.name,
            description: e.description,
            status: e.status,
          ),
        )
        .toList();
  }

  Future<IrrigationWaterSourceModel?> loadIrrigationWaterSourceById(int id) async {
    final e = await repository.getById(id);
    if (e == null) return null;
    return IrrigationWaterSourceModel(
      irrigationWaterSourceId: e.irrigationWaterSourceId,
      name: e.name,
      description: e.description,
      status: e.status,
    );
  }
}
