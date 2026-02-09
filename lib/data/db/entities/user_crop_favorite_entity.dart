import 'package:floor/floor.dart';

@Entity(tableName: 'UserCropFavorite', primaryKeys: ['userId', 'cropId'])
class UserCropFavoriteEntity {
  final int userId;
  final int cropId;

  UserCropFavoriteEntity({
    required this.userId,
    required this.cropId,
  });
}
