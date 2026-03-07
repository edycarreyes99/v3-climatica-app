import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/answer_entity.dart';

@dao
abstract class AnswerDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<AnswerEntity> list);

  @Query('DELETE FROM Answer')
  Future<void> clear();

  @transaction
  Future<void> syncAnswer(List<AnswerEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Answer WHERE answerId = :id')
  Future<AnswerEntity?> getById(String id);

  @Query('SELECT * FROM Answer WHERE submissionId = :submissionId')
  Future<List<AnswerEntity>> getAllBySubmissionId(int submissionId);

  @Query('SELECT * FROM Answer')
  Future<List<AnswerEntity>> getAll();
}
