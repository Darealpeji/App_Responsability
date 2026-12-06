import React from 'react';
import Svg, { Circle, Ellipse, Path, Rect } from 'react-native-svg';
import { colors } from '../../theme';

/**
 * Aventurier enfant original : bonnet orange, veste bleue, sac à dos jaune.
 */
export function HeroCharacter({ size = 150 }: { size?: number }) {
  const s = size / 160;
  return (
    <Svg width={size} height={size * 1.15} viewBox="0 0 160 184" accessibilityRole="image" accessibilityLabel="Aventurier enfant">
      {/* ombre */}
      <Ellipse cx={80 * s + 0} cy={176} rx={46} ry={8} fill={colors.text} opacity={0.12} />
      {/* jambes et bottes */}
      <Rect x={62} y={128} width={14} height={34} rx={7} fill={colors.deepBlue} />
      <Rect x={84} y={128} width={14} height={34} rx={7} fill={colors.deepBlue} />
      <Rect x={56} y={156} width={24} height={14} rx={7} fill="#8D5A2B" />
      <Rect x={80} y={156} width={24} height={14} rx={7} fill="#8D5A2B" />
      {/* sac à dos */}
      <Rect x={34} y={84} width={26} height={42} rx={12} fill={colors.energy} stroke={colors.energyDark} strokeWidth={3} />
      <Rect x={40} y={96} width={14} height={12} rx={6} fill={colors.energyDark} />
      {/* corps / veste */}
      <Path d="M56 84 Q80 72 104 84 L108 132 Q80 142 52 132z" fill={colors.primary} stroke={colors.primaryDark} strokeWidth={3} />
      <Rect x={74} y={86} width={12} height={40} rx={6} fill={colors.white} opacity={0.85} />
      {/* bras levé */}
      <Path d="M104 88 Q122 76 128 58" stroke={colors.primary} strokeWidth={13} strokeLinecap="round" fill="none" />
      <Circle cx={130} cy={54} r={8} fill="#FFD9B3" />
      <Path d="M56 88 Q44 96 42 108" stroke={colors.primaryDark} strokeWidth={13} strokeLinecap="round" fill="none" />
      <Circle cx={41} cy={112} r={8} fill="#FFD9B3" />
      {/* tête */}
      <Circle cx={80} cy={48} r={30} fill="#FFD9B3" stroke="#E8B083" strokeWidth={3} />
      {/* bonnet */}
      <Path d="M50 44 Q50 14 80 14 Q110 14 110 44 Q96 34 80 36 Q64 34 50 44z" fill={colors.orange} />
      <Rect x={48} y={38} width={64} height={10} rx={5} fill={colors.adventure} />
      <Circle cx={80} cy={12} r={6} fill={colors.energy} />
      {/* visage */}
      <Circle cx={69} cy={52} r={4} fill={colors.text} />
      <Circle cx={91} cy={52} r={4} fill={colors.text} />
      <Circle cx={70.5} cy={50.5} r={1.3} fill={colors.white} />
      <Circle cx={92.5} cy={50.5} r={1.3} fill={colors.white} />
      <Path d="M70 62 Q80 70 90 62" stroke={colors.text} strokeWidth={3} fill="none" strokeLinecap="round" />
      <Circle cx={62} cy={60} r={4} fill={colors.adventure} opacity={0.35} />
      <Circle cx={98} cy={60} r={4} fill={colors.adventure} opacity={0.35} />
    </Svg>
  );
}
