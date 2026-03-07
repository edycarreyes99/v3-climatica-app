import 'package:floor/floor.dart';

@Entity(tableName: 'Assessment')
class AssessmentEntity {
  @primaryKey
  final int assessmentId;
  final String name;
  final String description;
  final String imageUrl;

  AssessmentEntity({
    required this.assessmentId,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}
