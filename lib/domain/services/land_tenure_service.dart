import 'package:v3_climatica_app/data/db/repositories/land_tenure_repository.dart';
import 'package:v3_climatica_app/domain/models/land_tenure_model.dart';

class LandTenureService {
  final LandTenureRepository landTenureRepository;

  LandTenureService({required this.landTenureRepository});

  Future<List<LandTenureModel>> loadLandTenures() async {
    final landTenureEntities = await landTenureRepository.getAll();
    return landTenureEntities
        .map(
          (e) => LandTenureModel(
            landTenureId: e.landTenureId!,
            name: e.name,
            description: e.description,
          ),
        )
        .toList();
  }
}
