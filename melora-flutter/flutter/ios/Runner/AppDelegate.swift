import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Debug launch arguments (read by `LaunchArguments` in lib/main.dart):
    //   xcrun simctl launch <device> com.example.audiobook -screen home -theme dark
    //   xcrun simctl launch <device> com.example.audiobook -gallery
    let channel = FlutterMethodChannel(
      name: "audiobook/launch",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "arguments" else { return result(FlutterMethodNotImplemented) }
      let args = ProcessInfo.processInfo.arguments
      func value(_ key: String) -> String? {
        guard let i = args.firstIndex(of: "-\(key)"), i + 1 < args.count else { return nil }
        return args[i + 1]
      }
      result([
        "screen": value("screen") as Any,
        "theme": value("theme") as Any,
        "gallery": args.contains("-gallery"),
      ])
    }
  }
}
