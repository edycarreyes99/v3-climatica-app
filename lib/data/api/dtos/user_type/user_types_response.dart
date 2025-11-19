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
