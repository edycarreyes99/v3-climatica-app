import 'package:floor/floor.dart';

/// Represents a user-crop record stored locally.
@Entity(tableName: 'UserCrop')
class UserCropEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// userId from backend
  final int userId;

  /// cropId from backend
  final int cropId;

  /// status of record
  final bool status;

  UserCropEntity({
    this.id,
    required this.userId,
    required this.cropId,
    required this.status,
  });
}
