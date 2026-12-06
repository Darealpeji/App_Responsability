import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { RootStackParamList, TabParamList } from './types';
import { BottomTabBar } from '../components/BottomTabBar';
import { AppHeader } from '../components/AppHeader';
import { colors, fonts } from '../theme';
import { HomeScreen } from '../screens/HomeScreen';
import { WorldsScreen } from '../screens/WorldsScreen';
import { LevelMapScreen } from '../screens/LevelMapScreen';
import { LevelPlayScreen } from '../screens/LevelPlayScreen';
import { RewardsScreen } from '../screens/RewardsScreen';
import { ProfileScreen } from '../screens/ProfileScreen';
import { SettingsScreen } from '../screens/SettingsScreen';
import { ParentalGateScreen } from '../screens/ParentalGateScreen';
import { AdultAreaScreen } from '../screens/AdultAreaScreen';

const Stack = createNativeStackNavigator<RootStackParamList>();
const Tab = createBottomTabNavigator<TabParamList>();

function MainTabs() {
  return (
    <Tab.Navigator
      initialRouteName="Accueil"
      tabBar={(props) => <BottomTabBar {...props} />}
      screenOptions={{ headerShown: false }}
    >
      <Tab.Screen name="Accueil" component={HomeScreen} />
      <Tab.Screen name="Mondes" component={WorldsScreen} />
      <Tab.Screen name="Recompenses" component={RewardsScreen} />
      <Tab.Screen name="Profil" component={ProfileScreen} />
    </Tab.Navigator>
  );
}

export function RootNavigator() {
  return (
    <NavigationContainer
      theme={{
        dark: false,
        colors: {
          primary: colors.primary,
          background: colors.sky,
          card: colors.white,
          text: colors.text,
          border: colors.locked,
          notification: colors.adventure,
        },
        fonts: {
          regular: { fontFamily: fonts.body, fontWeight: '600' as const },
          medium: { fontFamily: fonts.bodyBold, fontWeight: '700' as const },
          bold: { fontFamily: fonts.headingBold, fontWeight: '700' as const },
          heavy: { fontFamily: fonts.headingBold, fontWeight: '700' as const },
        },
      }}
    >
      <Stack.Navigator
        screenOptions={{
          headerShown: true,
          headerStyle: { backgroundColor: colors.sky },
        }}
      >
        <Stack.Screen
          name="MainTabs"
          component={MainTabs}
          options={{ headerShown: false }}
        />
        <Stack.Screen
          name="WorldLevels"
          component={LevelMapScreen}
          options={({ navigation, route }) => ({
            header: () => (
              <AppHeader
                title={route.params.worldId === 'prairie-des-nuages' ? 'Prairie des nuages' : route.params.worldId === 'canyon-dore' ? 'Canyon doré' : 'Lagon magique'}
                onBack={() => navigation.goBack()}
              />
            ),
          })}
        />
        <Stack.Screen
          name="LevelPlay"
          component={LevelPlayScreen}
          options={({ navigation }) => ({
            header: () => <AppHeader title="Niveau" onBack={() => navigation.goBack()} />,
          })}
        />
        <Stack.Screen
          name="Settings"
          component={SettingsScreen}
          options={({ navigation }) => ({
            header: () => <AppHeader title="Paramètres" onBack={() => navigation.goBack()} />,
          })}
        />
        <Stack.Screen
          name="ParentalGate"
          component={ParentalGateScreen}
          options={({ navigation }) => ({
            header: () => <AppHeader title="Espace adulte" onBack={() => navigation.goBack()} />,
          })}
        />
        <Stack.Screen
          name="AdultArea"
          component={AdultAreaScreen}
          options={({ navigation }) => ({
            header: () => <AppHeader title="Espace adulte" onBack={() => navigation.goBack()} />,
          })}
        />
      </Stack.Navigator>
    </NavigationContainer>
  );
}
