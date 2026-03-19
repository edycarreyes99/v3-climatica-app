import 'package:floor/floor.dart';

@Entity(tableName: 'Question')
class QuestionEntity {
  @primaryKey
  final int questionId;
  final int assessmentId;
  final int questionTypeId;
  final String name;
  final String positiveMessage;
  final String negativeMessage;
  final String positiveTitle;
  final String negativeTitle;
  final int positiveScore;
  final int negativeScore;
  final String imageUrl;
  final String positiveImageUrl;
  final String negativeImageUrl;
  final int? dependencyQuestionId;
  final bool? dependencyAnswer;
  final bool? autoAnswer;

  QuestionEntity({
    required this.questionId,
    required this.assessmentId,
    required this.questionTypeId,
    required this.name,
    required this.positiveMessage,
    required this.negativeMessage,
    required this.positiveTitle,
    required this.negativeTitle,
    required this.positiveScore,
    required this.negativeScore,
    required this.imageUrl,
    required this.positiveImageUrl,
    required this.negativeImageUrl,
    this.dependencyQuestionId,
    this.dependencyAnswer,
    this.autoAnswer,
  });
}
