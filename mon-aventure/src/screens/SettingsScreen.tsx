import React from 'react';
import { ScrollView, StyleSheet, Switch, Text, View } from 'react-native';
import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { useProgress } from '../store/ProgressContext';
import { GameCard } from '../components/GameCard';
import { SecondaryButton } from '../components/GameButton';
import { Icon } from '../components/icons';

export function SettingsScreen({ navigation }: NativeStackScreenProps<RootStackParamList, 'Settings'>) {
  const { state, toggleMusic, toggleSfx } = useProgress();
  const insets = useSafeAreaInsets();

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Sons</Text>
          <View style={styles.row}>
            <View style={styles.rowLabel}>
              <Icon name={state.prefs.music ? 'music' : 'musicOff'} size={26} color={colors.primary} />
              <Text style={styles.rowText}>Musique</Text>
            </View>
            <Switch
              value={state.prefs.music}
              onValueChange={toggleMusic}
              trackColor={{ false: colors.locked, true: colors.primary }}
              thumbColor={colors.white}
              accessibilityLabel="Activer ou couper la musique"
            />
          </View>
          <View style={styles.row}>
            <View style={styles.rowLabel}>
              <Icon name={state.prefs.sfx ? 'sound' : 'soundOff'} size={26} color={colors.primary} />
              <Text style={styles.rowText}>Effets sonores</Text>
            </View>
            <Switch
              value={state.prefs.sfx}
              onValueChange={toggleSfx}
              trackColor={{ false: colors.locked, true: colors.primary }}
              thumbColor={colors.white}
              accessibilityLabel="Activer ou couper les effets sonores"
            />
          </View>
        </GameCard>

        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Espace adulte</Text>
          <Text style={styles.hint}>
            Les réglages sensibles sont réservés aux adultes et protégés par un petit calcul.
          </Text>
          <SecondaryButton
            label="Espace adulte"
            onPress={() => navigation.navigate('ParentalGate')}
            icon={<Icon name="shield" size={22} color={colors.white} />}
          />
        </GameCard>

        <GameCard style={styles.card} bg={colors.cream}>
          <Text style={styles.sectionTitle}>À propos</Text>
          <Text style={styles.hint}>
            Mon Aventure — démo. La progression est enregistrée en mémoire sur l'appareil (démo) ; les sons et la sauvegarde
            distante seront connectés plus tard.
          </Text>
        </GameCard>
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
  card: {
    gap: spacing.sm,
  },
  sectionTitle: {
    fontFamily: fonts.headingBold,
    fontSize: 19,
    color: colors.text,
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    minHeight: 48,
  },
  rowLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
  },
  rowText: {
    fontFamily: fonts.bodyBold,
    fontSize: 17,
    color: colors.text,
  },
  hint: {
    fontFamily: fonts.body,
    fontSize: 14,
    color: colors.gray,
    lineHeight: 20,
  },
});
