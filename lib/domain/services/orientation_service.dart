import 'package:v3_climatica_app/data/db/repositories/orientation_repository.dart';
import 'package:v3_climatica_app/domain/models/orientation_model.dart';

class OrientationService {
  final OrientationRepository orientationRepository;

  OrientationService({required this.orientationRepository});

  Future<List<OrientationModel>> loadOrientations() async {
    final entities = await orientationRepository.getAll();
    return entities
        .map(
          (e) => OrientationModel(orientationId: e.orientationId, name: e.name, status: e.status),
        )
        .toList();
  }
}
