import 'package:floor/floor.dart';

/// Represents Service stored locally.
@Entity(tableName: 'Service')
class ServiceEntity {

  @primaryKey
  final int serviceId;

  /// Service name
  final String name;

  /// image URL
  final String nameKey;

  /// status of Service
  final bool status;

  ServiceEntity({
    required this.serviceId,
    required this.name,
    required this.nameKey,
    required this.status,
  });
}
