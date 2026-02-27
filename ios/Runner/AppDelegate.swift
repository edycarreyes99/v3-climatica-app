import Flutter
import UIKit
import TikTokBusinessSDK

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    
    let tiktokChannel = FlutterMethodChannel(name: "com.climatica/tiktok_sdk", binaryMessenger: controller.binaryMessenger)
    
    
    tiktokChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      
      switch call.method {
      case "setup_ios":
        if let args = call.arguments as? [String: Any],
           let iOSAppId = args["iOSAppId"] as? String,
           let tiktokIosAppId = args["TikTokIOSAppId"] as? String,
           let tiktokIosAccessToken = args["TikTokIOSAccessToken"] as? String {
          
          let config = TikTokConfig(accessToken: tiktokIosAccessToken, appId: iOSAppId, tiktokAppId: tiktokIosAppId)
          
          TikTokBusiness.initializeSdk(config) { success, error in
            if (!success) {
              result(FlutterError(code: "CONFIG_ERROR", message: "Error creating TikTok config", details: nil))
            }
          }
        }
      case "sendEvent":
        if let args = call.arguments as? [String: Any],
           let eventName = args["eventName"] as? String {
          let props = args["properties"] as? [String: Any] ?? [:]
          TikTokBusiness.trackEvent(eventName, withProperties: props)
          result(nil)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
