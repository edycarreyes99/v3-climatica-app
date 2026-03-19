class AssessmentSyncItemResponse {
  final int assessmentId;
  final String name;
  final String description;
  final String imageUrl;

  AssessmentSyncItemResponse({
    required this.assessmentId,
    required this.name,
    required this.description,
    required this.imageUrl,
  });

  factory AssessmentSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return AssessmentSyncItemResponse(
      assessmentId: json['assessmentId'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'assessmentId': assessmentId,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
