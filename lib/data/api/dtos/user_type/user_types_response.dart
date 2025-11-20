import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';

class UserTypesResponse {
  final bool success;
  final UserTypesDataResponse? data;
  final int? errorCode;

  UserTypesResponse({required this.success, this.data, this.errorCode});

  factory UserTypesResponse.fromJson(Map<String, dynamic> json) =>
      UserTypesResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? UserTypesDataResponse.fromJson(json['userTypeList'])
            : null,
        errorCode: json['errorCode'],
      );
}

class UserTypesDataResponse {
  final List<UserTypeModel> userTypesList;
  final List<TranslationItemResponse> translationList;

  UserTypesDataResponse({
    required this.userTypesList,
    required this.translationList,
  });

  factory UserTypesDataResponse.fromJson(Map<String, dynamic> json) =>
      UserTypesDataResponse(
        userTypesList:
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
  final String type;
  final String description;
  final String imageUrl;
  final UserTypeEnum value;

  UserTypeItemResponse({
    required this.type,
    required this.description,
    required this.imageUrl,
    required this.value,
  });

  factory UserTypeItemResponse.fromJson(Map<String, dynamic> json) =>
      UserTypeItemResponse(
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
