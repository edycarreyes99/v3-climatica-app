class PastureSyncItemResponse {
  final int pastureId;
  final String name;
  final String imageUrl;
  final bool status;

  PastureSyncItemResponse({
    required this.pastureId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory PastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'pastureId': pastureId,
    'name': name,
    'imageUrl': imageUrl,
    'status': status,
  };
}
