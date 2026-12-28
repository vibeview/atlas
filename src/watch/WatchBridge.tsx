import { useEffect, useRef } from 'react';

import { AtlasWatch, type WatchMessage } from '../../modules/atlas-watch';
import { destinations, destinationsById, photoKeyOf } from '../data/destinations';
import { useOpenDestination } from '../layout/useOpenDestination';
import { useAppState } from '../state/AppState';

/** The text of every place; the watch app has its own copies of the photos. */
const places = destinations.map((d) => ({
  id: d.id,
  name: d.name,
  country: d.country,
  region: d.region,
  rating: d.rating,
  bestTime: d.bestTime,
  blurb: d.blurb,
  photo: photoKeyOf(d.photo),
}));

/**
 * Keeps the Apple Watch app in step with this one. The saved places and trips
 * go to the watch whenever they change; saving, removing and "Open on iPhone"
 * come back from it. Renders nothing.
 */
export function WatchBridge() {
  const { saved, trips, setSaved } = useAppState();
  const open = useOpenDestination();

  useEffect(() => {
    AtlasWatch?.setSnapshot(JSON.stringify({ places, saved, trips }));
  }, [saved, trips]);

  // The listener is added once; it reads the newest callbacks through this ref.
  const latest = useRef({ setSaved, open });
  useEffect(() => {
    latest.current = { setSaved, open };
  });

  useEffect(() => {
    const subscription = AtlasWatch?.addListener('onWatchMessage', (message: WatchMessage) => {
      const now = latest.current;
      if (!destinationsById[message.id]) return;
      if (message.type === 'setSaved') {
        // Several can arrive back to back (changes made out of reach): each
        // says what the place should be, so the last one wins.
        now.setSaved(message.id, message.saved);
      } else if (message.type === 'open') {
        now.open(message.id);
      }
    });
    return () => subscription?.remove();
  }, []);

  return null;
}
