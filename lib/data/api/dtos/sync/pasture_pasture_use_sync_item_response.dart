class PasturePastureUseSyncItemResponse {
  final int pastureId;
  final int pastureUseId;

  PasturePastureUseSyncItemResponse({
    required this.pastureId,
    required this.pastureUseId,
  });

  factory PasturePastureUseSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PasturePastureUseSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        pastureUseId: json['pastureUseId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'pastureId': pastureId,
    'pastureUseId': pastureUseId,
  };
}
