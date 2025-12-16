class UploadImageToCdnResponse {
  final String? field;

  UploadImageToCdnResponse({this.field});

  factory UploadImageToCdnResponse.fromJson(Map<String, dynamic> json) {
    return UploadImageToCdnResponse(
      field: json['field'] as String?,
    );
  }
}
