import 'package:floor/floor.dart';

@Entity(tableName: 'UserPastureFavorite', primaryKeys: ['userId', 'pastureId'])
class UserPastureFavoriteEntity {
  final int userId;
  final int pastureId;

  UserPastureFavoriteEntity({required this.userId, required this.pastureId});
}
