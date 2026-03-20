import 'package:floor/floor.dart';

@Entity(tableName: 'Submission')
class SubmissionEntity {
  @primaryKey
  final int submissionId;
  final int assessmentId;
  final int userId;
  final String submittedAt;
  final int totalScore;

  SubmissionEntity({
    required this.submissionId,
    required this.assessmentId,
    required this.userId,
    required this.submittedAt,
    required this.totalScore,
  });
}
