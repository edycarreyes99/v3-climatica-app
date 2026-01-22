class UserParasiteLivestockFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserParasiteLivestockFavoriteUpsertResponse({required this.success, this.data, this.errorCode});

  factory UserParasiteLivestockFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserParasiteLivestockFavoriteUpsertResponse(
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
