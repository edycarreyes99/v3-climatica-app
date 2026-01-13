class LivestockCharacteristicTypeSyncItemResponse {
  final int livestockCharacteristicTypeId;
  final String name;
  final bool status;

  LivestockCharacteristicTypeSyncItemResponse({
    required this.livestockCharacteristicTypeId,
    required this.name,
    required this.status,
  });

  factory LivestockCharacteristicTypeSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockCharacteristicTypeSyncItemResponse(
        livestockCharacteristicTypeId: json['livestockCharacteristicTypeId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'livestockCharacteristicTypeId': livestockCharacteristicTypeId,
    'name': name,
    'status': status,
  };
}
