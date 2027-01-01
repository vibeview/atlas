import { LinearGradient } from 'expo-linear-gradient';
import { Image } from 'expo-image';
import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import type { Destination } from '../data/destinations';
import { colors, font, radius } from '../theme/theme';
import { HeartIcon, StarIcon } from './icons';

type Props = {
  destination: Destination;
  saved: boolean;
  onPress: () => void;
  onToggleSaved: () => void;
  /** Shown in the detail pane of the two-pane layout. */
  selected?: boolean;
  /** `rail` is the fixed-width horizontal card; `grid` is sized by its grid. */
  variant?: 'rail' | 'grid';
  /** Width of a `grid` card in points; its height follows the 3:4 shape. */
  width?: number;
};

export function DestinationCard({
  destination,
  saved,
  onPress,
  onToggleSaved,
  selected = false,
  variant = 'rail',
  width,
}: Props) {
  // Grid cards get explicit points: React Native 0.88 leaves a card with a
  // percentage width and an aspect ratio at zero height inside a wrapping row.
  const size =
    variant === 'grid' && width !== undefined ? { width, height: (width * 4) / 3 } : null;
  return (
    <View style={[styles.card, variant === 'rail' ? styles.rail : size]}>
      {/* The heart is a sibling of this button, not its child: iOS reads a
          button as one element and hides any button inside it. */}
      <Pressable
        testID={`destination-card-${destination.id}`}
        accessibilityLabel={`${destination.name}, ${destination.country}`}
        accessibilityRole="button"
        accessibilityState={{ selected }}
        onPress={onPress}
        style={StyleSheet.absoluteFill}
      >
        <Image source={destination.photo} style={StyleSheet.absoluteFill} contentFit="cover" />
        <LinearGradient
          colors={['transparent', 'rgba(0,0,0,0.65)']}
          locations={[0.45, 1]}
          style={StyleSheet.absoluteFill}
        />

        <View style={styles.ratingPill}>
          <StarIcon size={10} />
          <Text style={styles.ratingText}>{destination.rating.toFixed(1)}</Text>
        </View>

        <View style={styles.caption}>
          <Text style={styles.name} numberOfLines={1}>
            {destination.name}
          </Text>
          <Text style={styles.country}>{destination.country}</Text>
        </View>
      </Pressable>

      <Pressable
        testID={`card-save-${destination.id}`}
        accessibilityLabel={saved ? `Saved ${destination.name}` : `Save ${destination.name}`}
        accessibilityRole="button"
        accessibilityState={{ selected: saved }}
        onPress={onToggleSaved}
        style={styles.heartButton}
      >
        <View style={styles.heartCircle}>
          <HeartIcon size={14} color={saved ? colors.amber : colors.ink} filled={saved} />
        </View>
      </Pressable>

      {selected && <View pointerEvents="none" style={styles.selectedRing} />}
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    borderRadius: radius.lg,
    overflow: 'hidden',
    backgroundColor: colors.border,
  },
  rail: {
    width: 150,
    aspectRatio: 3 / 4,
  },
  selectedRing: {
    ...StyleSheet.absoluteFill,
    borderRadius: radius.lg,
    borderWidth: 2.5,
    borderColor: colors.lagoon,
  },
  ratingPill: {
    position: 'absolute',
    top: 10,
    left: 10,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 3,
    backgroundColor: colors.overlay,
    paddingHorizontal: 7,
    paddingVertical: 3,
    borderRadius: radius.pill,
  },
  ratingText: {
    color: '#FFFFFF',
    fontFamily: font.extrabold,
    fontSize: 10.5,
    fontVariant: ['tabular-nums'],
  },
  // The 44 pt touch area fills the card's corner. It is real size, not hitSlop,
  // because the card clips touches outside its bounds.
  heartButton: {
    position: 'absolute',
    top: 0,
    right: 0,
    width: 44,
    height: 44,
    paddingTop: 8,
    paddingRight: 8,
    alignItems: 'flex-end',
  },
  heartCircle: {
    width: 26,
    height: 26,
    borderRadius: 13,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: 'rgba(255,255,255,0.85)',
  },
  caption: {
    position: 'absolute',
    left: 10,
    right: 10,
    bottom: 10,
  },
  name: {
    color: '#FFFFFF',
    fontFamily: font.extrabold,
    fontSize: 14,
    letterSpacing: -0.28,
  },
  country: {
    color: 'rgba(255,255,255,0.85)',
    fontFamily: font.semibold,
    fontSize: 10.5,
    marginTop: 1,
  },
});
