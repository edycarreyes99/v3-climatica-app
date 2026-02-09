import 'package:floor/floor.dart';

@Entity(tableName: 'PastureCycle')
class PastureCycleEntity {
  @primaryKey
  final int pastureCycleId;
  final String name;
  final bool status;

  PastureCycleEntity({
    required this.pastureCycleId,
    required this.name,
    required this.status,
  });
}
