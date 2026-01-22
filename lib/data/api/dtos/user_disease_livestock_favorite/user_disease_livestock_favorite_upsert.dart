class UserDiseaseLivestockFavoriteUpsert {
  final int diseaseLivestockId;

  UserDiseaseLivestockFavoriteUpsert({required this.diseaseLivestockId});

  Map<String, dynamic> toJson() => {"diseaseLivestockId": diseaseLivestockId};

  factory UserDiseaseLivestockFavoriteUpsert.fromJson(Map<String, dynamic> json) {
    return UserDiseaseLivestockFavoriteUpsert(
      diseaseLivestockId: json['diseaseLivestockId'] ?? 0,
    );
  }
}
