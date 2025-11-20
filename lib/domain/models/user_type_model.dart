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

  factory UserTypeModel.fromJson(Map<String, dynamic> json) => UserTypeModel(
    type: json["Name"] ?? "",
    description: json["Description"] ?? "",
    imageUrl: json["ImageUrl"] ?? "",
    value: UserTypeEnum.fromValue(
      json["UserTypeID"] ?? UserTypeEnum.unassigned,
    ),
  );

  Map<String, dynamic> toJson() => {
    "Name": type,
    "Description": description,
    "ImageUrl": imageUrl,
    "UserTypeID": value.value,
  };
}
