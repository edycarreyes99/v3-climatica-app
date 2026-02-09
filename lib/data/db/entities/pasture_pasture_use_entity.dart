import 'package:floor/floor.dart';

@Entity(tableName: 'PasturePastureUse', primaryKeys: ['pastureId', 'pastureUseId'])
class PasturePastureUseEntity {
  final int pastureId;
  final int pastureUseId;

  PasturePastureUseEntity({
    required this.pastureId,
    required this.pastureUseId,
  });
}
