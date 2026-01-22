import 'package:v3_climatica_app/data/db/repositories/gender_repository.dart';
import 'package:v3_climatica_app/domain/models/gender_model.dart';

class GenderService {
  final GenderRepository genderRepository;

  GenderService({required this.genderRepository});

  Future<List<GenderModel>> loadGenders() async {
    final entities = await genderRepository.getAll();
    return entities
        .map((e) => GenderModel(genderId: e.genderId, name: e.name, status: e.status))
        .toList();
  }
}
