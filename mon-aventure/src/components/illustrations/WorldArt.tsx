import React from 'react';
import { View } from 'react-native';
import Svg, { Circle, Defs, Ellipse, LinearGradient, Path, Rect, Stop } from 'react-native-svg';
import { colors } from '../../theme';
import { WorldArtKind } from '../../data/demo';

/**
 * Trois illustrations de mondes entièrement originales.
 */
export function WorldArt({ kind, width = 360, height = 150 }: { kind: WorldArtKind; width?: number; height?: number }) {
  return (
    <View style={{ width: '100%', aspectRatio: width / height, borderRadius: 20, overflow: 'hidden' }}>
      <Svg width="100%" height="100%" viewBox={`0 0 ${width} ${height}`} preserveAspectRatio="xMidYMid slice">
        {kind === 'prairie' && <Prairie width={width} height={height} />}
        {kind === 'canyon' && <Canyon width={width} height={height} />}
        {kind === 'lagon' && <Lagon width={width} height={height} />}
      </Svg>
    </View>
  );
}

function Prairie({ width, height }: { width: number; height: number }) {
  return (
    <>
      <Defs>
        <LinearGradient id="prairieSky" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0%" stopColor="#BDEFFF" />
          <Stop offset="100%" stopColor={colors.sky} />
        </LinearGradient>
      </Defs>
      <Rect width={width} height={height} fill="url(#prairieSky)" />
      <Circle cx={width - 44} cy={30} r={16} fill={colors.energy} />
      <Ellipse cx={50} cy={26} rx={22} ry={10} fill={colors.white} />
      <Ellipse cx={70} cy={20} rx={18} ry={12} fill={colors.white} />
      <Ellipse cx={150} cy={34} rx={18} ry={9} fill={colors.white} opacity={0.9} />
      {/* arc-en-ciel doux */}
      <Path d={`M${width - 120} 60 A60 60 0 0 1 ${width + 20} 90`} stroke={colors.adventure} strokeWidth={7} fill="none" opacity={0.5} />
      <Path d={`M${width - 108} 60 A48 48 0 0 1 ${width + 8} 90`} stroke={colors.energy} strokeWidth={7} fill="none" opacity={0.5} />
      <Path d={`M${width - 96} 60 A36 36 0 0 1 ${width - 4} 90`} stroke={colors.primary} strokeWidth={7} fill="none" opacity={0.5} />
      <Ellipse cx={width * 0.25} cy={height + 40} rx={160} ry={80} fill={colors.nature} />
      <Ellipse cx={width * 0.8} cy={height + 50} rx={180} ry={90} fill="#5FB85E" />
      {/* petits nuages flottants (thème) */}
      <Ellipse cx={width * 0.45} cy={height - 26} rx={26} ry={12} fill={colors.white} />
      <Ellipse cx={width * 0.62} cy={height - 34} rx={20} ry={13} fill={colors.white} />
      <Path d={`M${width * 0.2} ${height} q10 -18 26 -22`} stroke={colors.cream} strokeWidth={10} fill="none" strokeLinecap="round" />
      {flower(width * 0.55, height - 18, colors.adventure)}
      {flower(width * 0.86, height - 14, colors.lilac)}
    </>
  );
}

function Canyon({ width, height }: { width: number; height: number }) {
  return (
    <>
      <Defs>
        <LinearGradient id="canyonSky" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0%" stopColor="#FFE9C9" />
          <Stop offset="100%" stopColor="#FFD9A0" />
        </LinearGradient>
      </Defs>
      <Rect width={width} height={height} fill="url(#canyonSky)" />
      <Circle cx={52} cy={34} r={17} fill={colors.energy} />
      <Ellipse cx={width - 70} cy={30} rx={20} ry={9} fill={colors.white} opacity={0.7} />
      {/* parois du canyon */}
      <Path d={`M0 ${height} L0 40 Q30 20 44 52 Q56 82 40 ${height} Z`} fill={colors.orange} />
      <Path d={`M0 ${height} L0 60 Q22 48 30 ${height} Z`} fill="#E07F00" />
      <Path d={`M${width} ${height} L${width} 30 Q${width - 40} 24 ${width - 52} 58 Q${width - 64} 92 ${width - 44} ${height} Z`} fill={colors.adventure} />
      <Path d={`M${width} ${height} L${width} 66 Q${width - 26} 56 ${width - 34} ${height} Z`} fill="#D63C3C" />
      {/* sol doré */}
      <Ellipse cx={width / 2} cy={height + 26} rx={width / 2 + 40} ry={46} fill={colors.energy} />
      <Path d={`M${width * 0.4} ${height - 8} q${width * 0.1} -10 ${width * 0.2} 0`} stroke={colors.energyDark} strokeWidth={5} fill="none" strokeLinecap="round" />
      {/* cactus */}
      <Rect x={width * 0.62} y={height - 52} width={10} height={40} rx={5} fill={colors.nature} />
      <Rect x={width * 0.62 - 12} y={height - 42} width={8} height={16} rx={4} fill={colors.nature} />
      <Rect x={width * 0.62 + 4} y={height - 48} width={8} height={14} rx={4} fill={colors.nature} />
      {/* rochers */}
      <Ellipse cx={width * 0.3} cy={height - 6} rx={16} ry={9} fill="#9AA7B4" />
      <Ellipse cx={width * 0.78} cy={height - 5} rx={13} ry={7} fill="#8B98A5" />
    </>
  );
}

