import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockProductivityQuery')
class FarmLivestockProductivityQuery {
  @PrimaryKey()
  final int livestockId;
  final String name;
  final String thumbnail;
  final String genderName;
  final int genderId;
  final int purposeId;
  final String purposeName;
  final double min;
  final double max;
  final String measurementUnitAbbreviation;

  FarmLivestockProductivityQuery({
    required this.livestockId,
    required this.name,
    required this.thumbnail,
    required this.genderName,
    required this.genderId,
    required this.purposeId,
    required this.purposeName,
    required this.min,
    required this.max,
    required this.measurementUnitAbbreviation,
  });
}
