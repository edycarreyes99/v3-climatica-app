import 'package:floor/floor.dart';

/// Represents a pasture stored locally.
@Entity(tableName: 'Pasture')
class PastureEntity {
  @primaryKey
  final int pastureId;
  final String name;
  final String scientificallyName;
  final String? code;
  final int pastureClassificationId;
  final int pastureCycleId;
  final String iconUrl;
  final String? thumbnail;
  final double minHarvestDay;
  final double maxHarvestDay;
  final double minCarryingCapacity;
  final double maxCarryingCapacity;
  final double minYield;
  final double maxYield;
  final double minTemp;
  final double maxTemp;
  final double minRh;
  final double maxRh;
  final double minPrecip;
  final double maxPrecip;
  final double minElev;
  final double maxElev;
  final bool status;

  PastureEntity({
    required this.pastureId,
    required this.name,
    required this.scientificallyName,
    this.code,
    required this.pastureClassificationId,
    required this.pastureCycleId,
    required this.iconUrl,
    this.thumbnail,
    required this.minHarvestDay,
    required this.maxHarvestDay,
    required this.minCarryingCapacity,
    required this.maxCarryingCapacity,
    required this.minYield,
    required this.maxYield,
    required this.minTemp,
    required this.maxTemp,
    required this.minRh,
    required this.maxRh,
    required this.minPrecip,
    required this.maxPrecip,
    required this.minElev,
    required this.maxElev,
    required this.status,
  });
}
