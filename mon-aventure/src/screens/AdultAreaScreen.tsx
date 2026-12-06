import React, { useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { useProgress } from '../store/ProgressContext';
import { GameCard } from '../components/GameCard';
import { ActionButton, LightButton } from '../components/GameButton';
import { Icon } from '../components/icons';

export function AdultAreaScreen({ navigation }: NativeStackScreenProps<RootStackParamList, 'AdultArea'>) {
  const { resetProgress, state } = useProgress();
  const insets = useSafeAreaInsets();
  const [confirming, setConfirming] = useState(false);

  const onReset = () => {
    if (!confirming) {
      setConfirming(true);
      return;
    }
    resetProgress();
    setConfirming(false);
    navigation.navigate('MainTabs');
  };

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <GameCard style={styles.card} bg={colors.cream}>
          <View style={styles.row}>
            <Icon name="shield" size={26} color={colors.deepBlue} />
            <Text style={styles.sectionTitle}>Espace adulte (démo)</Text>
          </View>
          <Text style={styles.hint}>
            Cette zone est protégée par un calcul. Dans la version finale, elle sera protégée par un code parent ou une
            authentification réelle.
          </Text>
        </GameCard>

        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Progression</Text>
          <Text style={styles.hint}>
            Actuellement : {state.profile.name}, niveau {Math.min(99, Object.keys(state.starsByLevel).length + 1)}. La sauvegarde
            est locale et temporaire (démo).
          </Text>
          {confirming ? (
            <ActionButton label="Confirmer la remise à zéro" onPress={onReset} />
          ) : (
            <ActionButton
              label="Remettre la progression à zéro"
              onPress={onReset}
              icon={<Icon name="reset" size={22} color={colors.white} />}
            />
          )}
        </GameCard>

        <GameCard style={styles.card}>
          <LightButton label="Quitter l'espace adulte" onPress={() => navigation.navigate('MainTabs')} />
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
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
  },
  sectionTitle: {
    fontFamily: fonts.headingBold,
    fontSize: 19,
    color: colors.text,
  },
  hint: {
    fontFamily: fonts.body,
    fontSize: 14,
    color: colors.gray,
    lineHeight: 20,
  },
});
