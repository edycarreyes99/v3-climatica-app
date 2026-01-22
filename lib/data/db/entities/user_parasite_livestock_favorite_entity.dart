import 'package:floor/floor.dart';

@Entity(tableName: 'UserParasiteLivestockFavorite', primaryKeys: ['userId', 'parasiteLivestockId'])
class UserParasiteLivestockFavoriteEntity {
  final int userId;
  final int parasiteLivestockId;

  UserParasiteLivestockFavoriteEntity({required this.userId, required this.parasiteLivestockId});
}
