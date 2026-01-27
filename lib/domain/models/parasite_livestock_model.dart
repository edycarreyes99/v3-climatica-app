class ParasiteLivestockModel {
  final int parasiteLivestockId;
  final String name;
  final int parasiteLivestockClassificationId;
  final String scientificallyName;
  final bool status;
  final String? thumbnail;

  ParasiteLivestockModel({
    required this.parasiteLivestockId,
    required this.name,
    required this.parasiteLivestockClassificationId,
    required this.scientificallyName,
    required this.status,
    this.thumbnail,
  });
}
