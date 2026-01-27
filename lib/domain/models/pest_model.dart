class PestModel {
  final int pestId;
  final String name;
  final String scientificallyName;
  final String description;
  final String damageCause;
  final String controlMeasures;
  final bool status;
  final String? thumbnail;

  PestModel({
    required this.pestId,
    required this.name,
    required this.scientificallyName,
    required this.description,
    required this.damageCause,
    required this.controlMeasures,
    required this.status,
    this.thumbnail
  });
}
