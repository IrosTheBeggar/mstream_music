import Flutter
import Intents
import UIKit
import UserNotifications
import now_playing_widget

@main
@objc class AppDelegate: FlutterAppDelegate {
  static var shared: AppDelegate { UIApplication.shared.delegate as! AppDelegate }

  /// The one Flutter engine, owned by the app rather than by the phone
  /// window's view controller. CarPlay can launch the app with no phone scene
  /// at all (phone locked, icon tapped on the car display), and the Dart side
  /// — audio_service handler, servers, the Quick Connect tunnel — must be up
  /// for that. The phone scene attaches a FlutterViewController to this engine
  /// whenever it connects (SceneDelegate); the CarPlay scene talks to it over
  /// a method channel (CarPlay.swift). Never create a second engine: two Dart
  /// isolates would split the audio state.
  private(set) var engine: FlutterEngine!
  private(set) var carPlay: CarPlayBridge!
  private(set) var siri: SiriMediaHandler!

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeDownloadsFromBackup()
    let engine = FlutterEngine(name: "mstream")
    engine.run(withEntrypoint: nil)
    GeneratedPluginRegistrant.register(with: engine)
    self.engine = engine
    carPlay = CarPlayBridge(messenger: engine.binaryMessenger)
    siri = SiriMediaHandler(bridge: carPlay)
    // The home-screen widget's buttons (App Intents, iOS 17+) run in this
    // process; the plugin hands them to the audio handler once Dart is up.
    NowPlayingIntentBridge.handler = { NowPlayingWidgetPlugin.perform($0) }
    // Local notifications (federation-request alerts): FlutterAppDelegate
    // forwards the center's callbacks to the plugin once it is the delegate.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// SiriKit media intents are handled in-app (iOS 14+): "play <X> on
  /// mStream" resolves against the library and plays through the audio
  /// handler, with the app launched in the background if it was not running.
  override func application(_ application: UIApplication, handlerFor intent: INIntent) -> Any? {
    if intent is INPlayMediaIntent { return siri }
    return nil
  }

  // Keep downloaded music out of iCloud backups: it's re-fetchable from the
  // user's server and can run to many GB (App Review checks for exactly this).
  // The flag is set on each directory — the backup daemon skips the whole
  // subtree — and re-applied every launch because the app container (and
  // therefore the URL the flag was set on) moves across app updates.
  // Scoped to the folders that hold re-fetchable files, NOT all of Documents,
  // so the app's databases (servers, the library index) stay backed up:
  //   media             downloads and the library copy's original files
  //   media-transcoded  the library copy's transcoded tiers
  //   .mstream-trash    files the library copy removed, kept for a while
  //   .mstream-tmp      its partial transfers
  //   art               album art it cached
  // The library copy writes the last four beside `media`, so they need the
  // flag as much as it does — a copy kept at a transcoded quality, or one
  // just switched off (its originals move to the trash for the retention
  // period), would otherwise go into every backup.
  private func excludeDownloadsFromBackup() {
    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    for name in ["media", "media-transcoded", ".mstream-trash", ".mstream-tmp", "art"] {
      var dir = docs.appendingPathComponent(name, isDirectory: true)
      try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? dir.setResourceValues(values)
    }
  }
}
