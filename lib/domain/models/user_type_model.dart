import 'package:v3_climatica_app/core/enums/user_type_enum.dart';

class UserTypeModel {
  final String type;
  final String description;
  final String imageUrl;
  final UserTypeEnum value;

  UserTypeModel({
    required this.type,
    required this.description,
    required this.imageUrl,
    required this.value,
  });
}
