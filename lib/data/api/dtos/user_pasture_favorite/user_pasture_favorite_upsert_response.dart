class UserPastureFavoriteUpsertResponse {
  final bool success;
  final bool? data;
  final int? errorCode;

  UserPastureFavoriteUpsertResponse({
    required this.success,
    this.data,
    this.errorCode,
  });

  factory UserPastureFavoriteUpsertResponse.fromJson(
    Map<String, dynamic> json,
  ) => UserPastureFavoriteUpsertResponse(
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
