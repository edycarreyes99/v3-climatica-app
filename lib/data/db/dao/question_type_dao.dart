import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/question_type_entity.dart';

@dao
abstract class QuestionTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<QuestionTypeEntity> list);

  @Query('DELETE FROM QuestionType')
  Future<void> clear();

  @transaction
  Future<void> syncQuestionType(List<QuestionTypeEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM QuestionType WHERE questionTypeId = :id')
  Future<QuestionTypeEntity?> getById(int id);

  @Query('SELECT * FROM QuestionType ORDER BY questionTypeId ASC')
  Future<List<QuestionTypeEntity>> getAll();
}
