import 'package:v3_climatica_app/data/api/controllers/submission_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/submission/submission_insert_dto.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/submission_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';
import 'package:v3_climatica_app/domain/models/submission_model.dart';

class SubmissionService {
  final SubmissionRepository submissionRepository;
  final SubmissionController submissionController;
  final UserRepository userRepository;

  SubmissionService({
    required this.submissionRepository,
    required this.submissionController,
    required this.userRepository,
  });

  Future<List<SubmissionModel>> loadUserSubmissions(int userId) async {
    final entities = await submissionRepository.getAllByUserId(userId);
    return entities
        .map(
          (e) => SubmissionModel(
            submissionId: e.submissionId,
            assessmentId: e.assessmentId,
            userId: e.userId,
            submittedAt: DateTime.parse(e.submittedAt),
            totalScore: e.totalScore,
          ),
        )
        .toList();
  }

  Future<SubmissionModel> insertSubmission({
    required int assessmentId,
    required List<AnswerModel> answers,
  }) async {
    final dto = SubmissionInsertDto(
      assessmentId: assessmentId,
      answers: answers,
    );

    final response = await submissionController.insertSubmission(dto);

    // Save submission to local DB
    final entity = SubmissionEntity(
      submissionId: response.submission.submissionId,
      assessmentId: response.submission.assessmentId,
      userId: response.submission.userId,
      submittedAt: response.submission.submittedAt.toIso8601String(),
      totalScore: response.submission.totalScore,
    );
    await submissionRepository.syncSubmissions([entity]);

    // Update user resilience in local DB
    await userRepository.updateUserResilience(
      response.submission.userId,
      response.resilienceLevelId,
      response.resilienceScore,
    );

    return SubmissionModel(
      submissionId: entity.submissionId,
      assessmentId: entity.assessmentId,
      userId: entity.userId,
      submittedAt: DateTime.parse(entity.submittedAt),
      totalScore: entity.totalScore,
    );
  }
}
