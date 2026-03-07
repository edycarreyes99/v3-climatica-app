import 'package:v3_climatica_app/data/db/repositories/submission_repository.dart';
import 'package:v3_climatica_app/domain/models/submission_model.dart';

class SubmissionService {
  final SubmissionRepository submissionRepository;

  SubmissionService({required this.submissionRepository});

  Future<List<SubmissionModel>> loadUserSubmissions(int userId) async {
    final entities = await submissionRepository.getAllByUserId(userId);
    return entities.map((e) => SubmissionModel(
      submissionId: e.submissionId,
      assessmentId: e.assessmentId,
      userId: e.userId,
      submittedAt: DateTime.parse(e.submittedAt),
      totalScore: e.totalScore,
    )).toList();
  }
}
