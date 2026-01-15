import 'package:v3_climatica_app/data/api/dtos/sync/crop_disease_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/department_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_crop_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/disease_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/land_tenure_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/measurement_unit_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/onboarding_data_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pasture_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_file_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/pest_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/purpose_sync_item_response.dart';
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
  final List<DepartmentSyncItemResponse> departments;
  final MeasurementUnitDataResponse measurementUnit;
  final LandTenureDataResponse landTenure;
  final List<PurposeSyncItemResponse> purposes;
  final List<PestSyncItemResponse> pests;
  final List<PestCropSyncItemResponse> pestCrops;
  final List<DiseaseCropSyncItemResponse> diseaseCrops;
  final List<CropDiseaseCropSyncItemResponse> cropDiseaseCrops;
  final List<PestFileSyncItemResponse> pestFiles;
  final List<DiseaseCropFileSyncItemResponse> diseaseCropFiles;

  CatalogsSyncData({
    required this.cropList,
    required this.livestockList,
    required this.pastureList,
    required this.onboarding,
    required this.userType,
    required this.departments,
    required this.measurementUnit,
    required this.landTenure,
    required this.purposes,
    required this.pests,
    required this.pestCrops,
    required this.diseaseCrops,
    required this.cropDiseaseCrops,
    required this.pestFiles,
    required this.diseaseCropFiles,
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
      departments: (json['departments'] as List? ?? [])
          .map((e) => DepartmentSyncItemResponse.fromJson(e))
          .toList(),
      measurementUnit: MeasurementUnitDataResponse.fromJson(
        json['measurementUnit'] ?? {},
      ),
      landTenure: LandTenureDataResponse.fromJson(json['landTenure'] ?? {}),
      purposes: (json['purposes'] as List? ?? [])
          .map((e) => PurposeSyncItemResponse.fromJson(e))
          .toList(),
      pests: (json['pests'] as List? ?? [])
          .map((e) => PestSyncItemResponse.fromJson(e))
          .toList(),
      pestCrops: (json['pestCrops'] as List? ?? [])
          .map((e) => PestCropSyncItemResponse.fromJson(e))
          .toList(),
      diseaseCrops: (json['diseaseCrops'] as List? ?? [])
          .map((e) => DiseaseCropSyncItemResponse.fromJson(e))
          .toList(),
      cropDiseaseCrops: (json['cropDiseaseCrops'] as List? ?? [])
          .map((e) => CropDiseaseCropSyncItemResponse.fromJson(e))
          .toList(),
      pestFiles: (json['pestFiles'] as List? ?? [])
          .map((e) => PestFileSyncItemResponse.fromJson(e))
          .toList(),
      diseaseCropFiles: (json['diseaseCropFiles'] as List? ?? [])
          .map((e) => DiseaseCropFileSyncItemResponse.fromJson(e))
          .toList(),
    );
  }
}
