import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/locator.dart';

class TikTokService {
  static const _channel = MethodChannel('com.climatica/tiktok_sdk');
  late final String adId;
  late final String deviceUUID;

  Future<void> init() async {
    final tiktokAndroidAppId = dotenv.env['TIKTOK_ANDROID_APP_ID']!;
    final tiktokAndroidAccessToken = dotenv.env['TIKTOK_ANDROID_ACCESS_TOKEN']!;
    final androidAppId = dotenv.env['ANDROID_APP_ID']!;
    final tiktokIOSAppId = dotenv.env['TIKTOK_IOS_APP_ID']!;
    final tiktokIOSAccessToken = dotenv.env['TIKTOK_IOS_ACCESS_TOKEN']!;
    final iOSAppId = dotenv.env['IOS_APP_ID']!;
    final sharedPreferences = locator<AuthPreferences>();

    adId = sharedPreferences.getAdId() ?? '';
    deviceUUID = sharedPreferences.getDeviceUUID() ?? '';

    final isTikTokInitialized = await _channel.invokeMethod(
      Platform.isAndroid ? 'setup_android' : 'setup_ios',
      {
        'AndroidAppId': androidAppId,
        'TikTokAndroidAppId': tiktokAndroidAppId,
        'TikTokAndroidAccessToken': tiktokAndroidAccessToken,
        'iOSAppId': iOSAppId,
        'TikTokIOSAppId': tiktokIOSAppId,
        'TikTokIOSAccessToken': tiktokIOSAccessToken
      },
    );

    if (isTikTokInitialized == true) {
      await Future.delayed(const Duration(seconds: 2));

      if (sharedPreferences.getIsFirstLaunch()) {
        await _sendInstallAppEvent();
        sharedPreferences.setIsFirstLaunch(false);
      } else {
        await _sendLaunchEvent();
      }
    }
  }

  Future<void> _sendLaunchEvent() async {
    await sendEvent("LaunchApp", {
      'device_ad_id': adId,
      'platform': Platform.isAndroid ? 'Android' : 'iOS',
      'device_uuid': deviceUUID,
    });
  }

  Future<void> _sendInstallAppEvent() async {
    await sendEvent("InstallApp", {
      'device_ad_id': adId,
      'platform': Platform.isAndroid ? 'Android' : 'iOS',
      'device_uuid': deviceUUID,
    });
  }

  Future<void> sendEvent(String name, Map<String, dynamic> props) async {
    await _channel.invokeMethod('sendEvent', {'eventName': name, 'properties': props});
  }
}
