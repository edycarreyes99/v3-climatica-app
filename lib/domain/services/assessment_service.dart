import 'package:v3_climatica_app/data/db/repositories/assessment_repository.dart';
import 'package:v3_climatica_app/domain/models/assessment_model.dart';

class AssessmentService {
  final AssessmentRepository assessmentRepository;

  AssessmentService({required this.assessmentRepository});

  Future<List<AssessmentModel>> loadAssessments() async {
    final entities = await assessmentRepository.getAll();
    return entities.map((e) => AssessmentModel(
      assessmentId: e.assessmentId,
      name: e.name,
      description: e.description,
      imageUrl: e.imageUrl,
    )).toList();
  }
}
