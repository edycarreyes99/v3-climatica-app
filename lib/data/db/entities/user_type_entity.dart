import 'package:floor_annotation/floor_annotation.dart';

@Entity(tableName: "UserType")
class UserTypeEntity {
  @PrimaryKey(autoGenerate: true)
  final int? userTypeId;

  final String name;

  final String description;

  final String imageUrl;

  UserTypeEntity({
    required this.userTypeId,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}
