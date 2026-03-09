class AnswerModel {
  final int questionId;
  final bool answerBoolean;

  AnswerModel({
    required this.questionId,
    required this.answerBoolean,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      questionId: json['questionId'] ?? 0,
      answerBoolean: json['answerBoolean'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'answerBoolean': answerBoolean,
    };
  }
}
