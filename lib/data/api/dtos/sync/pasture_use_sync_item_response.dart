class PastureUseSyncItemResponse {
  final int pastureUseId;
  final String name;
  final bool status;

  PastureUseSyncItemResponse({
    required this.pastureUseId,
    required this.name,
    required this.status,
  });

  factory PastureUseSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureUseSyncItemResponse(
        pastureUseId: json['pastureUseId'] ?? 0,
        name: json['name'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'pastureUseId': pastureUseId,
    'name': name,
    'status': status,
  };
}
