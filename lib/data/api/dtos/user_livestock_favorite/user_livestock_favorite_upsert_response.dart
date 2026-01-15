class UserLivestockFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserLivestockFavoriteUpsertResponse({required this.success, this.data, this.errorCode});

  factory UserLivestockFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserLivestockFavoriteUpsertResponse(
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
