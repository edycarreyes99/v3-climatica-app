class QuestionSyncItemResponse {
  final int questionId;
  final int assessmentId;
  final int questionTypeId;
  final String name;
  final String positiveMessage;
  final String negativeMessage;
  final int positiveScore;
  final int negativeScore;

  final String imageUrl;
  final String positiveImageUrl;
  final String negativeImageUrl;
  final String positiveTitle;
  final String negativeTitle;
  final int? dependencyQuestionId;
  final bool? dependencyAnswer;
  final bool? autoAnswer;

  QuestionSyncItemResponse({
    required this.questionId,
    required this.assessmentId,
    required this.questionTypeId,
    required this.name,
    required this.positiveMessage,
    required this.negativeMessage,
    required this.positiveScore,
    required this.negativeScore,
    required this.imageUrl,
    required this.positiveImageUrl,
    required this.negativeImageUrl,
    required this.positiveTitle,
    required this.negativeTitle,
    this.dependencyQuestionId,
    this.dependencyAnswer,
    this.autoAnswer,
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
      imageUrl: json['imageUrl'] ?? '',
      positiveImageUrl: json['positiveImageUrl'] ?? '',
      negativeImageUrl: json['negativeImageUrl'] ?? '',
      positiveTitle: json['positiveTitle'] ?? '',
      negativeTitle: json['negativeTitle'] ?? '',
      dependencyQuestionId: json['dependencyQuestionId'],
      dependencyAnswer: json['dependencyAnswer'],
      autoAnswer: json['autoAnswer'],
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
      'imageUrl': imageUrl,
      'positiveImageUrl': positiveImageUrl,
      'negativeImageUrl': negativeImageUrl,
      'positiveTitle': positiveTitle,
      'negativeTitle': negativeTitle,
      'dependencyQuestionId': dependencyQuestionId,
      'dependencyAnswer': dependencyAnswer,
      'autoAnswer': autoAnswer,
    };
  }
}
