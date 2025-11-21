import 'package:floor/floor.dart';

/// Represents livestock stored locally.
@Entity(tableName: 'Livestock')
class LivestockEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// livestockId from backend
  final int livestockId;

  /// livestock name
  final String name;

  /// image URL
  final String imageUrl;

  /// status of livestock
  final bool status;

  LivestockEntity({
    this.id,
    required this.livestockId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}
