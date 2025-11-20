class UserTypeModel {
  final int userTypeId;
  final String name;
  final String description;
  final String imageUrl;
  final bool status;

  UserTypeModel({
    required this.userTypeId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.status,
  });

  factory UserTypeModel.fromJson(Map<String, dynamic> json) => UserTypeModel(
    userTypeId: json["UserTypeId"] ?? 0,
    name: json["Name"] ?? "",
    description: json["Description"] ?? "",
    imageUrl: json["ImageUrl"] ?? "",
    status: json["Status"] ?? false,
  );

  Map<String, dynamic> toJson() => {
    "UserTypeId": userTypeId,
    "Name": name,
    "Description": description,
    "ImageUrl": imageUrl,
    "Status": status,
  };
}
