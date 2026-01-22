import 'package:floor/floor.dart';

@Entity(tableName: 'Gender')
class GenderEntity {
  @PrimaryKey()
  final int genderId;
  final String name;
  final bool status;

  GenderEntity({required this.genderId, required this.name, required this.status});
}
