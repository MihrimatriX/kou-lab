import React, {Fragment, useRef, useCallback, useMemo} from 'react';
import {RNCamera, RNCamera as RNCameraType} from 'react-native-camera';
import styles from './scanStyle';
import {
  TouchableOpacity,
  Text,
  StatusBar,
  ScrollView,
  View,
  ActivityIndicator,
  Alert,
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
  takePicture: (camera: RNCameraType | null) => Promise<void>;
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
  const cameraRef = useRef<RNCameraType | null>(null);

  const handleCapture = useCallback(() => {
    if (cameraRef.current) {
      takePicture(cameraRef.current);
    } else {
      Alert.alert('Hata', 'Kamera başlatılamadı. Lütfen tekrar deneyin.');
    }
  }, [takePicture]);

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
    <View style={styles.scrollViewStyle}>
      <StatusBar barStyle="dark-content" backgroundColor="#55EECC" />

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
          <RNCamera
            ref={cameraRef}
            style={styles.preview}
            type={RNCamera.Constants.Type.back}
            flashMode={RNCamera.Constants.FlashMode.off}
            androidCameraPermissionOptions={{
              title: 'Kamera Kullanım İzni',
              message: 'Kamera için izne ihtiyacımız var.',
              buttonPositive: 'TAMAM',
              buttonNegative: 'İPTAL',
            }}
            androidRecordAudioPermissionOptions={{
              title: 'Ses Kullanım İzni',
              message: 'Ses için izne ihtiyacımız var.',
              buttonPositive: 'TAMAM',
              buttonNegative: 'İPTAL',
            }}
            captureAudio={false}
          />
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
    </View>
  );
};

export default React.memo(Scan);
