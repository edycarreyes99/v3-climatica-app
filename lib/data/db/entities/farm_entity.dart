import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';
import 'package:v3_climatica_app/data/db/entities/department_entity.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

@Entity(
  tableName: 'Farm',
  foreignKeys: [
    ForeignKey(
      childColumns: ['userId'],
      parentColumns: ['userId'],
      entity: UserEntity,
    ),

    ForeignKey(
      childColumns: ['measurementUnitId'],
      parentColumns: ['measurementUnitId'],
      entity: MeasurementUnitEntity,
    ),

    ForeignKey(
      childColumns: ['landTenureId'],
      parentColumns: ['landTenureId'],
      entity: LandTenureEntity,
    ),

    ForeignKey(
      childColumns: ['countryId'],
      parentColumns: ['countryId'],
      entity: CountryEntity,
    ),

    ForeignKey(
      childColumns: ['departmentId'],
      parentColumns: ['departmentId'],
      entity: DepartmentEntity,
      onDelete: ForeignKeyAction.setNull,
    ),
  ],
)
class FarmEntity {
  @primaryKey
  final int? farmId;

  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final int countryId;
  final int userId;
  final String uuid;

  FarmEntity({
    this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    required this.countryId,
    required this.userId,
    required this.uuid,
    this.departmentId,
  });
}
