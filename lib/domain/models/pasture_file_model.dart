class PastureFileModel {
  final int pastureId;
  final int fileId;
  final String imageUrl;

  PastureFileModel({
    required this.pastureId,
    required this.fileId,
    required this.imageUrl,
  });

  factory PastureFileModel.fromJson(Map<String, dynamic> json) {
    return PastureFileModel(
      pastureId: json["pastureId"] ?? 0,
      fileId: json["fileId"] ?? 0,
      imageUrl: json["imageUrl"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pastureId": pastureId,
      "fileId": fileId,
      "imageUrl": imageUrl,
    };
  }
}
