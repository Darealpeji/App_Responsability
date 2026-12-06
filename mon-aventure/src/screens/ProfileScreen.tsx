import React, { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, radius, spacing } from '../theme';
import { AVATARS, WORLDS } from '../data/demo';
import { useProgress } from '../store/ProgressContext';
import { GameCard } from '../components/GameCard';
import { Avatar } from '../components/illustrations/Avatar';
import { ProgressBar } from '../components/ProgressBar';
import { Icon } from '../components/icons';

const MAX_STARS = WORLDS.reduce((sum, w) => sum + w.levels.length, 0) * 3;

export function ProfileScreen() {
  const { state, totalStars, completedLevels, setProfileName, setAvatar } = useProgress();
  const insets = useSafeAreaInsets();
  const [draftName, setDraftName] = useState(state.profile.name);

  const level = Math.min(99, completedLevels + 1);

  return (
    <View style={[styles.container, { paddingBottom: insets.bottom }]}>
      <ScrollView contentContainerStyle={styles.scroll} showsVerticalScrollIndicator={false}>
        <GameCard style={styles.card}>
          <Avatar avatarId={state.profile.avatarId} size={110} />
          <Text style={styles.name}>{state.profile.name}</Text>
          <View style={styles.levelBadge}>
            <Icon name="bolt" size={18} color={colors.white} />
            <Text style={styles.levelText}>Niveau {level}</Text>
          </View>
        </GameCard>

        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Choisir un avatar</Text>
          <View style={styles.avatarRow}>
            {AVATARS.map((avatar) => {
              const selected = avatar.id === state.profile.avatarId;
              return (
                <Pressable
                  key={avatar.id}
                  onPress={() => setAvatar(avatar.id)}
                  accessibilityRole="button"
                  accessibilityLabel={`Avatar ${avatar.label}${selected ? ', sélectionné' : ''}`}
                  accessibilityState={{ selected }}
                  style={[styles.avatarChoice, selected && styles.avatarChoiceSelected]}
                >
                  <Avatar avatarId={avatar.id} size={58} />
                  {selected && (
                    <View style={styles.checkBadge}>
                      <Icon name="check" size={14} color={colors.white} />
                    </View>
                  )}
                </Pressable>
              );
            })}
          </View>
        </GameCard>

        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Nom du profil</Text>
          <TextInput
            style={styles.input}
            value={draftName}
            onChangeText={setDraftName}
            onBlur={() => setProfileName(draftName)}
            onSubmitEditing={() => setProfileName(draftName)}
            placeholder="Nom de l'aventurier"
            placeholderTextColor={colors.gray}
            maxLength={16}
            accessibilityLabel="Nom du profil"
          />
          <Text style={styles.hint}>Ce nom reste sur cet appareil uniquement.</Text>
        </GameCard>

        <GameCard style={styles.card}>
          <Text style={styles.sectionTitle}>Ma progression</Text>
          <View style={styles.progressRow}>
            <Text style={styles.progressText}>
              {totalStars}/{MAX_STARS} étoiles · {completedLevels} niveaux terminés
            </Text>
          </View>
          <ProgressBar ratio={totalStars / MAX_STARS} color={colors.energyDark} />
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
    alignItems: 'center',
    gap: spacing.sm,
  },
  name: {
    fontFamily: fonts.headingBold,
    fontSize: 28,
    color: colors.text,
  },
  levelBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: colors.primary,
    borderRadius: radius.pill,
    paddingHorizontal: 16,
    paddingVertical: 6,
  },
  levelText: {
    fontFamily: fonts.heading,
    fontSize: 16,
    color: colors.white,
  },
  sectionTitle: {
    fontFamily: fonts.headingBold,
    fontSize: 19,
    color: colors.text,
    alignSelf: 'flex-start',
  },
  avatarRow: {
    flexDirection: 'row',
    gap: spacing.md,
    justifyContent: 'center',
    width: '100%',
  },
  avatarChoice: {
    borderRadius: radius.md,
    padding: 6,
    borderWidth: 3,
    borderColor: 'transparent',
    minWidth: 48,
    minHeight: 48,
  },
  avatarChoiceSelected: {
    borderColor: colors.primary,
    backgroundColor: colors.sky,
  },
  checkBadge: {
    position: 'absolute',
    right: 2,
    bottom: 2,
    width: 22,
    height: 22,
    borderRadius: 11,
    backgroundColor: colors.nature,
    alignItems: 'center',
    justifyContent: 'center',
  },
  input: {
    width: '100%',
    backgroundColor: colors.sky,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    fontFamily: fonts.bodyBold,
    fontSize: 17,
    color: colors.text,
    minHeight: 48,
  },
  hint: {
    fontFamily: fonts.body,
    fontSize: 13,
    color: colors.gray,
    alignSelf: 'flex-start',
  },
  progressRow: {
    width: '100%',
  },
  progressText: {
    fontFamily: fonts.bodyBold,
    fontSize: 15,
    color: colors.deepBlue,
    marginBottom: spacing.xs,
  },
});
