class LivestockCharacteristicModel {
  final int livestockCharacteristicId;
  final int livestockId;
  final int livestockCharacteristicTypeId;
  final String description;
  final bool status;

  LivestockCharacteristicModel({
    required this.livestockCharacteristicId,
    required this.livestockId,
    required this.livestockCharacteristicTypeId,
    required this.description,
    required this.status,
  });
}
