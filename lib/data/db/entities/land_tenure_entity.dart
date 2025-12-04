import 'package:floor/floor.dart';

@Entity(tableName: 'LandTenure')
class LandTenureEntity {
  @PrimaryKey(autoGenerate: true)
  final int? landTenureId;

  final String name;
  final String description;

  LandTenureEntity({
    this.landTenureId,
    required this.name,
    required this.description,
  });
}
