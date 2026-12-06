import React, { useRef } from 'react';
import { Animated, Pressable, StyleSheet, Text, View } from 'react-native';
import { colors, fonts, shadows, touchTarget } from '../theme';
import { LevelState } from '../store/ProgressContext';
import { Icon, StarIcon } from './icons';
import { StarRating } from './StarRating';

const NODE = touchTarget.node;

const STATE_STYLE: Record<LevelState, { bg: string; border: string; text: string }> = {
  locked: { bg: colors.lockedSurface, border: colors.locked, text: colors.gray },
  available: { bg: colors.energy, border: colors.energyDark, text: colors.text },
  completed: { bg: colors.nature, border: colors.natureDark, text: colors.white },
};

export function LevelNode({
  number,
  state,
  stars,
  onPress,
}: {
  number: number;
  state: LevelState;
  stars: number;
  onPress?: () => void;
}) {
  const s = STATE_STYLE[state];
  const scale = useRef(new Animated.Value(1)).current;
  const interactive = state !== 'locked' && !!onPress;

  return (
    <View style={styles.column}>
      <Animated.View style={{ transform: [{ scale }] }}>
        <Pressable
          onPress={onPress}
          disabled={!interactive}
          onPressIn={() =>
            Animated.spring(scale, { toValue: 0.92, useNativeDriver: true, speed: 30 }).start()
          }
          onPressOut={() => Animated.spring(scale, { toValue: 1, useNativeDriver: true, speed: 30 }).start()}
          accessibilityRole={interactive ? 'button' : 'text'}
          accessibilityLabel={
            state === 'locked'
              ? `Niveau ${number}, verrouillé`
              : state === 'completed'
                ? `Niveau ${number}, terminé, ${stars} étoiles sur 3`
                : `Niveau ${number}, disponible`
          }
          style={[
            styles.node,
            {
              width: NODE,
              height: NODE,
              backgroundColor: s.bg,
              borderColor: s.border,
              opacity: state === 'locked' ? 0.8 : 1,
            },
          ]}
        >
          {state === 'locked' ? (
            <Icon name="lock" size={24} color={colors.gray} />
          ) : state === 'completed' ? (
            <Icon name="check" size={28} color={colors.white} />
          ) : (
            <Text style={[styles.number, { color: s.text }]}>{number}</Text>
          )}
        </Pressable>
      </Animated.View>
      <View style={styles.stars}>
        {state === 'completed' ? (
          <StarRating stars={stars} size={15} />
        ) : (
          <View style={styles.placeholderStars}>
            {[0, 1, 2].map((i) => (
              <StarIcon key={i} size={13} filled={false} />
            ))}
          </View>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  column: {
    alignItems: 'center',
    gap: 4,
  },
  node: {
    borderRadius: NODE / 2,
    borderWidth: 3,
    alignItems: 'center',
    justifyContent: 'center',
    ...shadows.card,
  },
  number: {
    fontFamily: fonts.headingBold,
    fontSize: 24,
  },
  stars: {
    height: 18,
  },
  placeholderStars: {
    flexDirection: 'row',
    gap: 2,
  },
});
