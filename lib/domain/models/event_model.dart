class EventModel {
  final int eventId;
  final String name;

  EventModel({
    required this.eventId,
    required this.name
  });

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
    eventId: json["achievementId"] ?? 0,
    name: json["name"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "eventId": eventId,
    "name": name,
  };
}
