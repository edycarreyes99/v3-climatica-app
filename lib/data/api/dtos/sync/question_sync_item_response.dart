class QuestionSyncItemResponse {
  final int questionId;
  final int assessmentId;
  final int questionTypeId;
  final String name;
  final String positiveMessage;
  final String negativeMessage;
  final int positiveScore;
  final int negativeScore;

  QuestionSyncItemResponse({
    required this.questionId,
    required this.assessmentId,
    required this.questionTypeId,
    required this.name,
    required this.positiveMessage,
    required this.negativeMessage,
    required this.positiveScore,
    required this.negativeScore,
  });

  factory QuestionSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return QuestionSyncItemResponse(
      questionId: json['questionId'] ?? 0,
      assessmentId: json['assessmentId'] ?? 0,
      questionTypeId: json['questionTypeId'] ?? 0,
      name: json['name'] ?? '',
      positiveMessage: json['positiveMessage'] ?? '',
      negativeMessage: json['negativeMessage'] ?? '',
      positiveScore: json['positiveScore'] ?? 0,
      negativeScore: json['negativeScore'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'assessmentId': assessmentId,
      'questionTypeId': questionTypeId,
      'name': name,
      'positiveMessage': positiveMessage,
      'negativeMessage': negativeMessage,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
    };
  }
}
