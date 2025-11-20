import 'package:v3_climatica_app/data/api/dtos/translation/translation_item_response.dart';

List<Map<String, dynamic>> applyTranslationToData({
  required int tableId,
  required String primaryKey,
  required List<dynamic> data,
  required List<TranslationItemResponse> translations,
}) {
  if (data.isEmpty || translations.isEmpty) {
    return data.cast<Map<String, dynamic>>();
  }

  return data.map((item) {
    // convert item to map , for save original item
    final Map<String, dynamic> itemMap = Map<String, dynamic>.from(
      item is Map ? item : item.toJson(),
    );

    final recordId = itemMap[primaryKey];
    if (recordId == null) return itemMap;

    final translated = Map<String, dynamic>.from(itemMap);

    // created keyMap case-insensitive
    final keyMap = translated.map(
      (key, value) => MapEntry(key.toLowerCase(), key),
    );

    // filter by table id
    final recordTranslations = translations.where(
      (t) => t.tableInfoId == tableId && t.recordId == recordId,
    );

    for (final t in recordTranslations) {
      final normalizedColumn = t.columnName.toLowerCase();
      // Check if that column exists, ignoring case letters
      if (keyMap.containsKey(normalizedColumn)) {
        final realKey = keyMap[normalizedColumn]!;
        translated[realKey] = t.translationText;
      }
    }

    return translated;
  }).toList();
}
