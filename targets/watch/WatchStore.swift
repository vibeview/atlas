import Foundation
import SwiftUI
import WatchConnectivity

/// The link to the iPhone app.
///
/// The iPhone app owns the state. It sends a snapshot whenever its saved places
/// or trips change; the watch shows it, and sends back what the wearer does
/// (save or remove a place, open a place on the iPhone).
final class WatchStore: NSObject, ObservableObject {
  @Published private(set) var snapshot: Snapshot?

  private var askTimer: Timer?

  override init() {
    super.init()
    if ProcessInfo.processInfo.arguments.contains("-atlasDemo") {
      snapshot = .demo
      return
    }
    guard WCSession.isSupported() else { return }
    WCSession.default.delegate = self
    WCSession.default.activate()
  }

  func isSaved(_ id: String) -> Bool {
    snapshot?.saved.contains(id) ?? false
  }

  /// Shows the change at once and tells the iPhone, which answers with a new snapshot.
  func setSaved(_ id: String, _ saved: Bool) {
    guard var next = snapshot else { return }
    next.saved.removeAll { $0 == id }
    if saved { next.saved.append(id) }
    withAnimation(.spring(duration: 0.4)) { snapshot = next }
    send(["type": "setSaved", "id": id, "saved": saved])
  }

  /// Asks the iPhone app to show a place. `done` says whether it answered.
  func openOnPhone(_ id: String, done: @escaping (Bool) -> Void) {
    let session = WCSession.default
    guard WCSession.isSupported(), session.activationState == .activated, session.isReachable else {
      done(false)
      return
    }
    session.sendMessage(
      ["type": "open", "id": id],
      replyHandler: { reply in
        let ok = reply["ok"] as? Bool ?? false
        DispatchQueue.main.async { done(ok) }
      },
      errorHandler: { _ in
        DispatchQueue.main.async { done(false) }
      }
    )
  }

  /// A message while the iPhone app can be reached, a queued transfer otherwise,
  /// so a change made out of reach still arrives. While earlier transfers are
  /// still on their way, this one joins them: transfers arrive in order, and a
  /// message could overtake them.
  private func send(_ message: [String: Any]) {
    let session = WCSession.default
    guard WCSession.isSupported(), session.activationState == .activated else { return }
    if session.isReachable, session.outstandingUserInfoTransfers.isEmpty {
      session.sendMessage(message, replyHandler: nil) { _ in
        session.transferUserInfo(message)
      }
    } else {
      session.transferUserInfo(message)
    }
  }

  private func take(_ payload: [String: Any], by way: String) {
    guard let json = payload["snapshot"] as? String, let next = Snapshot.decode(json) else { return }
    DispatchQueue.main.async {
      self.askTimer?.invalidate()
      self.askTimer = nil
      guard next != self.snapshot else { return }
      NSLog("[AtlasWatch] showing saved=%d trips=%d (by %@)", next.saved.count, next.trips.count, way)
      withAnimation(.spring(duration: 0.45)) { self.snapshot = next }
    }
  }

  /// Until the first snapshot arrives, ask for it every two seconds: the iPhone
  /// app may start after the watch app, or not have it installed yet when it
  /// first sends.
  private func askUntilAnswered() {
    DispatchQueue.main.async { [weak self] in
      guard let self, self.snapshot == nil, self.askTimer == nil else { return }
      self.ask()
      self.askTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
        self?.ask()
      }
    }
  }

  private func ask() {
    guard snapshot == nil else {
      askTimer?.invalidate()
      askTimer = nil
      return
    }
    let session = WCSession.default
    guard session.activationState == .activated, session.isReachable else { return }
    session.sendMessage(
      ["type": "hello"],
      replyHandler: { [weak self] reply in self?.take(reply, by: "answer") },
      errorHandler: nil
    )
  }
}

extension WatchStore: WCSessionDelegate {
  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    take(session.receivedApplicationContext, by: "kept context")
    askUntilAnswered()
  }

  func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
    take(applicationContext, by: "context")
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    take(message, by: "message")
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    askUntilAnswered()
  }
}
