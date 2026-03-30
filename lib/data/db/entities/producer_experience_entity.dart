import 'package:floor/floor.dart';

@Entity(tableName: 'ProducerExperience')
class ProducerExperienceEntity {
  @PrimaryKey()
  final int producerExperienceId;
  final String name;
  final String description;
  final bool status;
  final int sortOrder;

  ProducerExperienceEntity({
    required this.producerExperienceId,
    required this.name,
    required this.description,
    required this.status,
    required this.sortOrder,
  });
}
