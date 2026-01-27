import 'package:floor/floor.dart';

/// Represents livestock stored locally.
@Entity(tableName: 'Livestock')
class LivestockEntity {
  /// livestockId from backend
  @primaryKey
  final int livestockId;

  /// livestock name
  final String name;

  /// image URL
  final String iconUrl;

  /// status of livestock
  final bool status;

  final int purposeId;

  final String climateDescription;

  final String code;

  final String? thumbnail;

  LivestockEntity({
    required this.livestockId,
    required this.name,
    required this.iconUrl,
    required this.status,
    required this.purposeId,
    required this.climateDescription,
    required this.code,
    this.thumbnail,
  });
}
