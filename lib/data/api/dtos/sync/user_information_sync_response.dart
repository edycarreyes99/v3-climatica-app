import 'package:v3_climatica_app/data/api/dtos/sync/user_crop_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_livestock_sync_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/sync/user_pasture_sync_item_response.dart';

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
  final List<FarmSyncItemResponse> farmList;

  UserSyncData({
    required this.userCropList,
    required this.userLivestockList,
    required this.userPastureList,
    required this.farmList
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
        farmList: (json['farmsList'] as List? ?? [])
        .map((e) =>
        FarmSyncItemResponse.fromJson(e))
        .toList()
    );
  }
}
