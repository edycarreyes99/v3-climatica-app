class DiseaseCropSyncItemResponse {
  final int diseaseCropId;
  final String name;
  final String scientificallyName;
  final String description;
  final String symptom;
  final String controlMeasure;
  final bool status;
  final String? thumbnail;

  DiseaseCropSyncItemResponse({
    required this.diseaseCropId,
    required this.name,
    required this.scientificallyName,
    required this.description,
    required this.symptom,
    required this.controlMeasure,
    required this.status,
    this.thumbnail
  });

  factory DiseaseCropSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return DiseaseCropSyncItemResponse(
      diseaseCropId: json['diseaseCropId'] ?? 0,
      name: json['name'] ?? '',
      scientificallyName: json['scientificallyName'] ?? '',
      description: json['description'] ?? '',
      symptom: json['symptom'] ?? '',
      controlMeasure: json['controlMeasure'] ?? '',
      status: json['status'] ?? false,
      thumbnail: json['thumbnail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseCropId': diseaseCropId,
      'name': name,
      'scientificallyName': scientificallyName,
      'description': description,
      'symptom': symptom,
      'controlMeasure': controlMeasure,
      'status': status,
      'thumbnail': thumbnail
    };
  }
}
