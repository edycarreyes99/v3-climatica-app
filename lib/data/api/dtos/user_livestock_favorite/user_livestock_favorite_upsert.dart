class UserLivestockFavoriteUpsert {
  final int livestockId;

  UserLivestockFavoriteUpsert({required this.livestockId});

  Map<String, dynamic> toJson() => {"livestockId": livestockId};

  factory UserLivestockFavoriteUpsert.fromJson(Map<String, dynamic> json) {
    return UserLivestockFavoriteUpsert(livestockId: json['livestockId'] ?? 0);
  }
}
