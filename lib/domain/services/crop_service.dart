import 'package:v3_climatica_app/data/db/repositories/crop_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';

class CropService {
  final CropRepository cropRepository;

  CropService({required this.cropRepository});

  /// Loads crops from the local database and converts to domain models.
  Future<List<CropModel>> loadCrop() async {
    final entities = await cropRepository.getAll();

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
      );
    }).toList();
  }

  Future<List<CropModel>> loadUserCrop(int userId) async {
    final entities = await cropRepository.getCropByUserId(userId);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
      );
    }).toList();
  }

  Future<List<CropModel>> loadCropHomologation() async {
    final entities = await cropRepository.getAllMarketPrice();

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
      );
    }).toList();
  }
}
