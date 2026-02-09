class UserPastureFavoriteUpsert {
  final int pastureId;

  UserPastureFavoriteUpsert({required this.pastureId});

  Map<String, dynamic> toJson() => {
        'pastureId': pastureId,
      };
}
