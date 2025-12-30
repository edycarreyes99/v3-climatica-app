class UserPestFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserPestFavoriteUpsertResponse({required this.success, this.data, this.errorCode});

  factory UserPestFavoriteUpsertResponse.fromJson(Map<String, dynamic> json) =>
      UserPestFavoriteUpsertResponse(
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
