import 'package:floor_annotation/floor_annotation.dart';

@Entity(tableName: "UserType")
class UserTypeEntity {

  @primaryKey
  final int userTypeId;

  final String name;

  final String description;

  final String imageUrl;

  final bool status;

  UserTypeEntity({
    required this.userTypeId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.status,
  });
}