function Lagon({ width, height }: { width: number; height: number }) {
  return (
    <>
      <Defs>
        <LinearGradient id="lagonSky" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0%" stopColor="#BDEFFF" />
          <Stop offset="100%" stopColor={colors.sky} />
        </LinearGradient>
        <LinearGradient id="lagonSea" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0%" stopColor="#4FD8E8" />
          <Stop offset="100%" stopColor={colors.primary} />
        </LinearGradient>
      </Defs>
      <Rect width={width} height={height * 0.45} fill="url(#lagonSky)" />
      <Rect y={height * 0.45} width={width} height={height * 0.55} fill="url(#lagonSea)" />
      <Circle cx={width - 50} cy={28} r={15} fill={colors.energy} />
      <Ellipse cx={60} cy={24} rx={20} ry={9} fill={colors.white} />
      <Ellipse cx={78} cy={19} rx={15} ry={10} fill={colors.white} />
      {/* île */}
      <Ellipse cx={width * 0.5} cy={height * 0.62} rx={58} ry={14} fill={colors.energy} />
      <Ellipse cx={width * 0.5} cy={height * 0.58} rx={52} ry={12} fill="#FFE08A" />
      {/* palmier */}
      <Path d={`M${width * 0.5} ${height * 0.58} Q${width * 0.5 + 6} ${height * 0.34} ${width * 0.5 + 2} ${height * 0.22}`} stroke="#8D5A2B" strokeWidth={7} fill="none" strokeLinecap="round" />
      <Path d={`M${width * 0.5 + 2} ${height * 0.22} q-22 -8 -34 6 M${width * 0.5 + 2} ${height * 0.22} q22 -10 36 2 M${width * 0.5 + 2} ${height * 0.22} q-4 -18 10 -26 M${width * 0.5 + 2} ${height * 0.22} q14 -14 26 -10`} stroke={colors.nature} strokeWidth={7} fill="none" strokeLinecap="round" />
      {/* vagues et éclats */}
      <Path d={`M20 ${height * 0.72} q10 -8 20 0 t20 0`} stroke={colors.white} strokeWidth={4} fill="none" strokeLinecap="round" opacity={0.8} />
      <Path d={`M${width - 90} ${height * 0.82} q10 -8 20 0 t20 0`} stroke={colors.white} strokeWidth={4} fill="none" strokeLinecap="round" opacity={0.8} />
      <Path d={`M${width * 0.2} ${height * 0.55} l2 5 5 1 -3.5 3 .8 5 -4.3 -2.4 -4.3 2.4 .8 -5 -3.5 -3 5 -1z`} fill={colors.white} opacity={0.9} />
      <Path d={`M${width * 0.78} ${height * 0.5} l1.6 4 4 .8 -2.8 2.4 .6 4 -3.4 -2 -3.4 2 .6 -4 -2.8 -2.4 4 -.8z`} fill={colors.white} opacity={0.9} />
    </>
  );
}

function flower(x: number, y: number, petal: string) {
  const petals = [0, 1, 2, 3, 4].map((i) => {
    const a = (Math.PI * 2 * i) / 5 - Math.PI / 2;
    return <Circle key={i} cx={x + Math.cos(a) * 6} cy={y - 7 + Math.sin(a) * 6} r={4.5} fill={petal} />;
  });
  return (
    <>
      <Path d={`M${x} ${y} V${y - 8}`} stroke={colors.natureDark} strokeWidth={2.6} strokeLinecap="round" />
      {petals}
      <Circle cx={x} cy={y - 7} r={4} fill={colors.energy} />
    </>
  );
}
