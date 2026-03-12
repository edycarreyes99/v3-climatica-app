import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/assessment_entity.dart';
import 'package:v3_climatica_app/data/db/entities/question_entity.dart';

@dao
abstract class AssessmentDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<AssessmentEntity> list);

  @Query('DELETE FROM Assessment')
  Future<void> clear();

  @transaction
  Future<void> syncAssessment(List<AssessmentEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Assessment WHERE assessmentId = :id')
  Future<AssessmentEntity?> getById(int id);

  @Query('SELECT * FROM Assessment ORDER BY assessmentId ASC')
  Future<List<AssessmentEntity>> getAll();

  @Query('SELECT * FROM Question WHERE assessmentId = :assessmentId AND (dependencyQuestionId IS NULL OR dependencyQuestionId = 0) ORDER BY questionId ASC')
  Future<List<QuestionEntity>> getAllQuestionsByAssessmentId(int assessmentId);
}
