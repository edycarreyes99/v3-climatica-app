import 'package:floor/floor.dart';

@Entity(tableName: 'UserDiseaseLivestockFavorite', primaryKeys: ['userId', 'diseaseLivestockId'])
class UserDiseaseLivestockFavoriteEntity {
  final int userId;
  final int diseaseLivestockId;

  UserDiseaseLivestockFavoriteEntity({required this.userId, required this.diseaseLivestockId});
}
