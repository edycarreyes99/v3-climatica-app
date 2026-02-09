import 'package:v3_climatica_app/data/db/repositories/pasture_cycle_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_cycle_model.dart';

class PastureCycleService {
  final PastureCycleRepository repository;

  PastureCycleService({required this.repository});

  Future<List<PastureCycleModel>> loadPastureCycles() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => PastureCycleModel(
              pastureCycleId: e.pastureCycleId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }
}
