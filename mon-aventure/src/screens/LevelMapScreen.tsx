import React, { useMemo } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { NativeStackScreenProps } from '@react-navigation/native-stack';
import Svg, { Path } from 'react-native-svg';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { WORLDS } from '../data/demo';
import { useProgress } from '../store/ProgressContext';
import { LevelNode } from '../components/LevelNode';
import { GameCard } from '../components/GameCard';
import { WorldArt } from '../components/illustrations/WorldArt';

const NODE_GAP = 118;
const X_PATTERN = [0.28, 0.72, 0.3, 0.7, 0.5];

export function LevelMapScreen({ navigation, route }: NativeStackScreenProps<RootStackParamList, 'WorldLevels'>) {
  const { worldId } = route.params;
  const world = WORLDS.find((w) => w.id === worldId) ?? WORLDS[0];
  const { levelState, starsFor, worldStars, totalStars } = useProgress();

  const height = world.levels.length * NODE_GAP + 60;

  const points = useMemo(
    () =>
      world.levels.map((_, i) => ({
        x: X_PATTERN[i % X_PATTERN.length] * 100,
        y: ((40 + i * NODE_GAP) / height) * 100,
      })),
    [world.levels.length, height]
  );

  const pathD = useMemo(() => {
    if (points.length === 0) return '';
    let d = `M ${points[0].x} ${points[0].y}`;
    for (let i = 1; i < points.length; i++) {
      const prev = points[i - 1];
      const curr = points[i];
      const midY = (prev.y + curr.y) / 2;
      d += ` C ${prev.x} ${midY}, ${curr.x} ${midY}, ${curr.x} ${curr.y}`;
    }
    return d;
  }, [points]);

  const { earned, max } = worldStars(world.id);

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <GameCard style={styles.headerCard}>
          <WorldArt kind={world.art} height={110} />
          <Text style={styles.worldName}>{world.name}</Text>
          <Text style={styles.starsText}>
            {earned}/{max} étoiles dans ce monde · {totalStars} au total
          </Text>
        </GameCard>

        <View style={[styles.map, { height }]}>
          <Svg width="100%" height="100%" viewBox="0 0 100 100" preserveAspectRatio="none" style={styles.pathSvg}>
            <Path
              d={pathD}
              stroke={colors.cream}
              strokeWidth={12}
              fill="none"
              strokeLinecap="round"
              vectorEffect="non-scaling-stroke"
            />
            <Path
              d={pathD}
              stroke={colors.energyDark}
              strokeWidth={3}
              strokeDasharray="0.5 6"
              fill="none"
              strokeLinecap="round"
              vectorEffect="non-scaling-stroke"
            />
          </Svg>
          {world.levels.map((level, i) => {
            const state = levelState(world.id, level.id, i);
            const px = X_PATTERN[i % X_PATTERN.length] * 100;
            return (
              <View key={level.id} style={[styles.nodeWrap, { top: 40 + i * NODE_GAP - 28, left: `${px}%` }]}>
                <LevelNode
                  number={level.number}
                  state={state}
                  stars={starsFor(world.id, level.id)}
                  onPress={
                    state === 'locked'
                      ? undefined
                      : () => navigation.navigate('LevelPlay', { worldId: world.id, levelId: level.id })
                  }
                />
              </View>
            );
          })}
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
  headerCard: {
    gap: 8,
  },
  worldName: {
    fontFamily: fonts.headingBold,
    fontSize: 24,
    color: colors.text,
    textAlign: 'center',
  },
  starsText: {
    fontFamily: fonts.bodyExtraBold,
    fontSize: 16,
    color: colors.deepBlue,
    textAlign: 'center',
  },
  map: {
    width: '100%',
    position: 'relative',
  },
  pathSvg: {
    position: 'absolute',
    top: 0,
    left: 0,
  },
  nodeWrap: {
    position: 'absolute',
    transform: [{ translateX: -28 }],
  },
});
