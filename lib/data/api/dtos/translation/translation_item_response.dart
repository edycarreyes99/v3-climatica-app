class TranslationItemResponse {
  final int tableInfoId;
  final int recordId;
  final String columnName;
  final int languageId;
  final String translationText;

  TranslationItemResponse({
    required this.tableInfoId,
    required this.recordId,
    required this.columnName,
    required this.languageId,
    required this.translationText,
  });

  factory TranslationItemResponse.fromJson(Map<String, dynamic> json) =>
      TranslationItemResponse(
        tableInfoId: json['tableInfoId'] ?? 0,
        recordId: json['recordId'] ?? 0,
        columnName: json['columnName'] ?? '',
        languageId: json['languageId'] ?? 0,
        translationText: json['translationText'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'tableInfoId': tableInfoId,
        'recordId': recordId,
        'columnName': columnName,
        'languageId': languageId,
        'translationText': translationText,
      };
}
