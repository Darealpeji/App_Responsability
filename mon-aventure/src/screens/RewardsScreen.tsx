import React, { useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, spacing } from '../theme';
import { useProgress } from '../store/ProgressContext';
import { GameCard } from '../components/GameCard';
import { RewardBadge } from '../components/RewardBadge';
import { StarBurst } from '../components/StarBurst';
import { Icon } from '../components/icons';

export function RewardsScreen() {
  const { totalStars, completedLevels, unlockedRewards, newRewardIds, clearNewRewards } = useProgress();
  const insets = useSafeAreaInsets();
  const [celebrating, setCelebrating] = useState(false);

  React.useEffect(() => {
    if (newRewardIds.length > 0) setCelebrating(true);
  }, [newRewardIds]);

  const obtained = unlockedRewards.filter((r) => r.obtained).length;

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <StarBurst
        visible={celebrating}
        onDone={() => {
          setCelebrating(false);
          clearNewRewards();
        }}
      />
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <GameCard style={styles.totalCard} bg={colors.cream}>
          <View style={styles.totalIcon}>
            <Icon name="star" size={44} color={colors.energyDark} />
          </View>
          <Text style={styles.totalNumber}>{totalStars}</Text>
          <Text style={styles.totalLabel}>étoile{totalStars > 1 ? 's' : ''} au total</Text>
          <Text style={styles.subLabel}>
            {completedLevels} niveau{completedLevels > 1 ? 'x' : ''} terminé{completedLevels > 1 ? 's' : ''} · {obtained}/{unlockedRewards.length} récompenses
          </Text>
        </GameCard>

        <Text style={styles.sectionTitle}>Trophées, badges et objets</Text>
        <View style={styles.grid}>
          {unlockedRewards.map((reward) => (
            <RewardBadge key={reward.id} reward={reward} obtained={reward.obtained} />
          ))}
        </View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.sky,
  },
  scroll: {
    padding: spacing.lg,
    gap: spacing.lg,
    paddingBottom: spacing.xxl,
  },
  totalCard: {
    alignItems: 'center',
    gap: 2,
    paddingVertical: spacing.lg,
  },
  totalIcon: {
    width: 76,
    height: 76,
    borderRadius: 38,
    backgroundColor: colors.white,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: spacing.sm,
  },
  totalNumber: {
    fontFamily: fonts.headingBold,
    fontSize: 44,
    color: colors.text,
    lineHeight: 50,
  },
  totalLabel: {
    fontFamily: fonts.heading,
    fontSize: 20,
    color: colors.deepBlue,
  },
  subLabel: {
    fontFamily: fonts.body,
    fontSize: 14,
    color: colors.gray,
    marginTop: spacing.xs,
  },
  sectionTitle: {
    fontFamily: fonts.headingBold,
    fontSize: 22,
    color: colors.text,
  },
  grid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.md,
  },
});
