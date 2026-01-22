class UserDiseaseLivestockFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserDiseaseLivestockFavoriteUpsertResponse({required this.success, this.data, this.errorCode});

  factory UserDiseaseLivestockFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserDiseaseLivestockFavoriteUpsertResponse(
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
