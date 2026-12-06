import React, { useRef } from 'react';
import { Animated, Pressable, StyleProp, StyleSheet, Text, TextStyle, ViewStyle } from 'react-native';
import { colors, fonts, radius, shadows } from '../theme';

type Variant = 'primary' | 'secondary' | 'positive' | 'action' | 'light';

interface GameButtonProps {
  label: string;
  onPress: () => void;
  variant?: Variant;
  disabled?: boolean;
  icon?: React.ReactNode;
  style?: StyleProp<ViewStyle>;
  textStyle?: StyleProp<TextStyle>;
  accessibilityLabel?: string;
}

const VARIANTS: Record<Variant, { bg: string; bgDark: string; text: string; height: number }> = {
  primary: { bg: colors.energy, bgDark: colors.energyDark, text: colors.text, height: 64 },
  secondary: { bg: colors.primary, bgDark: colors.primaryDark, text: colors.white, height: 60 },
  positive: { bg: colors.nature, bgDark: colors.natureDark, text: colors.white, height: 60 },
  action: { bg: colors.adventure, bgDark: colors.adventureDark, text: colors.white, height: 60 },
  light: { bg: colors.white, bgDark: colors.lockedSurface, text: colors.deepBlue, height: 52 },
};

export function GameButton({
  label,
  onPress,
  variant = 'primary',
  disabled = false,
  icon,
  style,
  textStyle,
  accessibilityLabel,
}: GameButtonProps) {
  const v = VARIANTS[variant];
  const scale = useRef(new Animated.Value(1)).current;

  const pressIn = () => {
    Animated.spring(scale, { toValue: 0.95, useNativeDriver: true, speed: 30, bounciness: 6 }).start();
  };
  const pressOut = () => {
    Animated.spring(scale, { toValue: 1, useNativeDriver: true, speed: 30, bounciness: 6 }).start();
  };

  return (
    <Animated.View style={[styles.wrapper, { height: v.height, transform: [{ scale }] }, style]}>
      <Pressable
        onPress={onPress}
        onPressIn={pressIn}
        onPressOut={pressOut}
        disabled={disabled}
        accessibilityRole="button"
        accessibilityLabel={accessibilityLabel ?? label}
        accessibilityState={{ disabled }}
        style={[
          styles.button,
          {
            backgroundColor: v.bg,
            borderBottomColor: v.bgDark,
            borderBottomWidth: 5,
            opacity: disabled ? 0.55 : 1,
          },
        ]}
      >
        {icon}
        <Text style={[styles.label, { color: v.text }, textStyle]} numberOfLines={1}>
          {label}
        </Text>
      </Pressable>
    </Animated.View>
  );
}

export const PrimaryButton = (p: Omit<GameButtonProps, 'variant'>) => <GameButton {...p} variant="primary" />;
export const SecondaryButton = (p: Omit<GameButtonProps, 'variant'>) => <GameButton {...p} variant="secondary" />;
export const PositiveButton = (p: Omit<GameButtonProps, 'variant'>) => <GameButton {...p} variant="positive" />;
export const ActionButton = (p: Omit<GameButtonProps, 'variant'>) => <GameButton {...p} variant="action" />;
export const LightButton = (p: Omit<GameButtonProps, 'variant'>) => <GameButton {...p} variant="light" />;

const styles = StyleSheet.create({
  wrapper: {
    borderRadius: radius.lg,
    ...shadows.button,
  },
  button: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 10,
    borderRadius: radius.lg,
    paddingHorizontal: 20,
    minHeight: 48,
  },
  label: {
    fontFamily: fonts.heading,
    fontSize: 20,
    textAlign: 'center',
  },
});
