import React from 'react';
import Svg, { Circle, Ellipse, Path, Rect } from 'react-native-svg';
import { colors } from '../../theme';

export function Cloud({ size = 90, color = colors.white }: { size?: number; color?: string }) {
  const s = size / 100;
  return (
    <Svg width={size} height={size * 0.62} viewBox="0 0 100 62">
      <Ellipse cx={30 * s + 8} cy={40} rx={22} ry={14} fill={color} />
      <Ellipse cx={52} cy={32} rx={24} ry={18} fill={color} />
      <Ellipse cx={74} cy={42} rx={20} ry={13} fill={color} />
      <Rect x={18} y={40} width={64} height={14} rx={7} fill={color} />
    </Svg>
  );
}

export function Sun({ size = 70 }: { size?: number }) {
  const rays: React.ReactNode[] = [];
  for (let i = 0; i < 8; i++) {
    const angle = (Math.PI * 2 * i) / 8;
    const x1 = 50 + Math.cos(angle) * 34;
    const y1 = 50 + Math.sin(angle) * 34;
    const x2 = 50 + Math.cos(angle) * 44;
    const y2 = 50 + Math.sin(angle) * 44;
    rays.push(<Path key={i} d={`M${x1} ${y1} L${x2} ${y2}`} stroke={colors.energy} strokeWidth={6} strokeLinecap="round" />);
  }
  return (
    <Svg width={size} height={size} viewBox="0 0 100 100">
      {rays}
      <Circle cx={50} cy={50} r={26} fill={colors.energy} />
      <Circle cx={42} cy={44} r={7} fill="#FFE08A" opacity={0.9} />
    </Svg>
  );
}

export function Flower({ size = 34, petal = colors.adventure, center = colors.energy }: { size?: number; petal?: string; center?: string }) {
  const petals: React.ReactNode[] = [];
  for (let i = 0; i < 5; i++) {
    const angle = (Math.PI * 2 * i) / 5 - Math.PI / 2;
    petals.push(<Circle key={i} cx={20 + Math.cos(angle) * 9} cy={18 + Math.sin(angle) * 9} r={7} fill={petal} />);
  }
  return (
    <Svg width={size} height={size} viewBox="0 0 40 44">
      <Path d="M20 20 V40" stroke={colors.natureDark} strokeWidth={4} strokeLinecap="round" />
      <Path d="M20 30 Q12 28 9 22 Q17 23 20 30z" fill={colors.nature} />
      {petals}
      <Circle cx={20} cy={18} r={6.5} fill={center} />
    </Svg>
  );
}

export function Tree({ size = 80 }: { size?: number }) {
  return (
    <Svg width={size} height={size * 1.15} viewBox="0 0 80 92">
      <Rect x={34} y={52} width={12} height={34} rx={6} fill="#8D5A2B" />
      <Circle cx={40} cy={36} r={26} fill={colors.nature} />
      <Circle cx={24} cy={46} r={17} fill={colors.nature} />
      <Circle cx={57} cy={47} r={16} fill={colors.nature} />
      <Circle cx={32} cy={28} r={8} fill="#66BB6A" opacity={0.8} />
    </Svg>
  );
}

export function Fence({ width = 120, color = '#B07A45' }: { width?: number; color?: string }) {
  const posts = [0, 30, 60, 90].map((x) => x + 8);
  return (
    <Svg width={width} height={34} viewBox="0 0 120 34">
      <Rect x={4} y={12} width={112} height={6} rx={3} fill={color} />
      <Rect x={4} y={22} width={112} height={6} rx={3} fill={color} />
      {posts.map((x) => (
        <Path key={x} d={`M${x} 34 V6 l5 -5 5 5 V34z`} fill={color} />
      ))}
    </Svg>
  );
}

export function Rock({ size = 40, color = '#9AA7B4' }: { size?: number; color?: string }) {
  return (
    <Svg width={size} height={size * 0.7} viewBox="0 0 40 28">
      <Path d="M4 24 Q2 12 14 8 Q24 2 34 10 Q40 16 36 24z" fill={color} />
      <Path d="M10 20 Q10 13 18 11" stroke="#7C8894" strokeWidth={3} fill="none" strokeLinecap="round" />
    </Svg>
  );
}

export function Platform({ width = 120, color = colors.orange }: { width?: number; color?: string }) {
  return (
    <Svg width={width} height={26} viewBox="0 0 120 26">
      <Rect x={2} y={4} width={116} height={14} rx={7} fill={color} />
      <Rect x={10} y={18} width={100} height={6} rx={3} fill={colors.text} opacity={0.18} />
      <Rect x={8} y={6} width={104} height={5} rx={2.5} fill={colors.white} opacity={0.35} />
    </Svg>
  );
}
