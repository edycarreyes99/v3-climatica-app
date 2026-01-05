class LivestockSyncItemResponse {
  final int livestockId;
  final String name;
  final String iconUrl;
  final bool status;

  LivestockSyncItemResponse({
    required this.livestockId,
    required this.name,
    required this.iconUrl,
    required this.status,
  });

  factory LivestockSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      LivestockSyncItemResponse(
        livestockId: json['livestockId'] ?? 0,
        name: json['name'] ?? '',
        iconUrl: json['iconUrl'] ?? '',
        status: json['status'] ?? false,
      );

  Map<String, dynamic> toJson() => {
    'livestockId': livestockId,
    'name': name,
    'iconUrl': iconUrl,
    'status': status,
  };
}
