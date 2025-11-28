class LivestockSyncItemResponse {
  final int livestockId;
  final String name;
  final String imageUrl;
  final bool status;

  LivestockSyncItemResponse({
    required this.livestockId,
    required this.name,
    required this.imageUrl,
    required this.status,
  });

  factory LivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'name': name,
    'imageUrl': imageUrl,
    'status': status,
  };
}
