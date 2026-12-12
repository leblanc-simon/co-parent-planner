import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    excludeOfflineStorageFromBackup()

    // Push (Lot 11) : une permission de notification refusée ne se rend que dans les
    // réglages du système — l'écran Notifications y mène par ce canal.
    if let controller = window?.rootViewController as? FlutterViewController {
      FlutterMethodChannel(
        name: "coparentplanner/system_settings",
        binaryMessenger: controller.binaryMessenger
      ).setMethodCallHandler { call, result in
        guard call.method == "openNotificationSettings" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let target: String
        if #available(iOS 16.0, *) {
          target = UIApplication.openNotificationSettingsURLString
        } else {
          target = UIApplication.openSettingsURLString
        }
        if let url = URL(string: target) {
          UIApplication.shared.open(url)
        }
        result(nil)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Base locale (cache + outbox, données personnelles en clair) : hors des
  /// sauvegardes iCloud/Finder (revue 2026-12 M6). Le dossier est créé ici s'il
  /// manque (Dart le crée aussi) ; l'exclusion d'un dossier vaut pour son contenu.
  /// Nom partagé avec `offlineStorageDirectory` (lib/core/storage/drift/database.dart).
  private func excludeOfflineStorageFromBackup() {
    let fileManager = FileManager.default
    guard var dir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
      .appendingPathComponent("offline", isDirectory: true)
    else { return }
    do {
      try fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try dir.setResourceValues(values)
    } catch {
      NSLog("CoParentPlanner: exclusion de sauvegarde impossible: \(error)")
    }
  }
}
