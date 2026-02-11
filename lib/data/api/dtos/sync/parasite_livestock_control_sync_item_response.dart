class ParasiteLivestockControlSyncItemResponse {
  final int parasiteLivestockControlId;
  final int parasiteLivestockId;
  final int parasiteLivestockControlTypeId;
  final String description;
  final int position;

  ParasiteLivestockControlSyncItemResponse({
    required this.parasiteLivestockControlId,
    required this.parasiteLivestockId,
    required this.parasiteLivestockControlTypeId,
    required this.description,
    required this.position,
  });

  factory ParasiteLivestockControlSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteLivestockControlSyncItemResponse(
      parasiteLivestockControlId: json['parasiteLivestockControlId'] ?? 0,
      parasiteLivestockId: json['parasiteLivestockId'] ?? 0,
      parasiteLivestockControlTypeId: json['parasiteLivestockControlTypeId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parasiteLivestockControlId': parasiteLivestockControlId,
      'parasiteLivestockId': parasiteLivestockId,
      'parasiteLivestockControlTypeId': parasiteLivestockControlTypeId,
      'description': description,
      'position': position,
    };
  }
}
