import React, { useEffect, useState, useCallback } from 'react';
import {
  View,
  Text,
  FlatList,
  Image,
  StyleSheet,
  ActivityIndicator,
  RefreshControl,
  TouchableOpacity,
  Alert,
  Platform,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import * as Notifications from 'expo-notifications';
import type { NavigationParamList, Haber, Kategori } from '../types';
import { haberService } from '../services/api';
import { resimAdresi } from '../config/api';

type HomeScreenNavigationProp = NativeStackNavigationProp<
  NavigationParamList,
  'Home'
>;

interface Props {
  navigation: HomeScreenNavigationProp;
}

Notifications.setNotificationHandler({
  handleNotification: async () => ({
    shouldShowBanner: true,
    shouldShowList: true,
    shouldPlaySound: true,
    shouldSetBadge: false,
  }),
});

// Android 13'ten beri bildirim için kanal ve kullanıcı izni gerekir.
const bildirimIzniIste = async () => {
  try {
    if (Platform.OS === 'android') {
      await Notifications.setNotificationChannelAsync('haberler', {
        name: 'Haberler',
        importance: Notifications.AndroidImportance.DEFAULT,
      });
    }
    await Notifications.requestPermissionsAsync();
  } catch (error) {
    console.error('Bildirim izni alınamadı:', error);
  }
};

export const HomeScreen: React.FC<Props> = ({ navigation }) => {
  const [haberler, setHaberler] = useState<Haber[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);

  const loadHaberler = useCallback(async () => {
    try {
      const data = await haberService.getHaberler();
      setHaberler(data);
    } catch (error) {
      Alert.alert('Hata', 'Haberler yüklenirken bir hata oluştu');
      console.error(error);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    loadHaberler();
    bildirimIzniIste();

    // Bildirim kontrolü için interval
    const notificationInterval = setInterval(async () => {
      const hasNotification = await haberService.checkNotification();
      if (hasNotification) {
        await Notifications.scheduleNotificationAsync({
          content: {
            title: 'Yeni Haber',
            body: 'Yeni bir haber eklendi!',
            sound: true,
          },
          trigger: Platform.OS === 'android' ? { channelId: 'haberler' } : null,
        });
      }
    }, 3000); // 3 saniyede bir kontrol et

    return () => {
      clearInterval(notificationInterval);
    };
  }, [loadHaberler]);

  const handleRefresh = useCallback(() => {
    setRefreshing(true);
    loadHaberler();
  }, [loadHaberler]);

  const handleHaberPress = useCallback(
    (haber: Haber) => {
      navigation.navigate('News', { haber });
    },
    [navigation]
  );

  const handleCategoryPress = useCallback(
    (kategori: Kategori) => {
      navigation.navigate('Category', { kategori });
    },
    [navigation]
  );

  const renderHaberItem = useCallback(
    ({ item }: { item: Haber }) => (
      <TouchableOpacity
        style={styles.haberItem}
        onPress={() => handleHaberPress(item)}
        activeOpacity={0.7}
      >
        <View style={styles.haberContainer}>
          <Image source={{ uri: resimAdresi(item.Resim) }} style={styles.haberImage} />
          <View style={styles.haberContent}>
            <View style={styles.baslikContainer}>
              <Text style={styles.baslikText}>{item.Baslik}</Text>
            </View>
            <View style={styles.icerikContainer}>
              <Text style={styles.icerikText} numberOfLines={3}>
                {item.Icerik}
              </Text>
            </View>
          </View>
        </View>
      </TouchableOpacity>
    ),
    [handleHaberPress]
  );

  const renderSeparator = () => <View style={styles.separator} />;

  if (loading) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.loader}>
          <ActivityIndicator size="large" color="#6200ee" />
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <View style={styles.header}>
        <TouchableOpacity
          style={styles.headerButton}
          onPress={() => handleCategoryPress('1')}
        >
          <Text style={styles.headerTitle}>Türkiye Haberleri</Text>
        </TouchableOpacity>
      </View>

      <View style={styles.categoryContainer}>
        <TouchableOpacity
          style={styles.categoryButton}
          onPress={() => handleCategoryPress('Gundem')}
        >
          <Text style={styles.categoryText}>Gündem</Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={styles.categoryButton}
          onPress={() => handleCategoryPress('Spor')}
        >
          <Text style={styles.categoryText}>Spor</Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={styles.categoryButton}
          onPress={() => handleCategoryPress('Egitim')}
        >
          <Text style={styles.categoryText}>Eğitim</Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={styles.categoryButton}
          onPress={() => handleCategoryPress('Ekonomi')}
        >
          <Text style={styles.categoryText}>Ekonomi</Text>
        </TouchableOpacity>
      </View>

      <FlatList
        data={haberler}
        keyExtractor={(item) => item.id.toString()}
        renderItem={renderHaberItem}
        ItemSeparatorComponent={renderSeparator}
        refreshControl={
          <RefreshControl
            refreshing={refreshing}
            onRefresh={handleRefresh}
            colors={['#6200ee']}
          />
        }
        contentContainerStyle={styles.listContent}
      />
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#fff',
  },
  loader: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  header: {
    padding: 16,
    backgroundColor: '#fff',
    borderBottomWidth: 1,
    borderBottomColor: '#e0e0e0',
  },
  headerButton: {
    alignItems: 'center',
  },
  headerTitle: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#d32f2f',
  },
  categoryContainer: {
    flexDirection: 'row',
    backgroundColor: '#fff',
    paddingVertical: 12,
    paddingHorizontal: 16,
    borderBottomWidth: 1,
    borderBottomColor: '#e0e0e0',
  },
  categoryButton: {
    flex: 1,
    alignItems: 'center',
    paddingVertical: 8,
  },
  categoryText: {
    fontSize: 14,
    color: '#333',
  },
  listContent: {
    padding: 8,
  },
  haberItem: {
    marginVertical: 4,
  },
  haberContainer: {
    flexDirection: 'row',
    backgroundColor: '#fff',
    borderRadius: 8,
    overflow: 'hidden',
    borderWidth: 1,
    borderColor: '#e0e0e0',
  },
  haberImage: {
    width: 100,
    height: 100,
    backgroundColor: '#f0f0f0',
  },
  haberContent: {
    flex: 1,
    padding: 8,
    justifyContent: 'space-between',
  },
  baslikContainer: {
    marginBottom: 4,
  },
  baslikText: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#1976d2',
  },
  icerikContainer: {
    flex: 1,
  },
  icerikText: {
    fontSize: 12,
    color: '#666',
    lineHeight: 16,
  },
  separator: {
    height: 1,
    backgroundColor: '#e0e0e0',
  },
});

