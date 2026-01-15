import 'package:floor_annotation/floor_annotation.dart';

@Entity(tableName: 'Purpose')
class PurposeEntity {
  @primaryKey
  final int purposeId;

  final String name;
  final bool status;

  PurposeEntity({required this.purposeId, required this.name, required this.status});
}
