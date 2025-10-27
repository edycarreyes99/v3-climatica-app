import 'package:floor/floor.dart';

@Entity(tableName: 'Categories')
class CategoryEntity {
  @PrimaryKey()
  final int categoryId;

  final String name;

  CategoryEntity({required this.categoryId, required this.name});
}
