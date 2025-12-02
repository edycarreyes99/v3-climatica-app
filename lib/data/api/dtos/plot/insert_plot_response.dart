class InsertPlotResponse {
  final bool success;
  final int? data;
  final int? errorCode;

  InsertPlotResponse({required this.success, this.data, this.errorCode});

  factory InsertPlotResponse.fromJson(Map<String, dynamic> json) =>
      InsertPlotResponse(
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
