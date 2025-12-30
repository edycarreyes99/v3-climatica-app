import 'package:v3_climatica_app/data/db/repositories/purpose_repository.dart';
import 'package:v3_climatica_app/domain/models/purpose_model.dart';

class PurposeService {
  final PurposeRepository purposeRepository;

  PurposeService({required this.purposeRepository});

  Future<List<PurposeModel>> loadPurposes() async {
    try {
      final entities = await purposeRepository.getAll();
      return entities
          .map((e) => PurposeModel(purposeId: e.purposeId, name: e.name, status: e.status))
          .toList();
    } catch (error) {
      rethrow;
    }
  }
}
