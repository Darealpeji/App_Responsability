import React from 'react';
import { View } from 'react-native';
import Svg, { Circle, Defs, Ellipse, LinearGradient, Path, Rect, Stop } from 'react-native-svg';
import { colors } from '../../theme';
import { Cloud, Flower, Sun, Tree } from './decor';

/**
 * Décor principal original : ciel, soleil, nuages, collines, chemin,
 * château original aux tours lilas et drapeaux énergie.
 */
export function MeadowScene({ width = 420, height = 250 }: { width?: number; height?: number }) {
  return (
    <View style={{ width: '100%', aspectRatio: width / height }}>
      <Svg width="100%" height="100%" viewBox={`0 0 ${width} ${height}`} preserveAspectRatio="xMidYMid slice">
        <Defs>
          <LinearGradient id="skyGrad" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0%" stopColor="#BDEFFF" />
            <Stop offset="100%" stopColor={colors.sky} />
          </LinearGradient>
          <LinearGradient id="hillGrad" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0%" stopColor="#7CC96F" />
            <Stop offset="100%" stopColor={colors.nature} />
          </LinearGradient>
        </Defs>
        <Rect x={0} y={0} width={width} height={height} fill="url(#skyGrad)" />
        {/* soleil */}
        <Circle cx={width - 60} cy={42} r={22} fill={colors.energy} />
        {Array.from({ length: 8 }).map((_, i) => {
          const a = (Math.PI * 2 * i) / 8;
          return (
            <Path
              key={i}
              d={`M${width - 60 + Math.cos(a) * 28} ${42 + Math.sin(a) * 28} L${width - 60 + Math.cos(a) * 36} ${42 + Math.sin(a) * 36}`}
              stroke={colors.energy}
              strokeWidth={4}
              strokeLinecap="round"
            />
          );
        })}
        {/* nuages */}
        <Ellipse cx={60} cy={38} rx={26} ry={13} fill={colors.white} />
        <Ellipse cx={84} cy={30} rx={22} ry={15} fill={colors.white} />
        <Ellipse cx={106} cy={40} rx={20} ry={11} fill={colors.white} />
        <Ellipse cx={230} cy={26} rx={22} ry={11} fill={colors.white} opacity={0.9} />
        <Ellipse cx={250} cy={20} rx={18} ry={12} fill={colors.white} opacity={0.9} />
        {/* collines */}
        <Ellipse cx={70} cy={height + 40} rx={180} ry={110} fill="url(#hillGrad)" />
        <Ellipse cx={width - 40} cy={height + 70} rx={220} ry={130} fill="#5FB85E" />
        <Ellipse cx={width / 2} cy={height + 90} rx={260} ry={120} fill="#54B356" />
        {/* chemin */}
        <Path
          d={`M${width / 2 - 26} ${height} Q${width / 2 - 60} ${height - 70} ${width / 2 - 10} ${height - 120} Q${width / 2 + 20} ${height - 150} ${width / 2 + 6} ${height - 168} L${width / 2 + 34} ${height - 168} Q${width / 2 + 60} ${height - 140} ${width / 2 + 30} ${height - 112} Q${width / 2 + 90} ${height - 60} ${width / 2 + 54} ${height} Z`}
          fill={colors.cream}
          opacity={0.95}
        />
        {/* château original */}
        <G_castle x={width / 2 - 52} y={height - 196} />
        {/* arbres et fleurs */}
        <TreeAt x={40} y={height - 96} scale={0.9} />
        <TreeAt x={width - 70} y={height - 88} scale={0.8} />
        <FlowerAt x={90} y={height - 30} petal={colors.adventure} />
        <FlowerAt x={width - 120} y={height - 40} petal={colors.lilac} />
        <FlowerAt x={width / 2 + 90} y={height - 24} petal={colors.orange} />
        <FlowerAt x={width / 2 - 110} y={height - 22} petal={colors.primary} />
      </Svg>
    </View>
  );
}

function G_castle({ x, y }: { x: number; y: number }) {
  return (
    <>
      {/* tours latérales */}
      <Rect x={x - 6} y={y + 34} width={22} height={52} rx={6} fill={colors.lilac} stroke="#9166E0" strokeWidth={2.5} />
      <Path d={`M${x - 10} ${y + 36} L${x + 5} ${y + 8} L${x + 20} ${y + 36} Z`} fill={colors.adventure} />
      <Rect x={x + 58} y={y + 34} width={22} height={52} rx={6} fill={colors.lilac} stroke="#9166E0" strokeWidth={2.5} />
      <Path d={`M${x + 54} ${y + 36} L${x + 69} ${y + 8} L${x + 84} ${y + 36} Z`} fill={colors.adventure} />
      {/* corps central */}
      <Rect x={x + 14} y={y + 52} width={48} height={34} rx={6} fill={colors.white} stroke={colors.locked} strokeWidth={2.5} />
      <Path d={`M${x + 8} ${y + 54} L${x + 38} ${y + 24} L${x + 68} ${y + 54} Z`} fill={colors.orange} stroke="#E07F00" strokeWidth={2.5} />
      {/* drapeaux */}
      <Path d={`M${x + 5} ${y + 8} V${y - 8}`} stroke={colors.text} strokeWidth={2.4} strokeLinecap="round" />
      <Path d={`M${x + 5} ${y - 8} l14 4 -14 4z`} fill={colors.energy} />
      <Path d={`M${x + 69} ${y + 8} V${y - 8}`} stroke={colors.text} strokeWidth={2.4} strokeLinecap="round" />
      <Path d={`M${x + 69} ${y - 8} l14 4 -14 4z`} fill={colors.energy} />
      {/* porte et fenêtres */}
      <Path d={`M${x + 32} ${y + 86} v-14 a6 6 0 0 1 12 0 v14z`} fill={colors.deepBlue} />
      <Circle cx={x + 22} cy={y + 64} r={5} fill={colors.sky} stroke={colors.primary} strokeWidth={2} />
      <Circle cx={x + 54} cy={y + 64} r={5} fill={colors.sky} stroke={colors.primary} strokeWidth={2} />
    </>
  );
}

function TreeAt({ x, y, scale = 1 }: { x: number; y: number; scale?: number }) {
  return (
    <>
      <Rect x={x - 5 * scale} y={y} width={10 * scale} height={26 * scale} rx={5 * scale} fill="#8D5A2B" transform={`translate(0 ${y * 0})`} />
      <Circle cx={x} cy={y - 8 * scale} r={20 * scale} fill={colors.nature} />
      <Circle cx={x - 14 * scale} cy={y + 2 * scale} r={13 * scale} fill={colors.nature} />
      <Circle cx={x + 14 * scale} cy={y + 3 * scale} r={12 * scale} fill={colors.nature} />
    </>
  );
}

function FlowerAt({ x, y, petal }: { x: number; y: number; petal: string }) {
  const petals = [0, 1, 2, 3, 4].map((i) => {
    const a = (Math.PI * 2 * i) / 5 - Math.PI / 2;
    return <Circle key={i} cx={x + Math.cos(a) * 7} cy={y - 8 + Math.sin(a) * 7} r={5.5} fill={petal} />;
  });
  return (
    <>
      <Path d={`M${x} ${y} V${y - 10}`} stroke={colors.natureDark} strokeWidth={3} strokeLinecap="round" />
      {petals}
      <Circle cx={x} cy={y - 8} r={5} fill={colors.energy} />
    </>
  );
}

export { Cloud, Flower, Sun, Tree };
