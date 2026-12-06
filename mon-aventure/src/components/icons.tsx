import React from 'react';
import Svg, { Circle, Ellipse, Path, Polygon, Rect, Line } from 'react-native-svg';
import { colors } from '../theme';

export type IconName =
  | 'star'
  | 'trophy'
  | 'chest'
  | 'gift'
  | 'home'
  | 'settings'
  | 'calendar'
  | 'heart'
  | 'bolt'
  | 'gem'
  | 'crown'
  | 'back'
  | 'help'
  | 'lock'
  | 'check'
  | 'music'
  | 'musicOff'
  | 'sound'
  | 'soundOff'
  | 'play'
  | 'map'
  | 'medal'
  | 'edit'
  | 'reset'
  | 'shield'
  | 'sparkle';

interface IconProps {
  name: IconName;
  size?: number;
  color?: string;
}

const paths: Record<IconName, React.ReactNode> = {
  star: (
    <Path
      d="M12 2.5l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 17.4l-5.9 3.1 1.2-6.5L2.5 9.4l6.6-.9z"
      fill="currentColor"
    />
  ),
  trophy: (
    <>
      <Path
        d="M7 3h10v2h3v3c0 2.5-2 4.5-4.4 4.9A5.5 5.5 0 0 1 13 16.9V19h3v2H8v-2h3v-2.1a5.5 5.5 0 0 1-2.6-3.9C6 12.5 4 10.5 4 8V5h3V3zm-1 4v1c0 1.2.8 2.3 2 2.7V7H6zm12 0h-2v3.7c1.2-.4 2-1.5 2-2.7V7z"
        fill="currentColor"
      />
    </>
  ),
  chest: (
    <>
      <Rect x="3" y="9" width="18" height="11" rx="2.5" fill="currentColor" />
      <Path d="M3 11.5V9a4 4 0 0 1 4-4h10a4 4 0 0 1 4 4v2.5" fill="none" stroke="currentColor" strokeWidth="2.4" />
      <Rect x="10.4" y="12" width="3.2" height="5" rx="1.4" fill="#FFF9E6" opacity={0.9} />
    </>
  ),
  gift: (
    <>
      <Rect x="4" y="10" width="16" height="10" rx="2" fill="currentColor" />
      <Rect x="3" y="6.5" width="18" height="4.5" rx="1.6" fill="currentColor" opacity={0.85} />
      <Rect x="10.7" y="6.5" width="2.6" height="13.5" fill="#FFF9E6" opacity={0.85} />
      <Path
        d="M12 6.5C10 6.5 7.5 6 7.5 4.2 7.5 2.9 8.6 2 9.8 2c1.9 0 2.2 2.6 2.2 4.5zm0 0c2 0 4.5-.5 4.5-2.3C16.5 2.9 15.4 2 14.2 2c-1.9 0-2.2 2.6-2.2 4.5z"
        fill="currentColor"
      />
    </>
  ),
  home: (
    <Path
      d="M12 3.2 3.5 10v9a1.5 1.5 0 0 0 1.5 1.5h4.5v-6h5v6H19a1.5 1.5 0 0 0 1.5-1.5v-9L12 3.2z"
      fill="currentColor"
    />
  ),
  settings: (
    <>
      <Path
        d="M12 8.5A3.5 3.5 0 1 0 12 15.5 3.5 3.5 0 0 0 12 8.5zm9 3.5c0-.6-.1-1.2-.2-1.7l2-1.6-2-3.4-2.4 1a8.9 8.9 0 0 0-3-1.7L13 2.6h-4l-.4 2.6a8.9 8.9 0 0 0-3 1.7l-2.4-1-2 3.4 2 1.6a8.6 8.6 0 0 0 0 3.4l-2 1.6 2 3.4 2.4-1a8.9 8.9 0 0 0 3 1.7l.4 2.6h4l.4-2.6a8.9 8.9 0 0 0 3-1.7l2.4 1 2-3.4-2-1.6c.1-.5.2-1.1.2-1.7z"
        fill="currentColor"
      />
    </>
  ),
  calendar: (
    <>
      <Rect x="3.5" y="5" width="17" height="15.5" rx="2.5" fill="currentColor" />
      <Rect x="3.5" y="5" width="17" height="4.5" rx="2.2" fill="#000" opacity={0.18} />
      <Rect x="7" y="2.8" width="2.4" height="4.4" rx="1.2" fill="currentColor" />
      <Rect x="14.6" y="2.8" width="2.4" height="4.4" rx="1.2" fill="currentColor" />
      <Circle cx="8.5" cy="14" r="1.4" fill="#FFF9E6" />
      <Circle cx="12" cy="14" r="1.4" fill="#FFF9E6" />
      <Circle cx="15.5" cy="14" r="1.4" fill="#FFF9E6" />
    </>
  ),
  heart: (
    <Path
      d="M12 20.5S3.5 15.4 3.5 9.6A4.6 4.6 0 0 1 8.1 5c1.6 0 3 .8 3.9 2.1A4.7 4.7 0 0 1 15.9 5a4.6 4.6 0 0 1 4.6 4.6c0 5.8-8.5 10.9-8.5 10.9z"
      fill="currentColor"
    />
  ),
  bolt: (
    <Path d="M13.2 2 4.5 13.5h5.2L10 22l8.7-11.5h-5.2L13.2 2z" fill="currentColor" />
  ),
  gem: (
    <>
      <Path d="M7 3h10l4 5-9 13L3 8l4-5z" fill="currentColor" />
      <Path d="M3 8h18M12 21 8.5 8 12 3l3.5 5L12 21z" fill="none" stroke="#FFF9E6" strokeWidth={1.2} opacity={0.7} />
    </>
  ),
  crown: (
    <Path
      d="M3.5 8.5 7 12l5-7 5 7 3.5-3.5-1.6 10H5.1L3.5 8.5zM5.5 20h13v1.8h-13V20z"
      fill="currentColor"
    />
  ),
  back: (
    <Path
      d="M15.5 4.5 8 12l7.5 7.5-2.1 2.1L3.8 12l9.6-9.6 2.1 2.1z"
      fill="currentColor"
    />
  ),
  help: (
    <>
      <Circle cx="12" cy="12" r="9.5" fill="currentColor" />
      <Path
        d="M9.6 9.2a2.5 2.5 0 1 1 3.4 2.4c-.8.3-1 .9-1 1.9v.5"
        fill="none"
        stroke="#FFF9E6"
        strokeWidth="2"
        strokeLinecap="round"
      />
      <Circle cx="12" cy="17.2" r="1.3" fill="#FFF9E6" />
    </>
  ),
  lock: (
    <>
      <Rect x="5" y="10.5" width="14" height="9.5" rx="2.5" fill="currentColor" />
      <Path
        d="M8 10.5V8a4 4 0 0 1 8 0v2.5"
        fill="none"
        stroke="currentColor"
        strokeWidth="2.4"
      />
      <Circle cx="12" cy="15.2" r="1.6" fill="#FFF9E6" />
    </>
  ),
  check: (
    <Path
      d="M9.6 16.2 5.4 12l-1.9 1.9 6.1 6.1L20.5 9.1 18.6 7.2z"
      fill="currentColor"
    />
  ),
  music: (
    <>
      <Path d="M9 18.5A3 3 0 1 1 6 15.5c.7 0 1.4.2 2 .7V5l11-2.5V16a3 3 0 1 1-3-3c.7 0 1.4.2 2 .7V6.3L9 8.2v10.3z" fill="currentColor" />
    </>
  ),
  musicOff: (
    <>
      <Path d="M9 18.5A3 3 0 1 1 6 15.5c.7 0 1.4.2 2 .7V5l11-2.5V16a3 3 0 1 1-3-3c.7 0 1.4.2 2 .7V6.3L9 8.2v10.3z" fill="currentColor" />
      <Line x1="4" y1="4" x2="20" y2="20" stroke={colors.adventure} strokeWidth="2.6" strokeLinecap="round" />
    </>
  ),
  sound: (
    <>
      <Path d="M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4z" fill="currentColor" />
      <Path d="M15 9a4.2 4.2 0 0 1 0 6M17.5 6.8a7.5 7.5 0 0 1 0 10.4" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" />
    </>
  ),
  soundOff: (
    <>
      <Path d="M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4z" fill="currentColor" />
      <Line x1="15" y1="9" x2="21" y2="15" stroke={colors.adventure} strokeWidth="2.4" strokeLinecap="round" />
      <Line x1="21" y1="9" x2="15" y2="15" stroke={colors.adventure} strokeWidth="2.4" strokeLinecap="round" />
    </>
  ),
  play: <Polygon points="8,5 19,12 8,19" fill="currentColor" />,
  map: (
    <>
      <Path
        d="M9 4 3.5 6v14L9 18l6 2 5.5-2V4L15 6 9 4z"
        fill="currentColor"
      />
      <Path d="M9 4v14M15 6v14" stroke="#FFF9E6" strokeWidth={1.6} opacity={0.7} />
    </>
  ),
  medal: (
    <>
      <Path d="M8.5 2.5 12 8l3.5-5.5L19 3l-2.5 7h-9L5 3l3.5-.5z" fill="currentColor" opacity={0.85} />
      <Circle cx="12" cy="15" r="6" fill="currentColor" />
      <Path d="M12 11.8l1 2 2.2.3-1.6 1.6.4 2.2-2-1-2 1 .4-2.2-1.6-1.6 2.2-.3 1-2z" fill="#FFF9E6" />
    </>
  ),
  edit: (
    <Path
      d="M4 20h4.5L20 8.5a2.1 2.1 0 0 0-3-3L5.5 17 4 20zm3-1.2L17.3 8.5l-1.8-1.8L5.2 17 7 18.8z"
      fill="currentColor"
    />
  ),
  reset: (
    <>
      <Path
        d="M12 5a7 7 0 1 1-6.3 4"
        fill="none"
        stroke="currentColor"
        strokeWidth="2.4"
        strokeLinecap="round"
      />
      <Polygon points="3.5,4 3.8,9.6 9.2,8.4" fill="currentColor" />
    </>
  ),
  shield: (
    <>
      <Path d="M12 2.5 20 5.5v6c0 5-3.4 8.4-8 10-4.6-1.6-8-5-8-10v-6l8-3z" fill="currentColor" />
      <Path d="M8.7 12l2.2 2.2 4.4-4.4" fill="none" stroke="#FFF9E6" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
    </>
  ),
  sparkle: (
    <>
      <Path d="M12 2l1.8 6.2L20 10l-6.2 1.8L12 18l-1.8-6.2L4 10l6.2-1.8L12 2z" fill="currentColor" />
      <Path d="M19 15l.9 3.1L23 19l-3.1.9L19 23l-.9-3.1L15 19l3.1-.9L19 15z" fill="currentColor" opacity={0.7} />
    </>
  ),
};

export function Icon({ name, size = 24, color = colors.text }: IconProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" accessibilityRole="image" accessibilityLabel={name}>
      <g style={{ color }}>{paths[name]}</g>
    </Svg>
  );
}

export function StarIcon({ size = 20, filled = true, color }: { size?: number; filled?: boolean; color?: string }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" accessibilityRole="image" accessibilityLabel={filled ? 'étoile gagnée' : 'étoile manquante'}>
      <Path
        d="M12 2.5l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 17.4l-5.9 3.1 1.2-6.5L2.5 9.4l6.6-.9z"
        fill={filled ? color ?? colors.energy : 'none'}
        stroke={filled ? color ?? colors.energy : colors.locked}
        strokeWidth={1.6}
        strokeLinejoin="round"
      />
    </Svg>
  );
}

export function DecorEllipse({ cx, cy, rx, ry, fill }: { cx: number; cy: number; rx: number; ry: number; fill: string }) {
  return <Ellipse cx={cx} cy={cy} rx={rx} ry={ry} fill={fill} />;
}
