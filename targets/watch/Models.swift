import Foundation

/// A destination, as the iPhone app describes it.
struct Place: Identifiable, Codable, Equatable {
  let id: String
  let name: String
  let country: String
  let region: String
  let rating: Double
  let bestTime: String
  let blurb: String
  /// The name of a photo in this app's asset catalog.
  let photo: String
}

struct Trip: Identifiable, Codable, Equatable {
  let id: String
  let destinationId: String
  let title: String
  let dates: String
}

/// Everything the watch shows. The iPhone app sends a new one whenever its
/// saved places or trips change; the watch keeps no state of its own.
struct Snapshot: Codable, Equatable {
  let places: [Place]
  var saved: [String]
  let trips: [Trip]

  func place(_ id: String) -> Place? { places.first { $0.id == id } }

  var savedPlaces: [Place] { saved.compactMap { place($0) } }

  /// The trip with dates, before the "Someday" ones.
  var nextTrip: Trip? { trips.first { $0.dates != "Someday" } ?? trips.first }

  static func decode(_ json: String) -> Snapshot? {
    guard let data = json.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(Snapshot.self, from: data)
  }
}

extension Snapshot {
  /// What a fresh Atlas shows, for the `-atlasDemo` launch argument: the app
  /// with no iPhone beside it, in Xcode previews and in pictures.
  static let demo = Snapshot(
    places: [
      Place(id: "santorini", name: "Santorini", country: "Greece", region: "Cyclades", rating: 4.8,
            bestTime: "Best May–Oct",
            blurb: "Whitewashed villages stacked over a flooded caldera.", photo: "santorini"),
      Place(id: "kyoto", name: "Kyoto", country: "Japan", region: "Kansai", rating: 4.9,
            bestTime: "Best Mar–May", blurb: "Temples, tea houses and bamboo groves.", photo: "kyoto"),
      Place(id: "lago-di-braies", name: "Lago di Braies", country: "Italy", region: "Dolomites", rating: 4.7,
            bestTime: "Best Jun–Sep", blurb: "An emerald lake under pale limestone walls.", photo: "dolomites"),
    ],
    saved: ["santorini", "kyoto", "lago-di-braies"],
    trips: [Trip(id: "trip-santorini", destinationId: "santorini", title: "Santorini", dates: "12–17 Jun 2027")]
  )
}
