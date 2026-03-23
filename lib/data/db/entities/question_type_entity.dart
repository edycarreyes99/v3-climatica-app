import 'package:floor/floor.dart';

@Entity(tableName: 'QuestionType')
class QuestionTypeEntity {
  @primaryKey
  final int questionTypeId;
  final String name;

  QuestionTypeEntity({
    required this.questionTypeId,
    required this.name,
  });
}
