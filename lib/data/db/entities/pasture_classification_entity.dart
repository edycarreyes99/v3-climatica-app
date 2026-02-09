import 'package:floor/floor.dart';

@Entity(tableName: 'PastureClassification')
class PastureClassificationEntity {
  @primaryKey
  final int pastureClassificationId;
  final String name;
  final bool status;

  PastureClassificationEntity({
    required this.pastureClassificationId,
    required this.name,
    required this.status,
  });
}
