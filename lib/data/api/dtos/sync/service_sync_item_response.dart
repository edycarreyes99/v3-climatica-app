class ServiceSyncItemResponse {
  final int serviceId;
  final String name;
  final String nameKey;
  final bool status;

  ServiceSyncItemResponse({
    required this.serviceId,
    required this.name,
    required this.nameKey,
    required this.status,
  });

  factory ServiceSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      ServiceSyncItemResponse(
        serviceId: json['serviceId'] ?? 0,
        name: json['name'] ?? '',
        nameKey: json['nameKey'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'name': name,
    'nameKey': nameKey,
    'status': status,
  };
}
