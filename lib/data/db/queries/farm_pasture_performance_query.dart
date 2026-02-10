import 'package:floor/floor.dart';

@Entity(tableName: 'FarmPasturePerformanceQuery')
class FarmPasturePerformanceQuery {
  @PrimaryKey()
  int pastureId;

  String name;

  String thumbnail;

  double minYield;

  double maxYield;

  FarmPasturePerformanceQuery({
    required this.pastureId,
    required this.name,
    required this.thumbnail,
    required this.minYield,
    required this.maxYield,
  });
}
