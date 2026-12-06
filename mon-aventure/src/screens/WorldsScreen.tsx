import React from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useNavigation } from '@react-navigation/native';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { WORLDS } from '../data/demo';
import { useProgress } from '../store/ProgressContext';
import { WorldCard } from '../components/WorldCard';

export function WorldsScreen() {
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { worldStars } = useProgress();

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <Text style={styles.intro}>Choisis un monde à explorer. Chaque monde compte 5 niveaux.</Text>
        {WORLDS.map((world, index) => {
          const { earned, max } = worldStars(world.id);
          const prev = index > 0 ? WORLDS[index - 1] : undefined;
          const prevStars = prev ? worldStars(prev.id) : { earned: 1, max: 1 };
          const locked = !!prev && prevStars.earned < prevStars.max;
          return (
            <WorldCard
              key={world.id}
              world={world}
              earned={earned}
              max={max}
              locked={locked}
              onPress={() => navigation.navigate('WorldLevels', { worldId: world.id })}
            />
          );
        })}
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
  intro: {
    fontFamily: fonts.bodyBold,
    fontSize: 17,
    color: colors.text,
    textAlign: 'center',
    lineHeight: 23,
  },
});
