export const colors = {
  primary: '#00B6ED',
  primaryDark: '#0095C4',
  deepBlue: '#004D99',
  energy: '#FFC629',
  energyDark: '#E0A800',
  adventure: '#FF4D4D',
  adventureDark: '#E03A3A',
  nature: '#4CAF50',
  natureDark: '#3D8B40',
  sky: '#E6F7FF',
  cream: '#FFF9E6',
  lilac: '#B388FF',
  orange: '#FF9800',
  gray: '#6B7280',
  text: '#17365D',
  white: '#FFFFFF',
  locked: '#C9D3DE',
  lockedSurface: '#E9EEF4',
  overlay: 'rgba(23, 54, 93, 0.45)',
} as const;

export type Palette = typeof colors;

export const fonts = {
  headingBold: 'Fredoka_700Bold',
  heading: 'Fredoka_600SemiBold',
  headingMedium: 'Fredoka_500Medium',
  body: 'Nunito_600SemiBold',
  bodyBold: 'Nunito_700Bold',
  bodyExtraBold: 'Nunito_800ExtraBold',
} as const;

export const spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
} as const;

export const radius = {
  sm: 12,
  md: 18,
  lg: 24,
  xl: 28,
  pill: 999,
} as const;

export const shadows = {
  card: {
    shadowColor: colors.text,
    shadowOffset: { width: 0, height: 3 },
    shadowOpacity: 0.1,
    shadowRadius: 8,
    elevation: 4,
  },
  button: {
    shadowColor: colors.text,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.18,
    shadowRadius: 6,
    elevation: 5,
  },
  pop: {
    shadowColor: colors.text,
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.2,
    shadowRadius: 12,
    elevation: 8,
  },
} as const;

export const typography = {
  heroTitle: { fontFamily: fonts.headingBold, fontSize: 44, lineHeight: 52 },
  title: { fontFamily: fonts.headingBold, fontSize: 30, lineHeight: 38 },
  heading: { fontFamily: fonts.heading, fontSize: 22, lineHeight: 30 },
  button: { fontFamily: fonts.heading, fontSize: 20, lineHeight: 26 },
  body: { fontFamily: fonts.body, fontSize: 17, lineHeight: 24 },
  bodyBold: { fontFamily: fonts.bodyExtraBold, fontSize: 17, lineHeight: 24 },
  small: { fontFamily: fonts.body, fontSize: 14, lineHeight: 20 },
} as const;

export const touchTarget = {
  min: 48,
  button: 60,
  node: 56,
} as const;

export const theme = { colors, fonts, spacing, radius, shadows, typography, touchTarget };

export type Theme = typeof theme;
