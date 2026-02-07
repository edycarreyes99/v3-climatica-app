import 'package:v3_climatica_app/core/enums/library_item_type_enum.dart';
import 'package:v3_climatica_app/core/enums/library_search_category_enum.dart';

class LibrarySearchItem {
  final int id; 
  final String title;
  final String? subtitle;
  final LibraryItemTypeEnum type;
  final LibrarySearchCategoryEnum category;

  const LibrarySearchItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.type,
    required this.category,
  });
}
