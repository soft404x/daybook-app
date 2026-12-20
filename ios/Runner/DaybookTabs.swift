import Flutter
import UIKit

final class DaybookTabsFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    DaybookTabs(frame: frame, id: id, messenger: messenger, config: args as? [String: Any] ?? [:])
  }
}

private final class DaybookTabs: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let bar: UITabBar
  private let channel: FlutterMethodChannel
  private let icons = ["journal", "calendar", "reflect", "insights", "settings"]

  init(frame: CGRect, id: Int64, messenger: FlutterBinaryMessenger, config: [String: Any]) {
    bar = UITabBar(frame: frame)
    channel = FlutterMethodChannel(name: "daybook/tabs/\(id)", binaryMessenger: messenger)
    super.init()
    bar.itemPositioning = .fill
    bar.delegate = self
    update(config)
    channel.setMethodCallHandler { [weak self] call, reply in
      guard let self else { reply(nil); return }
      switch call.method {
      case "update":
        if let config = call.arguments as? [String: Any] { self.update(config) }
        reply(nil)
      case "height":
        if #available(iOS 26, *) { reply(64.0) } else { reply(49.0) }
      default: reply(FlutterMethodNotImplemented)
      }
    }
  }

  private func update(_ config: [String: Any]) {
    guard let labels = config["labels"] as? [String], labels.count == icons.count,
          let index = config["index"] as? Int, labels.indices.contains(index) else { return }
    bar.overrideUserInterfaceStyle = config["dark"] as? Bool == true ? .dark : .light
    bar.tintColor = Self.color(config["ink"])
    bar.unselectedItemTintColor = Self.color(config["muted"])
    if bar.items?.compactMap({ $0.title }) != labels {
      bar.items = icons.enumerated().map { position, name in
        let item = UITabBarItem(title: labels[position],
                                image: UIImage(named: "Tab-\(name)-off"),
                                selectedImage: UIImage(named: "Tab-\(name)-on"))
        item.tag = position
        item.accessibilityLabel = labels[position]
        return item
      }
    }
    bar.selectedItem = bar.items?[index]
  }

  private static func color(_ value: Any?) -> UIColor {
    guard let argb = (value as? NSNumber)?.uint32Value else { return .label }
    return UIColor(red: CGFloat((argb >> 16) & 0xff) / 255, green: CGFloat((argb >> 8) & 0xff) / 255,
                   blue: CGFloat(argb & 0xff) / 255, alpha: CGFloat(argb >> 24) / 255)
  }

  func view() -> UIView { bar }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    channel.invokeMethod("select", arguments: item.tag)
  }

  deinit { channel.setMethodCallHandler(nil) }
}
