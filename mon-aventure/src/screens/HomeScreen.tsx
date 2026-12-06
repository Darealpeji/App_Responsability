import React from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useNavigation } from '@react-navigation/native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { WORLDS } from '../data/demo';
import { useProgress } from '../store/ProgressContext';
import { Logo } from '../components/illustrations/Logo';
import { MeadowScene } from '../components/illustrations/MeadowScene';
import { HeroCharacter } from '../components/illustrations/HeroCharacter';
import { Companion } from '../components/illustrations/Companion';
import { PrimaryButton, SecondaryButton, LightButton } from '../components/GameButton';
import { Icon, IconName } from '../components/icons';

export function HomeScreen() {
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const insets = useSafeAreaInsets();
  const { totalStars, state } = useProgress();

  const playWorld = WORLDS[0];

  const quickTiles: { label: string; icon: IconName; color: string; onPress: () => void }[] = [
    {
      label: 'Cadeaux',
      icon: 'gift',
      color: colors.adventure,
      onPress: () => navigation.navigate('MainTabs', { screen: 'Recompenses' } as never),
    },
    {
      label: 'Carte',
      icon: 'map',
      color: colors.primary,
      onPress: () => navigation.navigate('MainTabs', { screen: 'Mondes' } as never),
    },
    {
      label: 'Étoiles',
      icon: 'star',
      color: colors.energyDark,
      onPress: () => navigation.navigate('MainTabs', { screen: 'Recompenses' } as never),
    },
  ];

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <View style={styles.sceneWrap}>
          <MeadowScene />
        </View>

        <View style={styles.logoWrap}>
          <Logo large />
        </View>

        <View style={styles.charactersRow}>
          <Companion size={86} />
          <HeroCharacter size={150} />
        </View>

        <Text style={styles.welcome}>
          Bonjour {state.profile.name} ! {totalStars > 0 ? `Tu as déjà ${totalStars} étoiles.` : "Prêt pour l'aventure ?"}
        </Text>

        <PrimaryButton
          label="Jouer"
          onPress={() => navigation.navigate('WorldLevels', { worldId: playWorld.id })}
          icon={<Icon name="play" size={24} color={colors.text} />}
          accessibilityLabel="Jouer, aller au premier monde"
          style={styles.playButton}
        />

        <View style={styles.secondaryRow}>
          <SecondaryButton
            label="Mes succès"
            onPress={() => navigation.navigate('MainTabs', { screen: 'Recompenses' } as never)}
            style={styles.halfButton}
          />
          <LightButton
            label="Paramètres"
            onPress={() => navigation.navigate('Settings')}
            icon={<Icon name="settings" size={22} color={colors.deepBlue} />}
            style={styles.halfButton}
          />
        </View>

        <View style={styles.tilesRow}>
          {quickTiles.map((tile) => (
            <Pressable
              key={tile.label}
              onPress={tile.onPress}
              accessibilityRole="button"
              accessibilityLabel={`Accès rapide : ${tile.label}`}
              style={({ pressed }) => [styles.tile, pressed && styles.tilePressed]}
            >
              <Icon name={tile.icon} size={34} color={tile.color} />
              <Text style={styles.tileLabel}>{tile.label}</Text>
            </Pressable>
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
    paddingHorizontal: spacing.lg,
    paddingBottom: spacing.xl,
    gap: spacing.md,
  },
  sceneWrap: {
    marginHorizontal: -spacing.lg,
    marginTop: -spacing.md,
  },
  logoWrap: {
    alignItems: 'center',
    marginTop: spacing.sm,
  },
  charactersRow: {
    flexDirection: 'row',
    alignItems: 'flex-end',
    justifyContent: 'center',
    gap: spacing.md,
    marginTop: -spacing.sm,
  },
  welcome: {
    fontFamily: fonts.bodyBold,
    fontSize: 18,
    color: colors.text,
    textAlign: 'center',
    lineHeight: 24,
  },
  playButton: {
    marginTop: spacing.xs,
  },
  secondaryRow: {
    flexDirection: 'row',
    gap: spacing.md,
  },
  halfButton: {
    flex: 1,
  },
  tilesRow: {
    flexDirection: 'row',
    gap: spacing.md,
    marginTop: spacing.xs,
  },
  tile: {
    flex: 1,
    alignItems: 'center',
    gap: 4,
    paddingVertical: spacing.md,
    paddingHorizontal: spacing.sm,
    backgroundColor: colors.white,
    borderRadius: 24,
    minHeight: 48,
  },
  tilePressed: {
    transform: [{ scale: 0.96 }],
    opacity: 0.9,
  },
  tileLabel: {
    fontFamily: fonts.heading,
    fontSize: 15,
    color: colors.text,
  },
});
