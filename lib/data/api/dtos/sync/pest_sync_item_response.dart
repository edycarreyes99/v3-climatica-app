class PestSyncItemResponse {
  final int pestId;
  final String name;
  final String scientificallyName;
  final String description;
  final String damageCause;
  final String controlMeasures;
  final bool status;
  final String? thumbnail;

  PestSyncItemResponse({
    required this.pestId,
    required this.name,
    required this.scientificallyName,
    required this.description,
    required this.damageCause,
    required this.controlMeasures,
    required this.status,
    this.thumbnail
  });

  factory PestSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return PestSyncItemResponse(
      pestId: json['pestId'] ?? 0,
      name: json['name'] ?? '',
      scientificallyName: json['scientificallyName'] ?? '',
      description: json['description'] ?? '',
      damageCause: json['damageCause'] ?? '',
      controlMeasures: json['controlMeasures'] ?? '',
      status: json['status'] ?? false,
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pestId': pestId,
      'name': name,
      'scientificallyName': scientificallyName,
      'description': description,
      'damageCause': damageCause,
      'controlMeasures': controlMeasures,
      'status': status,
      'thumbnail': thumbnail,
    };
  }
}
