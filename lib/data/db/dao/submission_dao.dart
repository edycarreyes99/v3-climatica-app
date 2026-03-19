import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/submission_entity.dart';

@dao
abstract class SubmissionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insert(SubmissionEntity submission);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<SubmissionEntity> list);

  @Query('DELETE FROM Submission')
  Future<void> clear();

  @transaction
  Future<void> syncSubmissions(List<SubmissionEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Submission WHERE submissionId = :id')
  Future<SubmissionEntity?> getById(int id);

  @Query('SELECT * FROM Submission WHERE userId = :userId ORDER BY submittedAt DESC')
  Future<List<SubmissionEntity>> getAllByUserId(int userId);

  @Query('SELECT * FROM Submission ORDER BY submittedAt DESC')
  Future<List<SubmissionEntity>> getAll();

  @Query('SELECT * FROM Submission WHERE assessmentId = :assessmentId ORDER BY submittedAt DESC LIMIT 1')
  Future<SubmissionEntity?> getLastByAssessmentId(int assessmentId);
}
