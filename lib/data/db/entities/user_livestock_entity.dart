import 'package:floor/floor.dart';

/// Represents a user-livestock record stored locally.
@Entity(tableName: 'UserLivestock')
class UserLivestockEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// userId from backend
  final int userId;

  /// livestockId from backend
  final int livestockId;

  /// status of record
  final bool status;

  UserLivestockEntity({
    this.id,
    required this.userId,
    required this.livestockId,
    required this.status,
  });
}
