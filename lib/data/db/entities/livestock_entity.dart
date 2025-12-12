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
  final String imageUrl;

  /// status of livestock
  final bool status;

  LivestockEntity({
    required this.livestockId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}
