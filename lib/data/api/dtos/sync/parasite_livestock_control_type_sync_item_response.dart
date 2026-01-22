class ParasiteLivestockControlTypeSyncItemResponse {
  final int parasiteLivestockControlTypeId;
  final String name;
  final bool status;

  ParasiteLivestockControlTypeSyncItemResponse({
    required this.parasiteLivestockControlTypeId,
    required this.name,
    required this.status,
  });

  factory ParasiteLivestockControlTypeSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ParasiteLivestockControlTypeSyncItemResponse(
      parasiteLivestockControlTypeId: json['parasiteLivestockControlTypeId'] ?? 0,
      name: json['name'] ?? '',
      status: json['status'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parasiteLivestockControlTypeId': parasiteLivestockControlTypeId,
      'name': name,
      'status': status,
    };
  }
}
