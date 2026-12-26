import React, {Fragment, useCallback, useEffect, useMemo, useState} from 'react';
import {
  Camera,
  useCameraDevice,
  usePhotoOutput,
  type CameraPhotoOutput,
} from 'react-native-vision-camera';
import {SafeAreaView} from 'react-native-safe-area-context';
import styles from './scanStyle';
import {
  TouchableOpacity,
  Text,
  StatusBar,
  ScrollView,
  View,
  ActivityIndicator,
  Alert,
  PermissionsAndroid,
} from 'react-native';

interface WebEntity {
  entityId?: string;
  score?: number;
  description?: string;
}

interface VisionResponse {
  webDetection?: {
    webEntities?: WebEntity[];
  };
  labelAnnotations?: Array<{description: string; score: number}>;
  faceAnnotations?: unknown[];
  landmarkAnnotations?: unknown[];
  logoAnnotations?: unknown[];
  textAnnotations?: unknown[];
  error?: {
    code: number;
    message: string;
  };
}

interface ScanProps {
  camera: boolean;
  cameraResult: boolean;
  result?: string | null;
  clickAgain: () => void;
  takePicture: (photoOutput: CameraPhotoOutput) => Promise<void>;
  activeCamera: () => void;
  googleVisionDetetion: VisionResponse | undefined;
  loading: boolean;
  error?: string | null;
}

const DESCRIPTION =
  'Cloud Vision API, geliştiricilerin görüntü etiketleme, yüz ve yer işareti algılama, optik karakter tanıma (OCR) dahil olmak üzere görsel algılama özelliklerini uygulamalar içinde kolayca entegre etmelerine olanak tanır.';

