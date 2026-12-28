import SwiftUI

@main
struct AtlasWatchApp: App {
  @StateObject private var store = WatchStore()

  var body: some Scene {
    WindowGroup {
      RootView()
        .environmentObject(store)
        .tint(Theme.lagoon)
    }
  }
}

struct RootView: View {
  @EnvironmentObject private var store: WatchStore

  var body: some View {
    NavigationStack {
      if let snapshot = store.snapshot {
        HomeView(snapshot: snapshot)
          .navigationDestination(for: String.self) { PlaceView(placeId: $0) }
      } else {
        WaitingView()
      }
    }
  }
}

/// Before the iPhone app has answered.
struct WaitingView: View {
  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: "iphone.gen3")
        .font(.system(size: 30, weight: .light))
        .foregroundStyle(Theme.lagoon)
      Text("Open Atlas on your iPhone")
        .font(.system(.headline, design: .rounded))
        .multilineTextAlignment(.center)
      Text("Your saved places show up here.")
        .font(.footnote)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
    .padding(.horizontal, 6)
    .navigationTitle("Atlas")
  }
}
