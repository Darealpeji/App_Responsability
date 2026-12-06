import React from 'react';
import { StyleSheet, View } from 'react-native';
import { StarIcon } from './icons';

export function StarRating({ stars, size = 18 }: { stars: number; size?: number }) {
  return (
    <View style={styles.row} accessibilityRole="text" accessibilityLabel={`${stars} étoile${stars > 1 ? 's' : ''} sur 3`}>
      {[1, 2, 3].map((i) => (
        <StarIcon key={i} size={size} filled={i <= stars} />
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    gap: 2,
  },
});
