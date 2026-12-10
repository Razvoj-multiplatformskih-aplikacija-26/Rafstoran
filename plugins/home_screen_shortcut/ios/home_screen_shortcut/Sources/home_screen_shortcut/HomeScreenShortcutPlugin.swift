import Flutter
import UIKit

public class HomeScreenShortcutPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate, ShortcutApi {
  private var launchPath: String?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = HomeScreenShortcutPlugin()
    ShortcutApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
    registrar.addSceneDelegate(instance)
  }

  func requestPin(shortcut: ShortcutMessage) throws -> PinResult {
    let item = UIApplicationShortcutItem(
      type: shortcut.id,
      localizedTitle: shortcut.shortLabel,
      localizedSubtitle: shortcut.longLabel,
      icon: UIApplicationShortcutIcon(systemImageName: "calendar"),
      userInfo: ["link": shortcut.link as NSString]
    )
    let others = (UIApplication.shared.shortcutItems ?? []).filter { $0.type != shortcut.id }
    UIApplication.shared.shortcutItems = [item] + others
    return .added
  }

  public func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    launchPath = connectionOptions?.shortcutItem.flatMap(route(for:))
    return false
  }

  public func sceneDidBecomeActive(_ scene: UIScene) {
    guard let path = launchPath, let flutter = flutterController(in: scene) else { return }
    launchPath = nil
    if flutter.isDisplayingFlutterUI {
      flutter.pushRoute(path)
    } else {
      flutter.setFlutterViewDidRenderCallback { [weak flutter] in flutter?.pushRoute(path) }
    }
  }

  public func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) -> Bool {
    guard let path = route(for: shortcutItem), let flutter = flutterController(in: windowScene) else { return false }
    flutter.pushRoute(path)
    completionHandler(true)
    return true
  }

  private func route(for item: UIApplicationShortcutItem) -> String? {
    guard let link = item.userInfo?["link"] as? String, let url = URLComponents(string: link) else { return nil }
    return url.query.map { "\(url.path)?\($0)" } ?? url.path
  }

  private func flutterController(in scene: UIScene) -> FlutterViewController? {
    (scene as? UIWindowScene)?.windows.first?.rootViewController as? FlutterViewController
  }
}
