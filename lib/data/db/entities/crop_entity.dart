import 'package:floor/floor.dart';

/// Represents a crop stored locally.
@Entity(tableName: 'Crop')
class CropEntity {
  /// cropId from backend
  @primaryKey
  final int cropId;

  /// crop name
  final String name;

  /// crop code for homologation price guatemala
  final String? homologation;

  /// scientifically name
  final String scientificallyName;

  /// image URL
  final String iconUrl;

  /// thumbnail
  final String? thumbnail;

  /// climatic and soil requirements
  final double minTemp;
  final double maxTemp;
  final double minRh;
  final double maxRh;
  final double minPrecipitation;
  final double maxPrecipitation;
  final double minElevation;
  final double maxElevation;
  final double minSlope;
  final double maxSlope;
  final double minSoilDepth;

  /// status of crop
  final bool status;

  /// cultivation frequency
  final int cultivationFrequencyId;

  CropEntity({
    required this.cropId,
    required this.name,
    required this.homologation,
    required this.scientificallyName,
    required this.iconUrl,
    required this.minTemp,
    required this.maxTemp,
    required this.minRh,
    required this.maxRh,
    required this.minPrecipitation,
    required this.maxPrecipitation,
    required this.minElevation,
    required this.maxElevation,
    required this.minSlope,
    required this.maxSlope,
    required this.minSoilDepth,
    required this.status,
    required this.cultivationFrequencyId,
    this.thumbnail,
  });
}
