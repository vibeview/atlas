import SwiftUI

/// The next trip, then the saved places, as the iPhone app has them.
struct HomeView: View {
  let snapshot: Snapshot

  /// Newest first, so a place saved a moment ago is the first card.
  private var saved: [Place] { snapshot.savedPlaces.reversed() }

  var body: some View {
    ScrollViewReader { proxy in
      list
        .onChange(of: snapshot.saved) { before, after in
          // A place saved on the iPhone: bring its card into view.
          guard let added = after.last, !before.contains(added) else { return }
          withAnimation(.easeInOut(duration: 0.5)) {
            proxy.scrollTo(added, anchor: .center)
          }
        }
    }
  }

  private var list: some View {
    List {
      if let trip = snapshot.nextTrip, let place = snapshot.place(trip.destinationId) {
        NavigationLink(value: place.id) {
          TripCard(trip: trip, place: place)
        }
        .cardRow()
        .accessibilityIdentifier("next-trip")
      }

      Section {
        if saved.isEmpty {
          Text("Tap the heart on a place on your iPhone to keep it here.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .listRowBackground(Color.clear)
        }
        ForEach(saved) { place in
          NavigationLink(value: place.id) {
            PlaceCard(place: place)
          }
          .cardRow()
          .id(place.id)
          .accessibilityIdentifier("saved-\(place.id)")
        }
      } header: {
        HStack {
          Text("Saved")
          Spacer()
          Text("\(saved.count)")
            .monospacedDigit()
            .contentTransition(.numericText())
        }
        .font(.system(.footnote, design: .rounded).weight(.semibold))
        .foregroundStyle(.secondary)
        .textCase(nil)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Saved, \(saved.count)")
      }
    }
    .listStyle(.carousel)
    .navigationTitle("Atlas")
  }
}

private extension View {
  /// A list row that is only its card: no platter behind it, no insets around it.
  func cardRow() -> some View {
    self
      .listRowBackground(Color.clear)
      .listRowInsets(EdgeInsets())
  }
}

struct TripCard: View {
  let trip: Trip
  let place: Place

  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text("NEXT TRIP")
        .font(.system(size: 10, weight: .bold, design: .rounded))
        .tracking(0.9)
        .foregroundStyle(Theme.lagoon)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(.black.opacity(0.55), in: Capsule())
        .padding(.bottom, 3)
      Text(trip.title)
        .font(.system(.title3, design: .rounded).weight(.bold))
        .foregroundStyle(.white)
      Label(trip.dates, systemImage: "calendar")
        .font(.footnote.weight(.medium))
        .foregroundStyle(.white.opacity(0.88))
    }
    .padding(10)
    .frame(maxWidth: .infinity, minHeight: 122, alignment: .bottomLeading)
    .background { PhotoBackdrop(photo: place.photo) }
    .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Next trip, \(trip.title), \(trip.dates)")
  }
}

struct PlaceCard: View {
  let place: Place

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(place.name)
        .font(.system(.headline, design: .rounded).weight(.bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(place.country)
        .font(.caption2.weight(.medium))
        .foregroundStyle(.white.opacity(0.85))
    }
    .padding(10)
    .frame(maxWidth: .infinity, minHeight: 86, alignment: .bottomLeading)
    .background { PhotoBackdrop(photo: place.photo) }
    .overlay(alignment: .topTrailing) {
      Image(systemName: "heart.fill")
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(Theme.amber)
        .padding(9)
    }
    .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(place.name), \(place.country)")
  }
}
