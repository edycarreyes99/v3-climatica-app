class LivestockCharacteristicSyncItemResponse {
  final int livestockCharacteristicId;
  final int livestockId;
  final int livestockCharacteristicTypeId;
  final String description;
  final bool status;

  LivestockCharacteristicSyncItemResponse({
    required this.livestockCharacteristicId,
    required this.livestockId,
    required this.livestockCharacteristicTypeId,
    required this.description,
    required this.status,
  });

  factory LivestockCharacteristicSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockCharacteristicSyncItemResponse(
        livestockCharacteristicId: json['livestockCharacteristicId'] ?? 0,
        livestockId: json['livestockId'] ?? 0,
        livestockCharacteristicTypeId: json['livestockCharacteristicTypeId'] ?? 0,
        description: json['description'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'livestockCharacteristicId': livestockCharacteristicId,
    'livestockId': livestockId,
    'livestockCharacteristicTypeId': livestockCharacteristicTypeId,
    'description': description,
    'status': status,
  };
}
