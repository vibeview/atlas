import SwiftUI
import WatchKit

/// One place: its photo with a heart to save it, and a button that opens it on the iPhone.
struct PlaceView: View {
  @EnvironmentObject private var store: WatchStore
  let placeId: String

  private enum Handoff { case idle, sending, opened, failed }
  @State private var handoff: Handoff = .idle
  @State private var handoffs = 0

  var body: some View {
    if let place = store.snapshot?.place(placeId) {
      let saved = store.isSaved(placeId)
      ScrollView {
        VStack(alignment: .leading, spacing: 8) {
          header(place, saved: saved)

          HStack(spacing: 4) {
            Image(systemName: "star.fill")
              .foregroundStyle(Theme.amber)
            Text(String(format: "%.1f", place.rating))
              .fontWeight(.semibold)
            Text("· \(place.bestTime)")
              .foregroundStyle(.secondary)
          }
          .font(.footnote)
          .accessibilityElement(children: .combine)

          Button {
            open(place)
          } label: {
            handoffLabel
              .font(.system(.body, design: .rounded).weight(.semibold))
              .foregroundStyle(handoff == .failed ? .white : .black)
              .frame(maxWidth: .infinity, minHeight: 46)
              .background(
                handoff == .failed ? Color(white: 0.25) : Theme.lagoon,
                in: RoundedRectangle(cornerRadius: 23, style: .continuous)
              )
          }
          .buttonStyle(.plain)
          .disabled(handoff == .sending)
          .accessibilityIdentifier("open-on-iphone")

          Text(place.blurb)
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.8))
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 2)
      }
      .navigationTitle(place.country)
      .navigationBarTitleDisplayMode(.inline)
    } else {
      Text("This place is no longer on your iPhone.")
        .font(.footnote)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
  }

  private func header(_ place: Place, saved: Bool) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(place.name)
        .font(.system(.title3, design: .rounded).weight(.bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Text(place.region)
        .font(.caption2.weight(.medium))
        .foregroundStyle(.white.opacity(0.85))
    }
    .padding(10)
    .frame(maxWidth: .infinity, minHeight: 104, alignment: .bottomLeading)
    .background { PhotoBackdrop(photo: place.photo) }
    .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    .overlay(alignment: .topTrailing) {
      Button {
        WKInterfaceDevice.current().play(.click)
        store.setSaved(place.id, !saved)
      } label: {
        Image(systemName: saved ? "heart.fill" : "heart")
          .font(.system(size: 15, weight: .semibold))
          .foregroundStyle(saved ? Theme.amber : .white)
          .frame(width: 34, height: 34)
          .background(.black.opacity(0.45), in: Circle())
          .contentTransition(.symbolEffect(.replace))
      }
      .buttonStyle(.plain)
      .padding(6)
      .accessibilityLabel(saved ? "Saved" : "Save")
      .accessibilityIdentifier("save-toggle")
    }
  }

  @ViewBuilder
  private var handoffLabel: some View {
    switch handoff {
    case .idle, .sending:
      Label("Open on iPhone", systemImage: "iphone")
    case .opened:
      Label("Opened on iPhone", systemImage: "checkmark")
    case .failed:
      Label("iPhone not reachable", systemImage: "iphone.slash")
    }
  }

  private func open(_ place: Place) {
    handoffs += 1
    let mine = handoffs
    handoff = .sending
    store.openOnPhone(place.id) { ok in
      WKInterfaceDevice.current().play(ok ? .success : .failure)
      withAnimation { handoff = ok ? .opened : .failed }
      DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
        // A newer tap owns the button by now: leave it alone.
        guard handoffs == mine else { return }
        withAnimation { handoff = .idle }
      }
    }
  }
}
