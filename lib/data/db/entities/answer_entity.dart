import 'package:floor/floor.dart';

@Entity(tableName: 'Answer')
class AnswerEntity {
  @primaryKey
  final String answerId;
  final int submissionId;
  final int questionId;
  final bool answerBoolean;

  AnswerEntity({
    required this.answerId,
    required this.submissionId,
    required this.questionId,
    required this.answerBoolean,
  });
}
