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
  final int positiveScore;
  final int negativeScore;
  final String imageUrl;

  QuestionEntity({
    required this.questionId,
    required this.assessmentId,
    required this.questionTypeId,
    required this.name,
    required this.positiveMessage,
    required this.negativeMessage,
    required this.positiveScore,
    required this.negativeScore,
    required this.imageUrl,
  });
}
