class UserDiseaseCropFavoriteUpsert {
  final int diseaseCropId;

  UserDiseaseCropFavoriteUpsert({required this.diseaseCropId});

  Map<String, dynamic> toJson() => {'diseaseCropId': diseaseCropId};
}
