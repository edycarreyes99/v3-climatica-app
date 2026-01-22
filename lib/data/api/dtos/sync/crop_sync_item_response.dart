class CropSyncItemResponse {
  final int cropId;
  final String name;
  final String? homologation;
  final String iconUrl;
  final bool status;

  CropSyncItemResponse({
    required this.cropId,
    required this.name,
    required this.homologation,
    required this.iconUrl,
    required this.status,
  });

  factory CropSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      CropSyncItemResponse(
        cropId: json['cropId'] ?? 0,
        name: json['name'] ?? '',
        homologation: json['homologation'],
        iconUrl: json['iconUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'name': name,
    'homologation': homologation,
    'iconUrl': iconUrl,
    'status': status,
  };
}
