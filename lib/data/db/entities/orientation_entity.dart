import 'package:floor/floor.dart';

@Entity(tableName: 'Orientation')
class OrientationEntity {
  @PrimaryKey()
  final int orientationId;

  final String name;

  final bool status;

  OrientationEntity({required this.orientationId, required this.name, required this.status});
}
