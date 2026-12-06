import React from 'react';
import { StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { BottomTabBarProps } from '@react-navigation/bottom-tabs';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, fonts, shadows, touchTarget } from '../theme';
import { Icon, IconName } from './icons';

const TABS: { name: string; label: string; icon: IconName }[] = [
  { name: 'Accueil', label: 'Accueil', icon: 'home' },
  { name: 'Mondes', label: 'Mondes', icon: 'map' },
  { name: 'Recompenses', label: 'Récompenses', icon: 'trophy' },
  { name: 'Profil', label: 'Profil', icon: 'star' },
];

export function BottomTabBar({ state, descriptors, navigation }: BottomTabBarProps) {
  const insets = useSafeAreaInsets();

  return (
    <View style={[styles.bar, { paddingBottom: Math.max(insets.bottom, 8) }, shadows.pop]}>
      {state.routes.map((route, index) => {
        const tab = TABS.find((t) => t.name === route.name);
        if (!tab) return null;
        const focused = state.index === index;
        const onPress = () => {
          const event = navigation.emit({
            type: 'tabPress',
            target: route.key,
            canPreventDefault: true,
          });
          if (!focused && !event.defaultPrevented) {
            navigation.navigate(route.name);
          }
        };
        return (
          <TouchableOpacity
            key={route.key}
            onPress={onPress}
            accessibilityRole="button"
            accessibilityState={focused ? { selected: true } : {}}
            accessibilityLabel={tab.label}
            style={styles.tab}
            hitSlop={8}
          >
            <View style={[styles.iconWrap, focused && styles.iconWrapActive]}>
              <Icon name={tab.icon} size={26} color={focused ? colors.deepBlue : colors.gray} />
            </View>
            <Text style={[styles.label, focused && styles.labelActive]} numberOfLines={1}>
              {tab.label}
            </Text>
            {focused && <View style={styles.dot} />}
          </TouchableOpacity>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    backgroundColor: colors.white,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    paddingTop: 8,
    paddingHorizontal: 4,
  },
  tab: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 2,
    minHeight: touchTarget.min + 8,
    paddingVertical: 2,
  },
  iconWrap: {
    width: 52,
    height: 34,
    borderRadius: 17,
    alignItems: 'center',
    justifyContent: 'center',
  },
  iconWrapActive: {
    backgroundColor: colors.sky,
  },
  label: {
    fontFamily: fonts.body,
    fontSize: 12.5,
    color: colors.gray,
  },
  labelActive: {
    fontFamily: fonts.bodyExtraBold,
    color: colors.deepBlue,
  },
  dot: {
    width: 6,
    height: 6,
    borderRadius: 3,
    backgroundColor: colors.energy,
    marginTop: 1,
  },
});
