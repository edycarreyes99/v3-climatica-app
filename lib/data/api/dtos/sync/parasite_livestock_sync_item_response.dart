class ParasiteLivestockSyncItemResponse {
  final int parasiteLivestockId;
  final String name;
  final int parasiteLivestockClassificationId;
  final String scientificallyName;
  final bool status;
  final String? thumbnail;

  ParasiteLivestockSyncItemResponse({
    required this.parasiteLivestockId,
    required this.name,
    required this.parasiteLivestockClassificationId,
    required this.scientificallyName,
    required this.status,
    this.thumbnail
  });

  factory ParasiteLivestockSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteLivestockSyncItemResponse(
      parasiteLivestockId: json['parasiteLivestockId'] ?? 0,
      name: json['name'] ?? '',
      parasiteLivestockClassificationId: json['parasiteLivestockClassificationId'] ?? 0,
      scientificallyName: json['scientificallyName'] ?? '',
      status: json['status'] ?? false,
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parasiteLivestockId': parasiteLivestockId,
      'name': name,
      'parasiteLivestockClassificationId': parasiteLivestockClassificationId,
      'scientificallyName': scientificallyName,
      'status': status,
      'thumbnail': thumbnail
    };
  }
}