const Scan: React.FC<ScanProps> = ({
  camera,
  cameraResult,
  clickAgain,
  takePicture,
  activeCamera,
  googleVisionDetetion,
  loading,
  error,
}) => {
  const device = useCameraDevice('back');
  const photoOutput = usePhotoOutput({containerFormat: 'jpeg', quality: 0.5});
  const [izin, setIzin] = useState<boolean>(false);
  const [hazir, setHazir] = useState<boolean>(false);

  useEffect(() => {
    if (!camera) {
      setHazir(false);
      return;
    }
    PermissionsAndroid.request(PermissionsAndroid.PERMISSIONS.CAMERA, {
      title: 'Kamera Kullanım İzni',
      message: 'Kamera için izne ihtiyacımız var.',
      buttonPositive: 'TAMAM',
      buttonNegative: 'İPTAL',
    })
      .then(sonuc => setIzin(sonuc === PermissionsAndroid.RESULTS.GRANTED))
      .catch(() => setIzin(false));
  }, [camera]);

  const handleCapture = useCallback(() => {
    if (izin && device && hazir) {
      takePicture(photoOutput);
    } else {
      Alert.alert('Hata', 'Kamera başlatılamadı. Lütfen tekrar deneyin.');
    }
  }, [izin, device, hazir, photoOutput, takePicture]);

  const handleCameraError = useCallback((err: Error) => {
    setHazir(false);
    Alert.alert('Hata', err.message);
  }, []);

  const renderWebEntities = useMemo(() => {
    if (
      !googleVisionDetetion?.webDetection?.webEntities ||
      googleVisionDetetion.webDetection.webEntities.length === 0
    ) {
      return null;
    }

    return googleVisionDetetion.webDetection.webEntities.map((data, index) => (
      <View key={`entity-${index}`} style={styles.resultItem}>
        {data.entityId && (
          <Text style={styles.resultText}>Entity ID: {data.entityId}</Text>
        )}
        {data.score !== undefined && (
          <Text style={styles.resultText}>
            Güven Skoru: {(data.score * 100).toFixed(2)}%
          </Text>
        )}
        {data.description && (
          <Text style={styles.resultText} numberOfLines={2}>
            Açıklama: {data.description}
          </Text>
        )}
      </View>
    ));
  }, [googleVisionDetetion]);

  const renderLabels = useMemo(() => {
    if (!googleVisionDetetion?.labelAnnotations) {
      return null;
    }

    return googleVisionDetetion.labelAnnotations.map((label, index) => (
      <View key={`label-${index}`} style={styles.resultItem}>
        <Text style={styles.resultText}>
          {label.description} - {(label.score * 100).toFixed(2)}%
        </Text>
      </View>
    ));
  }, [googleVisionDetetion]);

  return (
    <SafeAreaView style={styles.scrollViewStyle}>
      <StatusBar barStyle="dark-content" />

      {!camera && !cameraResult && (
        <Fragment>
          <Text style={styles.textTitle}>Google Vision Nesne Bulucu</Text>
          <View style={styles.cardView}>
            <Text numberOfLines={8} style={styles.descText}>
              {DESCRIPTION}
            </Text>
            <TouchableOpacity
              onPress={activeCamera}
              style={styles.buttonTouchable}
              activeOpacity={0.8}
              accessibilityLabel="Kameradan tarama yapmak için tıklayın"
              accessibilityRole="button">
              <Text style={styles.buttonTextStyle}>Kameradan Tarama Yapın</Text>
            </TouchableOpacity>
          </View>
        </Fragment>
      )}

      {loading && !googleVisionDetetion && (
        <View style={styles.SpinnerStyle}>
          <ActivityIndicator size="large" color="#ff0066" />
          <Text
            style={{
              color: 'white',
              fontSize: 18,
              fontWeight: 'bold',
              marginTop: 16,
            }}>
            Cloud Verisi Bekleniyor...
          </Text>
        </View>
      )}

      {error && (
        <View style={styles.cardView}>
          <Text style={styles.errorText}>{error}</Text>
          <TouchableOpacity
            onPress={clickAgain}
            style={styles.buttonTouchable}
            activeOpacity={0.8}>
            <Text style={styles.buttonTextStyle}>Tekrar Dene</Text>
          </TouchableOpacity>
        </View>
      )}

      {googleVisionDetetion && !loading && (
        <Fragment>
          <Text style={styles.textTitle1}>Bulunan Sonuçlar:</Text>
          <View style={styles.scanCardView}>
            <ScrollView showsVerticalScrollIndicator={true}>
              {googleVisionDetetion.error ? (
                <View style={styles.resultItem}>
                  <Text style={styles.errorText}>
                    Hata:{' '}
                    {googleVisionDetetion.error.message ||
                      'Bilinmeyen bir hata oluştu'}
                  </Text>
                </View>
              ) : (
                <Fragment>
                  {renderWebEntities}
                  {renderLabels}
                  {!renderWebEntities && !renderLabels && (
                    <Text style={styles.resultText}>
                      Sonuç bulunamadı. Lütfen tekrar deneyin.
                    </Text>
                  )}
                </Fragment>
              )}
            </ScrollView>
          </View>
          <TouchableOpacity
            onPress={clickAgain}
            style={styles.buttonTouchable}
            activeOpacity={0.8}
            accessibilityLabel="Tekrar tarama yapmak için tıklayın"
            accessibilityRole="button">
            <Text style={styles.buttonTextStyle}>Tekrar Tarayın</Text>
          </TouchableOpacity>
        </Fragment>
      )}

      {camera && (
        <View style={styles.container}>
          {izin && device ? (
            <Camera
              style={styles.preview}
              isActive={true}
              device={device}
              outputs={[photoOutput]}
              onStarted={() => setHazir(true)}
              onStopped={() => setHazir(false)}
              onError={handleCameraError}
            />
          ) : (
            <View style={styles.preview}>
              <Text style={styles.cameraMessage}>
                {izin ? 'Arka kamera bulunamadı.' : 'Kamera izni verilmedi.'}
              </Text>
            </View>
          )}
          <View
            style={{
              flex: 0,
              flexDirection: 'row',
              justifyContent: 'center',
            }}>
            <TouchableOpacity
              onPress={handleCapture}
              style={styles.capture}
              activeOpacity={0.8}
              accessibilityLabel="Fotoğraf çekmek için tıklayın"
              accessibilityRole="button">
              <Text style={{fontSize: 14, fontWeight: 'bold'}}>
                Resim Çekin
              </Text>
            </TouchableOpacity>
          </View>
        </View>
      )}
    </SafeAreaView>
  );
};

export default React.memo(Scan);
