import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';

@dao
abstract class QuestionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<QuestionEntity> list);

  @Query('DELETE FROM Question')
  Future<void> clear();

  @transaction
  Future<void> syncQuestion(List<QuestionEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Question WHERE questionId = :id')
  Future<QuestionEntity?> getById(int id);

  @Query('SELECT * FROM Question WHERE assessmentId = :assessmentId AND (dependencyQuestionId IS NULL OR dependencyQuestionId = 0) ORDER BY questionId ASC')
  Future<List<QuestionEntity>> getAllByAssessmentId(int assessmentId);

  @Query('SELECT * FROM Question WHERE (dependencyQuestionId IS NULL OR dependencyQuestionId = 0) ORDER BY questionId ASC')
  Future<List<QuestionEntity>> getAll();
}
