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
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { RouteProp } from '@react-navigation/native';
import type { NavigationParamList, Haber, Kategori } from '../types';
import { haberService } from '../services/api';
import { resimAdresi } from '../config/api';

type CategoryScreenNavigationProp = NativeStackNavigationProp<
  NavigationParamList,
  'Category'
>;
type CategoryScreenRouteProp = RouteProp<NavigationParamList, 'Category'>;

interface Props {
  navigation: CategoryScreenNavigationProp;
  route: CategoryScreenRouteProp;
}

export const CategoryScreen: React.FC<Props> = ({ navigation, route }) => {
  const { kategori } = route.params;
  const [haberler, setHaberler] = useState<Haber[]>([]);
  const [filteredHaberler, setFilteredHaberler] = useState<Haber[]>([]);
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
  }, [loadHaberler]);

  useEffect(() => {
    // Kategoriye göre filtrele
    if (kategori === '1') {
      setFilteredHaberler(haberler);
    } else {
      const filtered = haberler.filter((haber) => haber.Tur === kategori);
      setFilteredHaberler(filtered);
    }
  }, [kategori, haberler]);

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
    (newKategori: Kategori) => {
      navigation.setParams({ kategori: newKategori });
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

      <FlatList
        data={filteredHaberler}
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
        ListEmptyComponent={
          <View style={styles.emptyContainer}>
            <Text style={styles.emptyText}>
              Bu kategoride haber bulunamadı.
            </Text>
          </View>
        }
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
  emptyContainer: {
    padding: 32,
    alignItems: 'center',
  },
  emptyText: {
    fontSize: 16,
    color: '#999',
  },
});

