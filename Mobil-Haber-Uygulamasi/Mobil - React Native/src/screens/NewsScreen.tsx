import React, { useEffect, useState, useCallback } from 'react';
import {
  View,
  Text,
  ScrollView,
  Image,
  StyleSheet,
  TouchableOpacity,
  Alert,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { RouteProp } from '@react-navigation/native';
import type { NavigationParamList, Haber } from '../types';
import { haberService } from '../services/api';
import { resimAdresi } from '../config/api';
import AsyncStorage from '@react-native-async-storage/async-storage';

type NewsScreenNavigationProp = NativeStackNavigationProp<
  NavigationParamList,
  'News'
>;
type NewsScreenRouteProp = RouteProp<NavigationParamList, 'News'>;

interface Props {
  navigation: NewsScreenNavigationProp;
  route: NewsScreenRouteProp;
}

const STORAGE_KEY_PREFIX = 'haber_liked_';

export const NewsScreen: React.FC<Props> = ({ navigation, route }) => {
  const { haber: initialHaber } = route.params;
  const [haber, setHaber] = useState<Haber>(initialHaber);
  const [hasInteracted, setHasInteracted] = useState(false);
  const [viewIncremented, setViewIncremented] = useState(false);

  useEffect(() => {
    checkInteractionStatus();
    incrementView();
  }, []);

  const checkInteractionStatus = async () => {
    try {
      const storageKey = `${STORAGE_KEY_PREFIX}${haber.id}`;
      const value = await AsyncStorage.getItem(storageKey);
      if (value === 'true') {
        setHasInteracted(true);
      }
    } catch (error) {
      console.error('Storage okuma hatası:', error);
    }
  };

  const incrementView = useCallback(async () => {
    if (!viewIncremented) {
      setViewIncremented(true);
      await haberService.incrementView(haber.id);
      // Güncel görüntülenme sayısını güncelle
      setHaber((prev) => ({
        ...prev,
        Goruntulenme: prev.Goruntulenme + 1,
      }));
    }
  }, [haber.id, viewIncremented]);

  const handleLike = useCallback(async () => {
    if (hasInteracted) {
      return;
    }

    try {
      await haberService.incrementLike(haber.id);
      const storageKey = `${STORAGE_KEY_PREFIX}${haber.id}`;
      await AsyncStorage.setItem(storageKey, 'true');
      setHaber((prev) => ({
        ...prev,
        Begenme: prev.Begenme + 1,
        ButonKontrol: 1,
      }));
      setHasInteracted(true);
    } catch (error) {
      Alert.alert('Hata', 'Beğeni gönderilirken bir hata oluştu');
      console.error(error);
    }
  }, [haber.id, hasInteracted]);

  const handleDislike = useCallback(async () => {
    if (hasInteracted) {
      return;
    }

    try {
      await haberService.incrementDislike(haber.id);
      const storageKey = `${STORAGE_KEY_PREFIX}${haber.id}`;
      await AsyncStorage.setItem(storageKey, 'true');
      setHaber((prev) => ({
        ...prev,
        Begenmeme: prev.Begenmeme + 1,
        ButonKontrol: 1,
      }));
      setHasInteracted(true);
    } catch (error) {
      Alert.alert('Hata', 'Beğenmeme gönderilirken bir hata oluştu');
      console.error(error);
    }
  }, [haber.id, hasInteracted]);

  return (
    <SafeAreaView style={styles.container} edges={['bottom']}>
      <ScrollView
        style={styles.scrollView}
        contentContainerStyle={styles.contentContainer}
      >
        <Image source={{ uri: resimAdresi(haber.Resim) }} style={styles.image} />

        <View style={styles.baslikContainer}>
          <Text style={styles.baslik}>{haber.Baslik}</Text>
        </View>

        <View style={styles.icerikContainer}>
          <Text style={styles.icerik}>{haber.Icerik}</Text>
        </View>

        <View style={styles.buttonContainer}>
          <TouchableOpacity
            style={[styles.button, styles.likeButton, hasInteracted && styles.buttonDisabled]}
            onPress={handleLike}
            disabled={hasInteracted}
          >
            <Text style={styles.buttonText}>İYİ</Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.button, styles.dislikeButton, hasInteracted && styles.buttonDisabled]}
            onPress={handleDislike}
            disabled={hasInteracted}
          >
            <Text style={styles.buttonText}>KÖTÜ</Text>
          </TouchableOpacity>
        </View>

        <View style={styles.statsContainer}>
          <View style={styles.statItem}>
            <Text style={styles.statLabel}>İyi:</Text>
            <Text style={styles.statValue}>{haber.Begenme}</Text>
          </View>
          <View style={styles.statItem}>
            <Text style={styles.statLabel}>Kötü:</Text>
            <Text style={styles.statValue}>{haber.Begenmeme}</Text>
          </View>
          <View style={styles.statItem}>
            <Text style={styles.statLabel}>Görüntülenme:</Text>
            <Text style={styles.statValue}>{haber.Goruntulenme}</Text>
          </View>
        </View>

        <View style={styles.dateContainer}>
          <Text style={styles.dateLabel}>Yayınlanma Tarihi:</Text>
          <Text style={styles.dateValue}>{haber.Tarih}</Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#fff',
  },
  scrollView: {
    flex: 1,
  },
  contentContainer: {
    padding: 16,
  },
  image: {
    width: '100%',
    height: 250,
    borderRadius: 12,
    marginBottom: 16,
    backgroundColor: '#f0f0f0',
  },
  baslikContainer: {
    backgroundColor: '#0288d1',
    borderRadius: 8,
    padding: 12,
    marginBottom: 16,
    borderWidth: 1,
    borderColor: '#01579b',
  },
  baslik: {
    fontSize: 20,
    fontWeight: 'bold',
    color: '#fff',
  },
  icerikContainer: {
    backgroundColor: '#f5f5f5',
    borderRadius: 8,
    padding: 12,
    marginBottom: 16,
    borderWidth: 1,
    borderColor: '#e0e0e0',
  },
  icerik: {
    fontSize: 14,
    color: '#333',
    lineHeight: 22,
  },
  buttonContainer: {
    flexDirection: 'row',
    gap: 12,
    marginBottom: 16,
  },
  button: {
    flex: 1,
    paddingVertical: 12,
    paddingHorizontal: 24,
    borderRadius: 8,
    alignItems: 'center',
    justifyContent: 'center',
  },
  likeButton: {
    backgroundColor: '#1976d2',
  },
  dislikeButton: {
    backgroundColor: '#d32f2f',
  },
  buttonDisabled: {
    backgroundColor: '#9e9e9e',
    opacity: 0.6,
  },
  buttonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: 'bold',
  },
  statsContainer: {
    flexDirection: 'row',
    backgroundColor: '#1976d2',
    borderRadius: 8,
    padding: 16,
    marginBottom: 16,
    borderWidth: 1,
    borderColor: '#0d47a1',
    justifyContent: 'space-around',
  },
  statItem: {
    alignItems: 'center',
  },
  statLabel: {
    fontSize: 12,
    color: '#fff',
    marginBottom: 4,
  },
  statValue: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#fff',
  },
  dateContainer: {
    backgroundColor: '#d32f2f',
    borderRadius: 8,
    padding: 12,
    borderWidth: 1,
    borderColor: '#b71c1c',
  },
  dateLabel: {
    fontSize: 12,
    color: '#fff',
    marginBottom: 4,
  },
  dateValue: {
    fontSize: 14,
    color: '#fff',
    fontWeight: '500',
  },
});

