import 'package:floor/floor.dart';

@Entity(tableName: 'Stage')
class StageEntity {
  @primaryKey
  final int stageId;

  final String name;

  final bool status;

  StageEntity({
    required this.stageId,
    required this.name,
    required this.status,
  });
}
