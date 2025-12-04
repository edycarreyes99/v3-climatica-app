import 'package:v3_climatica_app/data/api/dtos/sync/crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/department_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/land_tenure_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/measurement_unit_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/onboarding_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_types_data_response.dart';

class CatalogSyncResponse {
  final bool success;
  final CatalogsSyncData data;

  CatalogSyncResponse({
    required this.success,
    required this.data,
  });

  factory CatalogSyncResponse.fromJson(Map<String, dynamic> json) {
    return CatalogSyncResponse(
      success: json['success'] ?? false,
      data: CatalogsSyncData.fromJson(json['data'] ?? {}),
    );
  }
}

class CatalogsSyncData {
  final List<CropSyncItemResponse> cropList;
  final List<LivestockSyncItemResponse> livestockList;
  final List<PastureSyncItemResponse> pastureList;
  final OnboardingDataResponse onboarding;
  final UserTypesDataResponse userType;
  final List<DepartmentSyncItemResponse> departmentList;
  final MeasurementUnitDataResponse measurementUnit;
  final LandTenureDataResponse landTenure;

  CatalogsSyncData({
    required this.cropList,
    required this.livestockList,
    required this.pastureList,
    required this.onboarding,
    required this.userType,
    required this.departmentList,
    required this.measurementUnit,
    required this.landTenure,
  });

  factory CatalogsSyncData.fromJson(Map<String, dynamic> json) {
    return CatalogsSyncData(
      cropList: (json['cropList'] as List? ?? [])
          .map((e) => CropSyncItemResponse.fromJson(e))
          .toList(),
      livestockList: (json['livestockList'] as List? ?? [])
          .map((e) => LivestockSyncItemResponse.fromJson(e))
          .toList(),
      pastureList: (json['pastureList'] as List? ?? [])
          .map((e) => PastureSyncItemResponse.fromJson(e))
          .toList(),
      onboarding: OnboardingDataResponse.fromJson(json['onboarding'] ?? {}),
      userType: UserTypesDataResponse.fromJson(json['userType'] ?? {}),
      departmentList: (json['departmentsList'] as List? ?? [])
          .map((e) => DepartmentSyncItemResponse.fromJson(e))
          .toList(),
      measurementUnit: MeasurementUnitDataResponse.fromJson(
        json['measurementUnit'] ?? {},
      ),
      landTenure: LandTenureDataResponse.fromJson(json['landTenure'] ?? {}),
    );
  }
}
