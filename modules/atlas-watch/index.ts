import { requireNativeModule } from 'expo';
import { Platform } from 'react-native';

/** What the wearer did on the Apple Watch. */
export type WatchMessage =
  { type: 'setSaved'; id: string; saved: boolean } | { type: 'open'; id: string };

type AtlasWatchModule = {
  /** The state the watch app shows, as JSON. Sent again whenever it changes. */
  setSnapshot(json: string): void;
  addListener(
    event: 'onWatchMessage',
    listener: (message: WatchMessage) => void,
  ): { remove(): void };
};

function load(): AtlasWatchModule | null {
  if (Platform.OS !== 'ios') return null;
  try {
    return requireNativeModule<AtlasWatchModule>('AtlasWatch');
  } catch {
    return null;
  }
}

/** `null` where there is no Apple Watch to talk to (Android, the web). */
export const AtlasWatch = load();
