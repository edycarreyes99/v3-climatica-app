class InsertFarmResponse {
  final bool success;
  final int? data;
  final int? errorCode;

  InsertFarmResponse({required this.success, this.data, this.errorCode});

  factory InsertFarmResponse.fromJson(Map<String, dynamic> json) =>
      InsertFarmResponse(
        success: json["success"] ?? false,
        data: json["data"],
        errorCode: json["errorCode"],
      );

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data,
    'errorCode': errorCode,
  };
}
