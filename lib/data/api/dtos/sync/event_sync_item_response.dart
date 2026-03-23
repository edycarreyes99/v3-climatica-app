class EventSyncItemResponse {
  final int eventId;
  final String name;
  final String description;

  EventSyncItemResponse({
    required this.eventId,
    required this.name,
    required this.description,
  });

  factory EventSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      EventSyncItemResponse(
        eventId: json['eventId'] ?? 0,
        name: json['name'] ?? '',
        description: json['description'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'name': name,
        'description': description,
      };
}
