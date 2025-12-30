import 'package:floor/floor.dart';

@Entity(tableName: 'UserPestFavorite', primaryKeys: ['userId', 'pestId'])
class UserPestFavoriteEntity {
  final int userId;
  final int pestId;

  UserPestFavoriteEntity({required this.userId, required this.pestId});
}
