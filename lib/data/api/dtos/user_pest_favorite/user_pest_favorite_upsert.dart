class UserPestFavoriteUpsert {
  final int pestId;

  UserPestFavoriteUpsert({required this.pestId});

  Map<String, dynamic> toJson() => {'pestId': pestId};
}
