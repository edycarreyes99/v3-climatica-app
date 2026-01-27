class PastureSyncItemResponse {
  final int pastureId;
  final String name;
  final String iconUrl;
  final bool status;
  final String? thumbnail;

  PastureSyncItemResponse({
    required this.pastureId,
    required this.name,
    required this.iconUrl,
    required this.status,
    this.thumbnail
  });

  factory PastureSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      PastureSyncItemResponse(
        pastureId: json['pastureId'] ?? 0,
        name: json['name'] ?? '',
        iconUrl: json['iconUrl'] ?? '',
        status: json['status'] ?? false,
        thumbnail: json['thumbnail'],
      );

  Map<String, dynamic> toJson() => {
    'pastureId': pastureId,
    'name': name,
    'iconUrl': iconUrl,
    'status': status,
    'thumbnail': thumbnail
  };
}
