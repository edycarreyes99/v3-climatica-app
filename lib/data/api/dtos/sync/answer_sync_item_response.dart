class AnswerSyncItemResponse {
  final String answerId;
  final int submissionId;
  final int questionId;
  final bool answerBoolean;

  AnswerSyncItemResponse({
    required this.answerId,
    required this.submissionId,
    required this.questionId,
    required this.answerBoolean,
  });

  factory AnswerSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return AnswerSyncItemResponse(
      answerId: json['answerId']?.toString() ?? '',
      submissionId: json['submissionId'] ?? 0,
      questionId: json['questionId'] ?? 0,
      answerBoolean: json['answerBoolean'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'answerId': answerId,
      'submissionId': submissionId,
      'questionId': questionId,
      'answerBoolean': answerBoolean,
    };
  }
}
