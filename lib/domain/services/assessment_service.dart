import 'package:v3_climatica_app/data/db/repositories/assessment_repository.dart';
import 'package:v3_climatica_app/domain/models/assessment_model.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';

class AssessmentService {
  final AssessmentRepository assessmentRepository;

  AssessmentService({required this.assessmentRepository});

  Future<List<AssessmentModel>> loadAssessments() async {
    final entities = await assessmentRepository.getAll();
    return entities
        .map(
          (e) => AssessmentModel(
            assessmentId: e.assessmentId,
            name: e.name,
            description: e.description,
            imageUrl: e.imageUrl,
          ),
        )
        .toList();
  }

  Future<List<QuestionModel>> loadQuestionsByAssessmentId(
    int assessmentId,
  ) async {
    final entities = await assessmentRepository.getAllQuestionsByAssessmentId(
      assessmentId,
    );
    return entities
        .map(
          (e) => QuestionModel(
            questionId: e.questionId,
            assessmentId: e.assessmentId,
            questionTypeId: e.questionTypeId,
            name: e.name,
            positiveMessage: e.positiveMessage,
            negativeMessage: e.negativeMessage,
            positiveTitle: e.positiveTitle,
            negativeTitle: e.negativeTitle,
            positiveScore: e.positiveScore,
            negativeScore: e.negativeScore,
            imageUrl: e.imageUrl,
            positiveImageUrl: e.positiveImageUrl,
            negativeImageUrl: e.negativeImageUrl,
          ),
        )
        .toList();
  }
}
