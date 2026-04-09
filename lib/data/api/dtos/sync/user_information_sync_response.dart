import 'package:v3_climatica_app/data/api/dtos/sync/farm_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/farm_livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/farm_pasture_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_achievement_event_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_achievement_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_crop_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_disease_crop_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_disease_livestock_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_livestock_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_parasite_livestock_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_pasture_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_pasture_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/submission_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_pest_favorite_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/location_sync_item_response.dart';

import 'farm_sync_item_response.dart';

class UserInformationSyncResponse {
  final bool success;
  final UserSyncData data;

  UserInformationSyncResponse({required this.success, required this.data});

  factory UserInformationSyncResponse.fromJson(Map<String, dynamic> json) {
    return UserInformationSyncResponse(
      success: json['success'] ?? false,
      data: UserSyncData.fromJson(json['data'] ?? {}),
    );
  }
}

class UserSyncData {
  final List<UserCropSyncItemResponse> userCropList;
  final List<UserLivestockSyncItemResponse> userLivestockList;
  final List<UserPastureSyncItemResponse> userPastureList;
  final List<FarmSyncItemResponse> farms;
  final List<UserLivestockFavoriteSyncItemResponse> userLivestockFavorites;
  final List<FarmCropSyncItemResponse> farmCrops;
  final List<FarmLivestockSyncItemResponse> farmLivestock;
  final List<FarmPastureSyncItemResponse> farmPastures;
  final List<UserPestFavoriteSyncItemResponse> userPestFavorites;
  final List<UserDiseaseCropFavoriteSyncItemResponse> userDiseaseCropFavorites;
  final List<UserParasiteLivestockFavoriteSyncItemResponse> userParasiteLivestockFavorites;
  final List<UserDiseaseLivestockFavoriteSyncItemResponse> userDiseaseLivestockFavorites;
  final List<UserPastureFavoriteSyncItemResponse> userPastureFavorites;
  final List<UserCropFavoriteSyncItemResponse> userCropFavorites;
  final List<UserAchievementSyncItemResponse> userAchievements;
  final List<UserAchievementEventSyncItemResponse> userAchievementEvents;
  final List<SubmissionSyncItemResponse> submissions;
  final List<LocationSyncItemResponse> locations;

  UserSyncData({
    required this.userCropList,
    required this.userLivestockList,
    required this.userPastureList,
    required this.farms,
    required this.userLivestockFavorites,
    required this.farmCrops,
    required this.farmLivestock,
    required this.farmPastures,
    required this.userPestFavorites,
    required this.userDiseaseCropFavorites,
    required this.userParasiteLivestockFavorites,
    required this.userDiseaseLivestockFavorites,
    required this.userPastureFavorites,
    required this.userCropFavorites,
    required this.userAchievements,
    required this.userAchievementEvents,
    required this.submissions,
    required this.locations,
  });

  factory UserSyncData.fromJson(Map<String, dynamic> json) {
    return UserSyncData(
      userCropList: (json['userCropList'] as List? ?? [])
          .map((e) => UserCropSyncItemResponse.fromJson(e))
          .toList(),
      userLivestockList: (json['userLivestockList'] as List? ?? [])
          .map((e) => UserLivestockSyncItemResponse.fromJson(e))
          .toList(),
      userPastureList: (json['userPastureList'] as List? ?? [])
          .map((e) => UserPastureSyncItemResponse.fromJson(e))
          .toList(),
      farms: (json['farms'] as List? ?? [])
          .map((e) => FarmSyncItemResponse.fromJson(e))
          .toList(),
      userLivestockFavorites: (json['userLivestockFavorites'] as List? ?? [])
          .map((e) => UserLivestockFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      farmCrops: (json['farmCrops'] as List? ?? [])
          .map((e) => FarmCropSyncItemResponse.fromJson(e))
          .toList(),
      farmLivestock: (json['farmLivestock'] as List? ?? [])
          .map((e) => FarmLivestockSyncItemResponse.fromJson(e))
          .toList(),
      farmPastures: (json['farmPastures'] as List? ?? [])
          .map((e) => FarmPastureSyncItemResponse.fromJson(e))
          .toList(),
      userPestFavorites: (json['userPestFavorites'] as List? ?? [])
          .map((e) => UserPestFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userDiseaseCropFavorites: (json['userDiseaseCropFavorites'] as List? ?? [])
          .map((e) => UserDiseaseCropFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userParasiteLivestockFavorites: (json['userParasiteLivestockFavorites'] as List? ?? [])
          .map((e) => UserParasiteLivestockFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userDiseaseLivestockFavorites: (json['userDiseaseLivestockFavorites'] as List? ?? [])
          .map((e) => UserDiseaseLivestockFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userPastureFavorites: (json['userPastureFavorites'] as List? ?? [])
          .map((e) => UserPastureFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userCropFavorites: (json['userCropFavorites'] as List? ?? [])
          .map((e) => UserCropFavoriteSyncItemResponse.fromJson(e))
          .toList(),
      userAchievements: (json['userAchievements'] as List? ?? [])
          .map((e) => UserAchievementSyncItemResponse.fromJson(e))
          .toList(),
      userAchievementEvents: (json['userAchievementEvents'] as List? ?? [])
          .map((e) => UserAchievementEventSyncItemResponse.fromJson(e))
          .toList(),       
      submissions: (json['submissions'] as List? ?? [])
          .map((e) => SubmissionSyncItemResponse.fromJson(e))
          .toList(),
      locations: (json['locations'] as List? ?? [])
          .map((e) => LocationSyncItemResponse.fromJson(e))
          .toList(),
    );
  }
}
