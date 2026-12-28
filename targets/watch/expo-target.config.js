// The Apple Watch app. `expo prebuild` adds it to the iPhone build as its own
// target (see @bacons/apple-targets): every Swift file in this folder is part
// of it, and the finished app travels inside the iPhone app, in `Watch/`.
const photos = ['santorini', 'kyoto', 'bali', 'dolomites', 'porto', 'zermatt', 'tulum'];

/** @type {import('@bacons/apple-targets/app.plugin').Config} */
module.exports = {
  type: 'watch',
  name: 'AtlasWatch',
  displayName: 'Atlas',
  bundleIdentifier: '.watchkitapp',
  deploymentTarget: '10.0',
  icon: '../../assets/images/icon.png',
  colors: {
    // Lagoon, lifted for a black screen (the phone's #0E7C86 is too dark there).
    $accent: '#3CC3CC',
  },
  frameworks: ['SwiftUI', 'WatchConnectivity'],
  // Small copies of the phone's photos, under the names the phone sends.
  images: Object.fromEntries(photos.map((name) => [name, `../../assets/watch/${name}.jpg`])),
};
