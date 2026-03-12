import 'package:v3_climatica_app/data/db/repositories/question_repository.dart';
import 'package:v3_climatica_app/domain/models/question_model.dart';

class QuestionService {
  final QuestionRepository questionRepository;

  QuestionService({required this.questionRepository});

  Future<List<QuestionModel>> loadQuestionsByAssessmentId(
    int assessmentId,
  ) async {
    final entities = await questionRepository.getAllByAssessmentId(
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
            positiveScore: e.positiveScore,
            negativeScore: e.negativeScore,
            imageUrl: e.imageUrl,
            positiveImageUrl: e.positiveImageUrl,
            negativeImageUrl: e.negativeImageUrl,
            positiveTitle: e.positiveTitle,
            negativeTitle: e.negativeTitle,
            dependencyQuestionId: e.dependencyQuestionId,
            dependencyAnswer: e.dependencyAnswer,
            autoAnswer: e.autoAnswer,
          ),
        )
        .toList();
  }
}
