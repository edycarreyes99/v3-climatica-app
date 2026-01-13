class UserParasiteLivestockFavoriteUpsert {
  final int parasiteLivestockId;

  UserParasiteLivestockFavoriteUpsert({required this.parasiteLivestockId});

  Map<String, dynamic> toJson() => {"parasiteLivestockId": parasiteLivestockId};

  factory UserParasiteLivestockFavoriteUpsert.fromJson(Map<String, dynamic> json) {
    return UserParasiteLivestockFavoriteUpsert(
      parasiteLivestockId: json['parasiteLivestockId'] ?? 0,
    );
  }
}
