import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import type { NavigationParamList } from '../types';
import { HomeScreen } from '../screens/HomeScreen';
import { NewsScreen } from '../screens/NewsScreen';
import { CategoryScreen } from '../screens/CategoryScreen';

const Stack = createNativeStackNavigator<NavigationParamList>();

export const AppNavigator = () => {
  return (
    <NavigationContainer>
      <Stack.Navigator
        initialRouteName="Home"
        screenOptions={{
          headerStyle: {
            backgroundColor: '#6200ee',
          },
          headerTintColor: '#fff',
          headerTitleStyle: {
            fontWeight: 'bold',
          },
        }}
      >
        <Stack.Screen
          name="Home"
          component={HomeScreen}
          options={{ title: 'Türkiye Haberleri' }}
        />
        <Stack.Screen
          name="News"
          component={NewsScreen}
          options={{ title: 'Haber Detayı' }}
        />
        <Stack.Screen
          name="Category"
          component={CategoryScreen}
          options={{ title: 'Kategori Haberleri' }}
        />
      </Stack.Navigator>
    </NavigationContainer>
  );
};

