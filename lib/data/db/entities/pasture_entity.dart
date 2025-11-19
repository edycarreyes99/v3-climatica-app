import 'package:floor/floor.dart';

/// Represents a pasture stored locally.
@Entity(tableName: 'Pasture')
class PastureEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// pastureId from backend
  final int pastureId;

  /// pasture name
  final String name;

  /// image URL
  final String imageUrl;

  /// status of pasture
  final bool status;

  PastureEntity({
    this.id,
    required this.pastureId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}
