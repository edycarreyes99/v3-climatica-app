import 'package:floor/floor.dart';

@Entity(tableName: 'FarmHighlight')
class FarmHighlightEntity {
  @primaryKey
  final int? farmHighlightId;
  final String imageUrl;
  final String name;
  final String description;
  final int type;
  final int id;

  FarmHighlightEntity({
    this.farmHighlightId,
    required this.imageUrl,
    required this.name,
    required this.description,
    required this.type,
    required this.id,
  });
}
