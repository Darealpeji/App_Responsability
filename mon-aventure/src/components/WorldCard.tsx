import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { colors, fonts, radius, shadows, spacing } from '../theme';
import { DemoWorld } from '../data/demo';
import { WorldArt } from './illustrations/WorldArt';
import { ProgressBar } from './ProgressBar';
import { Icon } from './icons';

export function WorldCard({
  world,
  earned,
  max,
  locked,
  onPress,
}: {
  world: DemoWorld;
  earned: number;
  max: number;
  locked: boolean;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      disabled={locked}
      accessibilityRole="button"
      accessibilityLabel={`${world.name}, ${world.levels.length} étapes, ${earned} étoiles sur ${max}${locked ? ', verrouillé' : ''}`}
      style={({ pressed }) => [styles.card, pressed && !locked && styles.pressed, locked && styles.locked]}
    >
      <WorldArt kind={world.art} />
      <View style={styles.body}>
        <View style={styles.titleRow}>
          <Text style={styles.name}>{world.name}</Text>
          {locked && <Icon name="lock" size={20} color={colors.gray} />}
        </View>
        <Text style={styles.tagline}>{world.tagline}</Text>
        <View style={styles.footer}>
          <Text style={styles.steps}>
            {world.levels.length} étapes · {earned}/{max} ★
          </Text>
          <ProgressBar ratio={max > 0 ? earned / max : 0} color={colors.energyDark} height={10} />
        </View>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: colors.white,
    borderRadius: radius.xl,
    overflow: 'hidden',
    ...shadows.card,
  },
  pressed: {
    transform: [{ scale: 0.98 }],
    opacity: 0.9,
  },
  locked: {
    opacity: 0.65,
  },
  body: {
    padding: spacing.md,
    gap: 6,
  },
  titleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  name: {
    fontFamily: fonts.heading,
    fontSize: 21,
    color: colors.text,
  },
  tagline: {
    fontFamily: fonts.body,
    fontSize: 14,
    color: colors.gray,
    lineHeight: 19,
  },
  footer: {
    gap: 6,
    marginTop: 2,
  },
  steps: {
    fontFamily: fonts.bodyBold,
    fontSize: 14,
    color: colors.deepBlue,
  },
});
