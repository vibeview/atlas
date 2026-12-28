import SwiftUI

/// Atlas on a black screen: lagoon for actions, amber for saved hearts and ratings.
enum Theme {
  static let lagoon = Color(red: 0.235, green: 0.765, blue: 0.800)
  static let amber = Color(red: 0.949, green: 0.647, blue: 0.255)
  static let card = Color(white: 0.11)
  static let cardRadius: CGFloat = 18
}

/// A photo with a dark fade at the bottom, so white text stays readable on any picture.
struct PhotoBackdrop: View {
  let photo: String

  var body: some View {
    ZStack {
      Theme.card
      Image(photo)
        .resizable()
        .scaledToFill()
      LinearGradient(
        colors: [.black.opacity(0), .black.opacity(0.15), .black.opacity(0.78)],
        startPoint: .top,
        endPoint: .bottom
      )
    }
    .accessibilityHidden(true)
  }
}
