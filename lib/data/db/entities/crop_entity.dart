import 'package:floor/floor.dart';

/// Represents a crop stored locally.
@Entity(tableName: 'Crop')
class CropEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// cropId from backend
  final int cropId;

  /// crop name
  final String name;

  /// image URL
  final String imageUrl;

  /// status of crop
  final bool status;

  CropEntity({
    this.id,
    required this.cropId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}
