import 'package:floor/floor.dart';

@Entity(tableName: 'PastureUse')
class PastureUseEntity {
  @primaryKey
  final int pastureUseId;
  final String name;
  final bool status;

  PastureUseEntity({
    required this.pastureUseId,
    required this.name,
    required this.status,
  });
}
