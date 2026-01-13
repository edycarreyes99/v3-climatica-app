class ParasiteLivestockDamageSyncItemResponse {
  final int parasiteLivestockDamageId;
  final int parasiteLivestockId;
  final String description;
  final int position;

  ParasiteLivestockDamageSyncItemResponse({
    required this.parasiteLivestockDamageId,
    required this.parasiteLivestockId,
    required this.description,
    required this.position,
  });

  factory ParasiteLivestockDamageSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteLivestockDamageSyncItemResponse(
      parasiteLivestockDamageId: json['parasiteLivestockDamageId'] ?? 0,
      parasiteLivestockId: json['parasiteLivestockId'] ?? 0,
      description: json['description'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parasiteLivestockDamageId': parasiteLivestockDamageId,
      'parasiteLivestockId': parasiteLivestockId,
      'description': description,
      'position': position,
    };
  }
}
