import React, { useEffect, useMemo, useRef, useState } from 'react';
import { AccessibilityInfo, Animated, StyleSheet } from 'react-native';
import { colors } from '../theme';
import { StarIcon } from './icons';

function useReducedMotion(): boolean {
  const [reduced, setReduced] = useState(false);
  useEffect(() => {
    let mounted = true;
    AccessibilityInfo.isReduceMotionEnabled().then((value) => {
      if (mounted) setReduced(value);
    });
    const sub = AccessibilityInfo.addEventListener('reduceMotionChanged', (value) => setReduced(value));
    return () => {
      mounted = false;
      sub.remove();
    };
  }, []);
  return reduced;
}

/**
 * Courte animation de célébration (éclat d'étoiles, 150-300 ms),
 * désactivée si la préférence système de réduction de mouvement est active.
 */
export function StarBurst({ visible, onDone }: { visible: boolean; onDone?: () => void }) {
  const reduceMotion = useReducedMotion();
  const progress = useRef(new Animated.Value(0)).current;
  const stars = useMemo(
    () =>
      Array.from({ length: 10 }).map((_, i) => ({
        angle: (Math.PI * 2 * i) / 10 + 0.3,
        distance: 70 + (i % 3) * 26,
        size: 16 + (i % 3) * 5,
        delay: i * 18,
      })),
    []
  );

  useEffect(() => {
    if (!visible) return;
    if (reduceMotion) {
      onDone?.();
      return;
    }
    progress.setValue(0);
    const animation = Animated.timing(progress, {
      toValue: 1,
      duration: 650,
      useNativeDriver: true,
    });
    animation.start(({ finished }) => {
      if (finished) onDone?.();
    });
    return () => animation.stop();
  }, [visible, reduceMotion, progress, onDone]);

  if (!visible) return null;

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFill, styles.overlay, { opacity: progress }]}
    >
      {stars.map((star, i) => {
        const x = progress.interpolate({
          inputRange: [0, 1],
          outputRange: [0, Math.cos(star.angle) * star.distance],
        });
        const y = progress.interpolate({
          inputRange: [0, 1],
          outputRange: [0, Math.sin(star.angle) * star.distance - 20],
        });
        const scale = progress.interpolate({ inputRange: [0, 0.35, 1], outputRange: [0.4, 1.15, 0.9] });
        return (
          <Animated.View key={i} style={[styles.star, { transform: [{ translateX: x }, { translateY: y }, { scale }] }]}>
            <StarIcon size={star.size} filled color={i % 2 ? colors.energy : colors.primary} />
          </Animated.View>
        );
      })}
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  overlay: {
    alignItems: 'center',
    justifyContent: 'center',
  },
  star: {
    position: 'absolute',
  },
});
