class SubmissionSyncItemResponse {
  final int submissionId;
  final int assessmentId;
  final int userId;
  final DateTime submittedAt;
  final int totalScore;

  SubmissionSyncItemResponse({
    required this.submissionId,
    required this.assessmentId,
    required this.userId,
    required this.submittedAt,
    required this.totalScore,
  });

  factory SubmissionSyncItemResponse.fromJson(Map<String, dynamic> json) {
    return SubmissionSyncItemResponse(
      submissionId: json['submissionId'] ?? 0,
      assessmentId: json['assessmentId'] ?? 0,
      userId: json['userId'] ?? 0,
      submittedAt: json['submittedAt'] != null 
          ? DateTime.parse(json['submittedAt']) 
          : DateTime.now(),
      totalScore: json['totalScore'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'submissionId': submissionId,
      'assessmentId': assessmentId,
      'userId': userId,
      'submittedAt': submittedAt.toIso8601String(),
      'totalScore': totalScore,
    };
  }
}
