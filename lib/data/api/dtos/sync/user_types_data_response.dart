import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class UserTypesDataResponse {
  final List<UserTypeModel> userTypeList;
  final List<TranslationItemResponse> translationList;

  UserTypesDataResponse({
    required this.userTypeList,
    required this.translationList,
  });

  factory UserTypesDataResponse.fromJson(Map<String, dynamic> json) =>
      UserTypesDataResponse(
        userTypeList:
            (json['userTypeList'] as List?)
                ?.map((userType) => UserTypeModel.fromJson(userType))
                .toList() ??
            [],
        translationList:
            (json['translationList'] as List?)
                ?.map((e) => TranslationItemResponse.fromJson(e))
                .toList() ??
            [],
      );
}

class UserTypeItemResponse {
  final int userTypeId;
  final String name;
  final String description;
  final String imageUrl;
  final bool status;

  UserTypeItemResponse({
    required this.userTypeId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.status,
  });

  factory UserTypeItemResponse.fromJson(Map<String, dynamic> json) =>
      UserTypeItemResponse(
        userTypeId: json["UserTypeId"] ?? 0,
        name: json["Name"] ?? "",
        description: json["Description"] ?? "",
        imageUrl: json["ImageUrl"] ?? "",
        status: json["Status"] ?? false,
      );

  Map<String, dynamic> toJson() => {
    "UserTypeId": userTypeId,
    "Name": name,
    "Description": description,
    "ImageUrl": imageUrl,
    "Status": status,
  };
}
