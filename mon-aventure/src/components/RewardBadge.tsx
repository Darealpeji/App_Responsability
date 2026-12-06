import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { colors, fonts, radius } from '../theme';
import { DemoReward } from '../data/demo';
import { Icon, IconName } from './icons';

export function RewardBadge({ reward, obtained }: { reward: DemoReward; obtained: boolean }) {
  return (
    <View
      style={[styles.card, obtained ? styles.obtained : styles.locked]}
      accessibilityRole="text"
      accessibilityLabel={`${reward.name}, ${obtained ? 'obtenu' : 'à découvrir'}`}
    >
      <View style={[styles.iconWrap, { backgroundColor: obtained ? colors.cream : colors.lockedSurface }]}>
        <Icon name={reward.icon as IconName} size={34} color={obtained ? colors.energyDark : colors.locked} />
      </View>
      <Text style={[styles.name, !obtained && styles.lockedText]} numberOfLines={2}>
        {reward.name}
      </Text>
      <Text style={styles.condition} numberOfLines={2}>
        {obtained ? reward.description : `À découvrir : ${reward.condition}`}
      </Text>
      <View style={[styles.state, { backgroundColor: obtained ? colors.nature : colors.lockedSurface }]}>
        <Text style={[styles.stateText, { color: obtained ? colors.white : colors.gray }]}>
          {obtained ? 'Obtenu' : 'À découvrir'}
        </Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    flex: 1,
    minWidth: 140,
    borderRadius: radius.lg,
    padding: 14,
    alignItems: 'center',
    gap: 6,
    backgroundColor: colors.white,
  },
  obtained: {
    borderWidth: 3,
    borderColor: colors.energy,
  },
  locked: {
    opacity: 0.75,
  },
  iconWrap: {
    width: 64,
    height: 64,
    borderRadius: 32,
    alignItems: 'center',
    justifyContent: 'center',
  },
  name: {
    fontFamily: fonts.heading,
    fontSize: 16,
    color: colors.text,
    textAlign: 'center',
  },
  lockedText: {
    color: colors.gray,
  },
  condition: {
    fontFamily: fonts.body,
    fontSize: 12.5,
    color: colors.gray,
    textAlign: 'center',
    lineHeight: 16,
  },
  state: {
    borderRadius: 999,
    paddingHorizontal: 12,
    paddingVertical: 4,
    marginTop: 2,
  },
  stateText: {
    fontFamily: fonts.bodyBold,
    fontSize: 12.5,
  },
});
