import 'package:v3_climatica_app/data/db/repositories/answer_repository.dart';
import 'package:v3_climatica_app/domain/models/answer_model.dart';

class AnswerService {
  final AnswerRepository answerRepository;

  AnswerService({required this.answerRepository});

  Future<List<AnswerModel>> loadSubmissionAnswers(int submissionId) async {
    final entities = await answerRepository.getAllBySubmissionId(submissionId);
    return entities.map((e) => AnswerModel(
      answerId: e.answerId,
      submissionId: e.submissionId,
      questionId: e.questionId,
      answerBoolean: e.answerBoolean,
    )).toList();
  }
}
