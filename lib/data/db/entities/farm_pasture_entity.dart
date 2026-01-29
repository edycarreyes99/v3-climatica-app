import 'package:floor/floor.dart';

@Entity(tableName: 'FarmPasture', primaryKeys: ['farmId', 'pastureId'])
class FarmPastureEntity {
  final int farmId;
  final int pastureId;

  FarmPastureEntity({
    required this.farmId,
    required this.pastureId,
  });
}
