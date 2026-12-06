import React, { useRef, useState } from 'react';
import { Animated, StyleSheet, Text, View } from 'react-native';
import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { WORLDS } from '../data/demo';
import { useProgress } from '../store/ProgressContext';
import { GameCard } from '../components/GameCard';
import { PositiveButton } from '../components/GameButton';
import { StarBurst } from '../components/StarBurst';
import { StarIcon } from '../components/icons';
import { WorldArt } from '../components/illustrations/WorldArt';

export function LevelPlayScreen({ navigation, route }: NativeStackScreenProps<RootStackParamList, 'LevelPlay'>) {
  const { worldId, levelId } = route.params;
  const world = WORLDS.find((w) => w.id === worldId) ?? WORLDS[0];
  const level = world.levels.find((l) => l.id === levelId) ?? world.levels[0];
  const { completeLevel, newRewardIds } = useProgress();
  const insets = useSafeAreaInsets();

  const [tapped, setTapped] = useState(0);
  const [finished, setFinished] = useState(false);
  const [celebrate, setCelebrate] = useState(false);
  const pop = useRef(new Animated.Value(1)).current;

  const tapStar = () => {
    if (tapped >= 3 || finished) return;
    const next = tapped + 1;
    setTapped(next);
    Animated.sequence([
      Animated.spring(pop, { toValue: 1.25, useNativeDriver: true, speed: 30, bounciness: 10 }),
      Animated.spring(pop, { toValue: 1, useNativeDriver: true, speed: 30, bounciness: 6 }),
    ]).start();
  };

  const finish = () => {
    completeLevel(worldId, levelId, tapped);
    setFinished(true);
    setCelebrate(true);
  };

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <StarBurst visible={celebrate && newRewardIds.length >= 0} onDone={() => setCelebrate(false)} />
      <GameCard style={styles.card}>
        <WorldArt kind={world.art} height={100} />
        <Text style={styles.worldName}>{world.name}</Text>
        <Text style={styles.levelTitle}>
          Niveau {level.number} · {level.label}
        </Text>
        <Text style={styles.instructions}>
          {finished ? 'Bravo, niveau terminé !' : 'Touche les 3 étoiles pour réussir le niveau, puis valide.'}
        </Text>
        <Animated.View style={[styles.starsRow, { transform: [{ scale: pop }] }]}>
          {[1, 2, 3].map((i) => (
            <View key={i}>
              {tapped >= i || finished ? (
                <StarIcon size={64} filled color={colors.energy} />
              ) : (
                <StarIcon size={64} filled={false} />
              )}
            </View>
          ))}
        </Animated.View>
        {!finished ? (
          <>
            <PositiveButton
              label={tapped >= 3 ? 'Valider le niveau' : `Toucher les étoiles (${tapped}/3)`}
              onPress={tapped >= 3 ? finish : tapStar}
              style={styles.validate}
            />
          </>
        ) : (
          <PositiveButton
            label="Retour à la carte"
            onPress={() => navigation.goBack()}
            style={styles.validate}
          />
        )}
      </GameCard>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.sky,
    padding: spacing.lg,
    justifyContent: 'center',
  },
  card: {
    gap: spacing.sm,
    alignItems: 'center',
  },
  worldName: {
    fontFamily: fonts.bodyBold,
    fontSize: 15,
    color: colors.gray,
  },
  levelTitle: {
    fontFamily: fonts.headingBold,
    fontSize: 26,
    color: colors.text,
    textAlign: 'center',
  },
  instructions: {
    fontFamily: fonts.body,
    fontSize: 16,
    color: colors.text,
    textAlign: 'center',
    lineHeight: 22,
  },
  starsRow: {
    flexDirection: 'row',
    gap: spacing.md,
    paddingVertical: spacing.md,
    minHeight: 64,
  },
  validate: {
    alignSelf: 'stretch',
    marginTop: spacing.sm,
  },
});
