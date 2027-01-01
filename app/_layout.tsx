import {
  Manrope_500Medium,
  Manrope_600SemiBold,
  Manrope_700Bold,
  Manrope_800ExtraBold,
  useFonts,
} from '@expo-google-fonts/manrope';
import { Stack } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import React, { useEffect } from 'react';
import { LogBox } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import { AdaptiveLayoutProvider } from '../src/layout/AdaptiveLayout';
import { AdaptiveShell } from '../src/layout/AdaptiveShell';
import { AppStateProvider } from '../src/state/AppState';
import { colors } from '../src/theme/theme';
import { WatchBridge } from '../src/watch/WatchBridge';

SplashScreen.preventAutoHideAsync().catch(() => {});

// In development builds this banner covers the tab bar and takes the first tap.
// Warnings still show in React Native DevTools.
LogBox.ignoreLogs([/Open debugger to view warnings/]);

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    Manrope_500Medium,
    Manrope_600SemiBold,
    Manrope_700Bold,
    Manrope_800ExtraBold,
  });

  useEffect(() => {
    if (fontsLoaded) SplashScreen.hideAsync().catch(() => {});
  }, [fontsLoaded]);

  if (!fontsLoaded) return null;

  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SafeAreaProvider>
        <AppStateProvider>
          <AdaptiveLayoutProvider>
            <StatusBar style="dark" />
            <WatchBridge />
            <AdaptiveShell>
              <Stack
                screenOptions={{
                  headerShown: false,
                  contentStyle: { backgroundColor: colors.mist },
                }}
              >
                <Stack.Screen name="(tabs)" />
                <Stack.Screen name="destination/[id]" options={{ animation: 'slide_from_right' }} />
              </Stack>
            </AdaptiveShell>
          </AdaptiveLayoutProvider>
        </AppStateProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}
