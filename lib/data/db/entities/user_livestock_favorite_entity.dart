import 'package:floor/floor.dart';

@Entity(tableName: 'UserLivestockFavorite', primaryKeys: ['userId', 'livestockId'])
class UserLivestockFavoriteEntity {
  final int userId;
  final int livestockId;

  UserLivestockFavoriteEntity({required this.userId, required this.livestockId});
}
