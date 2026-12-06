import React from 'react';
import Svg, { Circle, Path, Rect } from 'react-native-svg';
import { colors } from '../../theme';

const VARIANTS: Record<string, { hat: string; hatBand: string; hair: string; shirt: string }> = {
  nova: { hat: colors.orange, hatBand: colors.adventure, hair: '#6B4A2F', shirt: colors.primary },
  pimo: { hat: colors.nature, hatBand: colors.energy, hair: '#2F2A26', shirt: colors.lilac },
  lila: { hat: colors.lilac, hatBand: colors.white, hair: '#A85B2A', shirt: colors.adventure },
  rouki: { hat: colors.energy, hatBand: colors.deepBlue, hair: '#E0B36A', shirt: colors.nature },
};

export function Avatar({ avatarId, size = 96 }: { avatarId: string; size?: number }) {
  const v = VARIANTS[avatarId] ?? VARIANTS.nova;
  return (
    <Svg width={size} height={size} viewBox="0 0 100 100" accessibilityRole="image" accessibilityLabel={`Avatar ${avatarId}`}>
      <Circle cx={50} cy={50} r={48} fill={colors.sky} />
      {/* épaules */}
      <Path d="M18 100 Q20 74 50 74 Q80 74 82 100z" fill={v.shirt} />
      {/* tête */}
      <Circle cx={50} cy={46} r={26} fill="#FFD9B3" stroke="#E8B083" strokeWidth={2.5} />
      {/* cheveux */}
      <Path d={`M24 46 Q24 20 50 20 Q76 20 76 46 Q68 32 50 33 Q32 32 24 46z`} fill={v.hair} />
      {/* chapeau */}
      <Path d={`M22 40 Q22 12 50 12 Q78 12 78 40 Q64 30 50 32 Q36 30 22 40z`} fill={v.hat} />
      <Rect x={20} y={34} width={60} height={8} rx={4} fill={v.hatBand} />
      <Circle cx={50} cy={10} r={5} fill={v.hatBand} />
      {/* visage */}
      <Circle cx={41} cy={50} r={3.4} fill={colors.text} />
      <Circle cx={59} cy={50} r={3.4} fill={colors.text} />
      <Circle cx={42.2} cy={48.8} r={1.1} fill={colors.white} />
      <Circle cx={60.2} cy={48.8} r={1.1} fill={colors.white} />
      <Path d="M42 59 Q50 65 58 59" stroke={colors.text} strokeWidth={2.6} fill="none" strokeLinecap="round" />
      <Circle cx={35} cy={57} r={3.4} fill={colors.adventure} opacity={0.35} />
      <Circle cx={65} cy={57} r={3.4} fill={colors.adventure} opacity={0.35} />
    </Svg>
  );
}
