import React from 'react';
import Svg, { Circle, Ellipse, Path } from 'react-native-svg';
import { colors } from '../../theme';

/**
 * Petit compagnon fantastique original : boule lilas ailée avec une antenne-étoile.
 */
export function Companion({ size = 90 }: { size?: number }) {
  return (
    <Svg width={size} height={size * 0.95} viewBox="0 0 100 95" accessibilityRole="image" accessibilityLabel="Compagnon fantastique">
      <Ellipse cx={50} cy={88} rx={26} ry={5} fill={colors.text} opacity={0.12} />
      {/* ailes */}
      <Path d="M26 44 Q8 34 12 20 Q26 24 32 40z" fill={colors.white} stroke={colors.locked} strokeWidth={2.5} />
      <Path d="M74 44 Q92 34 88 20 Q74 24 68 40z" fill={colors.white} stroke={colors.locked} strokeWidth={2.5} />
      {/* corps */}
      <Circle cx={50} cy={54} r={30} fill={colors.lilac} stroke="#9166E0" strokeWidth={3} />
      <Ellipse cx={50} cy={66} rx={17} ry={11} fill={colors.cream} />
      {/* antenne étoile */}
      <Path d="M50 24 V14" stroke="#9166E0" strokeWidth={3} strokeLinecap="round" />
      <Path d="M50 4l2 4.4 4.8.6-3.5 3.3.9 4.7L50 15l-4.2 2.2.9-4.7L43.2 9.2 48 8.6z" fill={colors.energy} stroke={colors.energyDark} strokeWidth={1.4} />
      {/* visage */}
      <Circle cx={40} cy={50} r={4.5} fill={colors.text} />
      <Circle cx={60} cy={50} r={4.5} fill={colors.text} />
      <Circle cx={41.5} cy={48.5} r={1.5} fill={colors.white} />
      <Circle cx={61.5} cy={48.5} r={1.5} fill={colors.white} />
      <Path d="M44 60 Q50 65 56 60" stroke={colors.text} strokeWidth={2.6} fill="none" strokeLinecap="round" />
      {/* pieds */}
      <Ellipse cx={38} cy={84} rx={8} ry={5} fill="#9166E0" />
      <Ellipse cx={62} cy={84} rx={8} ry={5} fill="#9166E0" />
    </Svg>
  );
}
