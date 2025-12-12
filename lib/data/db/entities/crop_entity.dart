import 'package:floor/floor.dart';

/// Represents a crop stored locally.
@Entity(tableName: 'Crop')
class CropEntity {

  /// cropId from backend
  @primaryKey
  final int cropId;

  /// crop name
  final String name;

  /// image URL
  final String imageUrl;

  /// status of crop
  final bool status;

  CropEntity({
    required this.cropId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}
