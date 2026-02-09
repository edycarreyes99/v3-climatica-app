class UserCropFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserCropFavoriteUpsertResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory UserCropFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserCropFavoriteUpsertResponse(
        success: json["success"] ?? false,
        data: json["data"] ?? false,
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data,
    'errorCode': errorCode,
  };
}
