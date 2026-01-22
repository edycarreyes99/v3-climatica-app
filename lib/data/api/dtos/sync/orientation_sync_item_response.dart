class OrientationSyncItemResponse {
  final int orientationId;
  final String name;
  final bool status;

  OrientationSyncItemResponse({
    required this.orientationId,
    required this.name,
    required this.status,
  });

  factory OrientationSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      OrientationSyncItemResponse(
        orientationId: json['orientationId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {'orientationId': orientationId, 'name': name, 'status': status};
}
