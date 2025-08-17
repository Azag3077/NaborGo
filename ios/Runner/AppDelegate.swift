import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(name: "app_info", binaryMessenger: controller.binaryMessenger)

    channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
        switch call.method {
        case "getVersion":
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                result(version) // e.g. "1.0.3"
            } else {
                result(FlutterError(code: "UNAVAILABLE", message: "Version not available", details: nil))
            }

        case "getBuildNumber":
            if let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                result(build) // e.g. "5"
            } else {
                result(FlutterError(code: "UNAVAILABLE", message: "Build number not available", details: nil))
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
