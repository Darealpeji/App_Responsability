import React from 'react';
import { StyleProp, StyleSheet, View, ViewStyle } from 'react-native';
import { colors, radius, shadows } from '../theme';

export function GameCard({
  children,
  style,
  padded = true,
  bg = colors.white,
}: {
  children: React.ReactNode;
  style?: StyleProp<ViewStyle>;
  padded?: boolean;
  bg?: string;
}) {
  return (
    <View style={[styles.card, { backgroundColor: bg }, padded && styles.padded, style]}>{children}</View>
  );
}

const styles = StyleSheet.create({
  card: {
    borderRadius: radius.lg,
    ...shadows.card,
  },
  padded: {
    padding: 16,
  },
});
