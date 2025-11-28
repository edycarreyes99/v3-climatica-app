import 'package:floor/floor.dart';

/// Represents a user-pasture record stored locally.
@Entity(tableName: 'UserPasture')
class UserPastureEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// userId from backend
  final int userId;

  /// pastureId from backend
  final int pastureId;

  /// status of record
  final bool status;

  UserPastureEntity({
    this.id,
    required this.userId,
    required this.pastureId,
    required this.status,
  });
}
