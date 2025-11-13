class OnboardingResponse {
  final bool success;
  final List<OnBoardingDataResponse>? data;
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
            ? List<OnBoardingDataResponse>.from(
                (json['data'] as List)
                    .map((item) => OnBoardingDataResponse.fromJson(item)),
              )
            : null,
        errorCode: json['errorCode'],
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data?.map((item) => item.toJson()).toList(),
        'errorCode': errorCode,
      };
}

class OnBoardingDataResponse {
  final String title;
  final String description;
  final String image;

  OnBoardingDataResponse({
    required this.title,
    required this.description,
    required this.image,
  });

  factory OnBoardingDataResponse.fromJson(Map<String, dynamic> json) =>
      OnBoardingDataResponse(
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        image: json['image'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'image': image,
      };
}
