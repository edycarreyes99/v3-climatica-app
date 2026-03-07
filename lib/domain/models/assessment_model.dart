class AssessmentModel {
  final int assessmentId;
  final String name;
  final String description;
  final String imageUrl;

  AssessmentModel({
    required this.assessmentId,
    required this.name,
    required this.description,
    required this.imageUrl,
  });

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    return AssessmentModel(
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
