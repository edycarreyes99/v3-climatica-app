class UserDiseaseCropFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserDiseaseCropFavoriteUpsertResponse({required this.success, this.data, this.errorCode});

  factory UserDiseaseCropFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserDiseaseCropFavoriteUpsertResponse(
        success: json["success"] ?? false,
        data: json["data"] ?? false,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data ?? false,
    'errorCode': errorCode,
  };
}
