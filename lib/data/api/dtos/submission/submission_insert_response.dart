import 'package:v3_climatica_app/data/api/dtos/sync/submission_sync_item_response.dart';

class SubmissionInsertResponse {
  final int resilienceScore;
  final int resilienceLevelId;
  final SubmissionSyncItemResponse submission;

  SubmissionInsertResponse({
    required this.resilienceScore,
    required this.resilienceLevelId,
    required this.submission,
  });

  factory SubmissionInsertResponse.fromJson(Map<String, dynamic> json) {
    print("Submission response: $json");
    final data = json['data'] != null ? json['data'] as Map<String, dynamic> : json;
    
    return SubmissionInsertResponse(
      resilienceScore: data['resilienceScore'] ?? 0,
      resilienceLevelId: data['resilienceLevelId'] ?? 1,
      submission: SubmissionSyncItemResponse.fromJson(data['submission']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'resilienceScore': resilienceScore,
      'resilienceLevelId': resilienceLevelId,
      'submission': submission.toJson(),
    };
  }
}
