class QuestionModel {
  final int questionId;
  final int assessmentId;
  final int questionTypeId;
  final String name;
  final String positiveMessage;
  final String negativeMessage;
  final String positiveTitle;
  final String negativeTitle;
  final int positiveScore;
  final int negativeScore;
  final String imageUrl;
  final String positiveImageUrl;
  final String negativeImageUrl;
  final int? dependencyQuestionId;
  final bool? dependencyAnswer;
  final bool? autoAnswer;

  QuestionModel({
    required this.questionId,
    required this.assessmentId,
    required this.questionTypeId,
    required this.name,
    required this.positiveMessage,
    required this.negativeMessage,
    required this.positiveTitle,
    required this.negativeTitle,
    required this.positiveScore,
    required this.negativeScore,
    required this.imageUrl,
    required this.positiveImageUrl,
    required this.negativeImageUrl,
    this.dependencyQuestionId,
    this.dependencyAnswer,
    this.autoAnswer,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      questionId: json['questionId'] ?? 0,
      assessmentId: json['assessmentId'] ?? 0,
      questionTypeId: json['questionTypeId'] ?? 0,
      name: json['name'] ?? '',
      positiveMessage: json['positiveMessage'] ?? '',
      negativeMessage: json['negativeMessage'] ?? '',
      positiveTitle: json['positiveTitle'] ?? '',
      negativeTitle: json['negativeTitle'] ?? '',
      positiveScore: json['positiveScore'] ?? 0,
      negativeScore: json['negativeScore'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      positiveImageUrl: json['positiveImageUrl'] ?? '',
      negativeImageUrl: json['negativeImageUrl'] ?? '',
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
      'positiveTitle': positiveTitle,
      'negativeTitle': negativeTitle,
      'positiveScore': positiveScore,
      'negativeScore': negativeScore,
      'imageUrl': imageUrl,
      'positiveImageUrl': positiveImageUrl,
      'negativeImageUrl': negativeImageUrl,
      'dependencyQuestionId': dependencyQuestionId,
      'dependencyAnswer': dependencyAnswer,
      'autoAnswer': autoAnswer,
    };
  }
}
