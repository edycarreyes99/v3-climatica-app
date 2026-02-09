class UserCropFavoriteUpsert {
  final int cropId;

  UserCropFavoriteUpsert({required this.cropId});

  Map<String, dynamic> toJson() => {"cropId": cropId};

  factory UserCropFavoriteUpsert.fromJson(Map<String, dynamic> json) {
    return UserCropFavoriteUpsert(cropId: json['cropId'] ?? 0);
  }
}
