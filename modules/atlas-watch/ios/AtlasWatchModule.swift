import ExpoModulesCore
import WatchConnectivity

/// The iPhone side of the link to the Apple Watch app.
///
/// JavaScript hands over a snapshot (JSON) whenever the app's state changes;
/// what the wearer does on the watch comes back as `onWatchMessage` events.
public class AtlasWatchModule: Module {
  public func definition() -> ModuleDefinition {
    Name("AtlasWatch")

    Events("onWatchMessage")

    OnCreate {
      WatchLink.shared.start()
    }

    OnStartObserving {
      WatchLink.shared.setListener { [weak self] message in
        self?.sendEvent("onWatchMessage", message)
      }
    }

    OnStopObserving {
      WatchLink.shared.setListener(nil)
    }

    Function("setSnapshot") { (json: String) in
      WatchLink.shared.setSnapshot(json)
    }
  }
}

/// One WatchConnectivity session for the app. Everything it keeps is touched
/// on the main queue only.
final class WatchLink: NSObject, WCSessionDelegate {
  static let shared = WatchLink()

  private var snapshot: String?
  private var listener: (([String: Any]) -> Void)?
  /// What the watch sent before JavaScript started listening.
  private var waiting: [[String: Any]] = []

  func start() {
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func setSnapshot(_ json: String) {
    DispatchQueue.main.async {
      guard json != self.snapshot else { return }
      self.snapshot = json
      self.push("snapshot")
    }
  }

  func setListener(_ listener: (([String: Any]) -> Void)?) {
    DispatchQueue.main.async {
      self.listener = listener
      guard let listener else { return }
      self.waiting.forEach(listener)
      self.waiting = []
    }
  }

  /// The newest snapshot goes out as the application context (kept for a watch
  /// app that is not running) and, while the watch app is on screen, as a
  /// message too, which arrives at once.
  private func push(_ why: String) {
    guard WCSession.isSupported(), let snapshot else { return }
    let session = WCSession.default
    NSLog(
      "[AtlasWatch] push (%@): activated=%d paired=%d installed=%d reachable=%d",
      why, session.activationState == .activated ? 1 : 0, session.isPaired ? 1 : 0,
      session.isWatchAppInstalled ? 1 : 0, session.isReachable ? 1 : 0
    )
    guard session.activationState == .activated, session.isPaired, session.isWatchAppInstalled else { return }
    do {
      try session.updateApplicationContext(["snapshot": snapshot])
    } catch {
      NSLog("[AtlasWatch] context not sent: %@", error.localizedDescription)
    }
    if session.isReachable {
      session.sendMessage(["snapshot": snapshot], replyHandler: nil) { error in
        NSLog("[AtlasWatch] message not sent: %@", error.localizedDescription)
      }
    }
  }

  /// `true` when JavaScript took the message now. A save or a removal waits
  /// for JavaScript; a request to open a place does not: the watch was told
  /// it failed, so it must not happen later.
  private func deliver(_ message: [String: Any]) -> Bool {
    if let listener {
      listener(message)
      return true
    }
    if message["type"] as? String == "setSaved" {
      waiting.append(message)
    }
    return false
  }

  // MARK: WCSessionDelegate

  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    DispatchQueue.main.async { self.push("activated") }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // Another watch took over: start a session with it.
    WCSession.default.activate()
  }

  /// The watch app was installed, or the watch paired: it has no snapshot yet.
  func sessionWatchStateDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.push("watch state") }
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.push("reachability") }
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    DispatchQueue.main.async { _ = self.deliver(message) }
  }

  func session(
    _ session: WCSession,
    didReceiveMessage message: [String: Any],
    replyHandler: @escaping ([String: Any]) -> Void
  ) {
    DispatchQueue.main.async {
      if message["type"] as? String == "hello" {
        replyHandler(["snapshot": self.snapshot ?? ""])
      } else {
        replyHandler(["ok": self.deliver(message)])
      }
    }
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    DispatchQueue.main.async { _ = self.deliver(userInfo) }
  }
}
