import 'package:v3_climatica_app/domain/models/answer_model.dart';

class SubmissionInsertDto {
  final int assessmentId;
  final List<AnswerModel> answers;

  SubmissionInsertDto({
    required this.assessmentId,
    required this.answers,
  });

  Map<String, dynamic> toJson() {
    return {
      'assessmentId': assessmentId,
      'answers': answers.map((x) => x.toJson()).toList(),
    };
  }
}
