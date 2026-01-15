import 'package:floor/floor.dart';

@Entity(tableName: 'UserDiseaseCropFavorite', primaryKeys: ['userId', 'diseaseCropId'])
class UserDiseaseCropFavoriteEntity {
  final int userId;
  final int diseaseCropId;

  UserDiseaseCropFavoriteEntity({required this.userId, required this.diseaseCropId});
}
