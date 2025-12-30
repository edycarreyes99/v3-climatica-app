class UserDiseaseCropFavoriteSyncItemResponse {
  final int userId;
  final int diseaseCropId;

  UserDiseaseCropFavoriteSyncItemResponse({required this.userId, required this.diseaseCropId});

  factory UserDiseaseCropFavoriteSyncItemResponse.fromJson(Map<String, dynamic> json) =>
      UserDiseaseCropFavoriteSyncItemResponse(
        userId: json['userId'] ?? 0,
        diseaseCropId: json['diseaseCropId'] ?? 0,
      );

  Map<String, dynamic> toJson() => {'userId': userId, 'diseaseCropId': diseaseCropId};
}
