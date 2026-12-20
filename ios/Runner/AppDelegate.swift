import Network
import Speech
import UserNotifications
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DaybookDevice") {
      registrar.register(DaybookTabsFactory(messenger: registrar.messenger()), withId: "daybook/tabs")
      FlutterMethodChannel(name: "daybook/device", binaryMessenger: registrar.messenger())
        .setMethodCallHandler { call, result in
          switch call.method {
          case "offlineSpeech":
            let locale = Locale(identifier: call.arguments as? String ?? Locale.current.identifier)
            result(SFSpeechRecognizer(locale: locale)?.supportsOnDeviceRecognition == true)
          case "resources":
            let monitor = NWPathMonitor()
            monitor.pathUpdateHandler = { path in
              monitor.cancel()
              let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
              let values = try? folder.resourceValues(forKeys: [.volumeAvailableCapacityKey])
              DispatchQueue.main.async {
                result(["supported": true, "free": values?.volumeAvailableCapacity ?? 0,
                        "ram": Int(os_proc_available_memory()), "wifi": path.usesInterfaceType(.wifi)])
              }
            }
            monitor.start(queue: DispatchQueue.global(qos: .utility))
          case "timeZone": result(TimeZone.current.identifier)
          case "privateScreen":
            SceneDelegate.hidePreview = call.arguments as? Bool ?? true
            result(nil)
          default: result(FlutterMethodNotImplemented)
          }
        }
    }
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
