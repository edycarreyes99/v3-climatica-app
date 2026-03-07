class ResilienceLevelSyncItemResponse {
  final int resilienceLevelId;
  final String name;
  final String message;
  final String criteria;
  final int scoreMin;
  final int scoreMax;
  final String imageUrl;

  ResilienceLevelSyncItemResponse({
    required this.resilienceLevelId,
    required this.name,
    required this.message,
    required this.criteria,
    required this.scoreMin,
    required this.scoreMax,
    required this.imageUrl,
  });

  factory ResilienceLevelSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return ResilienceLevelSyncItemResponse(
      resilienceLevelId: json['resilienceLevelId'] ?? 0,
      name: json['name'] ?? '',
      message: json['message'] ?? '',
      criteria: json['criteria'] ?? '',
      scoreMin: json['scoreMin'] ?? 0,
      scoreMax: json['scoreMax'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'resilienceLevelId': resilienceLevelId,
      'name': name,
      'message': message,
      'criteria': criteria,
      'scoreMin': scoreMin,
      'scoreMax': scoreMax,
      'imageUrl': imageUrl,
    };
  }
}
