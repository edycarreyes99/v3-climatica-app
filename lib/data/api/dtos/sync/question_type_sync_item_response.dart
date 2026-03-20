class QuestionTypeSyncItemResponse {
  final int questionTypeId;
  final String name;

  QuestionTypeSyncItemResponse({
    required this.questionTypeId,
    required this.name,
  });

  factory QuestionTypeSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return QuestionTypeSyncItemResponse(
      questionTypeId: json['questionTypeId'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionTypeId': questionTypeId,
      'name': name,
    };
  }
}
