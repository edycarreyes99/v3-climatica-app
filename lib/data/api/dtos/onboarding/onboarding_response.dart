import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';

class OnboardingResponse {
  final bool success;
  final OnboardingDataResponse? data;
  final int? errorCode;

  OnboardingResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory OnboardingResponse.fromJson(Map<String, dynamic> json) =>
      OnboardingResponse(
        success: json['success'] ?? false,
        data: json['data'] != null
            ? OnboardingDataResponse.fromJson(json['data'])
            : null,
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.toJson(),
        'errorCode': errorCode,
      };
}

class OnboardingDataResponse {
  final List<OnboardingItemResponse> onboardingList;
  final List<TranslationItemResponse> translationList;

  OnboardingDataResponse({
    required this.onboardingList,
    required this.translationList,
  });

  factory OnboardingDataResponse.fromJson(Map<String, dynamic> json) =>
      OnboardingDataResponse(
        onboardingList: (json['onboardingList'] as List?)
                ?.map((e) => OnboardingItemResponse.fromJson(e))
                .toList() ??
            [],
        translationList: (json['translationList'] as List?)
                ?.map((e) => TranslationItemResponse.fromJson(e))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'onboardingList': onboardingList.map((e) => e.toJson()).toList(),
        'translationList': translationList.map((e) => e.toJson()).toList(),
      };
}

class OnboardingItemResponse {
  final int onboardingId;
  final String title;
  final String description;
  final String image;

  OnboardingItemResponse({
    required this.onboardingId,
    required this.title,
    required this.description,
    required this.image,
  });

  factory OnboardingItemResponse.fromJson(Map<String, dynamic> json) =>
      OnboardingItemResponse(
        onboardingId: json['onboardingId'] ?? 0,
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        image: json['image'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'onboardingId': onboardingId,
        'title': title,
        'description': description,
        'image': image,
      };
}

