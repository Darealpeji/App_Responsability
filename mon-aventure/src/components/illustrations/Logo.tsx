import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { colors, fonts } from '../../theme';
import { Icon } from '../icons';

/**
 * Logo texte original « Mon Aventure » avec étincelles.
 */
export function Logo({ large = false }: { large?: boolean }) {
  return (
    <View style={styles.container} accessibilityRole="header" accessibilityLabel="Mon Aventure">
      <Icon name="sparkle" size={large ? 30 : 22} color={colors.energy} />
      <Text style={[styles.text, large ? styles.textLarge : styles.textSmall]}>
        <Text style={{ color: colors.deepBlue }}>Mon </Text>
        <Text style={{ color: colors.primary }}>Aventure</Text>
      </Text>
      <Icon name="star" size={large ? 26 : 18} color={colors.energy} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  text: {
    fontFamily: fonts.headingBold,
  },
  textLarge: {
    fontSize: 46,
    lineHeight: 54,
    letterSpacing: 0.5,
  },
  textSmall: {
    fontSize: 30,
    lineHeight: 38,
  },
});
