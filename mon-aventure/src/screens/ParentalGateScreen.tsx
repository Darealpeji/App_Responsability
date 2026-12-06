import React, { useMemo, useState } from 'react';
import { KeyboardAvoidingView, Platform, StyleSheet, Text, TextInput, View } from 'react-native';
import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, radius, spacing } from '../theme';
import { RootStackParamList } from '../navigation/types';
import { GameCard } from '../components/GameCard';
import { PrimaryButton, ActionButton } from '../components/GameButton';
import { Icon } from '../components/icons';

const MAX_ATTEMPTS = 3;

/**
 * Porte adulte : petit calcul à résoudre. Ce mécanisme de démonstration
 * doit être remplacé par une vraie authentification parentale.
 */
export function ParentalGateScreen({ navigation }: NativeStackScreenProps<RootStackParamList, 'ParentalGate'>) {
  const insets = useSafeAreaInsets();
  const question = useMemo(() => {
    const a = 4 + Math.floor(Math.random() * 6);
    const b = 4 + Math.floor(Math.random() * 6);
    return { a, b, answer: a * b };
  }, []);
  const [value, setValue] = useState('');
  const [attempts, setAttempts] = useState(0);
  const [error, setError] = useState('');

  const submit = () => {
    if (parseInt(value.trim(), 10) === question.answer) {
      navigation.replace('AdultArea');
      return;
    }
    const next = attempts + 1;
    setAttempts(next);
    setValue('');
    if (next >= MAX_ATTEMPTS) {
      setError('Trop d’essais : demande à un adulte de t’aider.');
    } else {
      setError(`Ce n’est pas ça, réessaie (${MAX_ATTEMPTS - next} essai${MAX_ATTEMPTS - next > 1 ? 's' : ''} restant${MAX_ATTEMPTS - next > 1 ? 's' : ''}).`);
    }
  };

  const blocked = attempts >= MAX_ATTEMPTS;

  return (
    <KeyboardAvoidingView
      style={[styles.container, { paddingBottom: insets.bottom }]}
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
    >
      <GameCard style={styles.card}>
        <View style={styles.iconWrap}>
          <Icon name="shield" size={40} color={colors.deepBlue} />
        </View>
        <Text style={styles.title}>Espace adulte</Text>
        <Text style={styles.hint}>Pour entrer, résous ce calcul :</Text>
        <Text style={styles.question} accessibilityLabel={`Calcul : ${question.a} fois ${question.b}`}>
          {question.a} × {question.b} = ?
        </Text>
        <TextInput
          style={styles.input}
          value={value}
          onChangeText={setValue}
          onSubmitEditing={submit}
          keyboardType="number-pad"
          placeholder="Ta réponse"
          placeholderTextColor={colors.gray}
          editable={!blocked}
          accessibilityLabel="Réponse du calcul"
          returnKeyType="done"
        />
        {error ? (
          <Text style={styles.error} accessibilityRole="alert">
            {error}
          </Text>
        ) : null}
        {blocked ? (
          <ActionButton label="Retour" onPress={() => navigation.goBack()} />
        ) : (
          <PrimaryButton label="Valider" onPress={submit} />
        )}
      </GameCard>
    </KeyboardAvoidingView>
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
    alignItems: 'center',
    gap: spacing.sm,
  },
  iconWrap: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: colors.sky,
    alignItems: 'center',
    justifyContent: 'center',
  },
  title: {
    fontFamily: fonts.headingBold,
    fontSize: 26,
    color: colors.text,
  },
  hint: {
    fontFamily: fonts.body,
    fontSize: 16,
    color: colors.gray,
    textAlign: 'center',
  },
  question: {
    fontFamily: fonts.headingBold,
    fontSize: 40,
    color: colors.deepBlue,
    marginVertical: spacing.sm,
  },
  input: {
    width: '100%',
    backgroundColor: colors.sky,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    fontFamily: fonts.bodyExtraBold,
    fontSize: 24,
    color: colors.text,
    textAlign: 'center',
    minHeight: 56,
  },
  error: {
    fontFamily: fonts.bodyBold,
    fontSize: 15,
    color: colors.adventure,
    textAlign: 'center',
  },
});
