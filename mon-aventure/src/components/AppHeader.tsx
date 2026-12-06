import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts } from '../theme';
import { LightButton } from './GameButton';
import { Icon } from './icons';

export function AppHeader({
  title,
  onBack,
  right,
}: {
  title: string;
  onBack?: () => void;
  right?: React.ReactNode;
}) {
  const insets = useSafeAreaInsets();
  return (
    <View style={[styles.header, { paddingTop: insets.top + 6 }]}>
      <View style={styles.side}>
        {onBack ? (
          <LightButton
            label="Retour"
            onPress={onBack}
            icon={<Icon name="back" size={20} color={colors.deepBlue} />}
            accessibilityLabel="Retour à l'écran précédent"
            style={styles.backButton}
            textStyle={styles.backLabel}
          />
        ) : null}
      </View>
      <Text style={styles.title} numberOfLines={1}>
        {title}
      </Text>
      <View style={[styles.side, styles.sideRight]}>{right}</View>
    </View>
  );
}

const styles = StyleSheet.create({
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: colors.sky,
    paddingBottom: 8,
    paddingHorizontal: 12,
    gap: 8,
  },
  side: {
    minWidth: 76,
  },
  sideRight: {
    alignItems: 'flex-end',
  },
  title: {
    flex: 1,
    fontFamily: fonts.headingBold,
    fontSize: 24,
    color: colors.text,
    textAlign: 'center',
  },
  backButton: {
    height: 44,
    borderRadius: 16,
  },
  backLabel: {
    fontSize: 16,
  },
});
