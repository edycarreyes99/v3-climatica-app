import 'package:v3_climatica_app/data/db/repositories/service_repository.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';

class ServiceService {
  final ServiceRepository serviceRepository;

  ServiceService({required this.serviceRepository});

  /// Loads Services from the local database and converts to domain models.
  Future<List<ServiceModel>> loadService() async {
    final entities = await serviceRepository.getAll();

    return entities.map((e) {
      return ServiceModel(
        serviceId: e.serviceId,
        name: e.name,
        nameKey: e.nameKey,
        status: e.status,
      );
    }).toList();
  }
}
