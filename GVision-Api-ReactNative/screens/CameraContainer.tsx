import React, {useState, useCallback} from 'react';
import {Alert} from 'react-native';
import {RNCamera, RNCamera as RNCameraType} from 'react-native-camera';
import Scan from './scan';
import config from '../config';

interface WebEntity {
  entityId?: string;
  score?: number;
  description?: string;
}

interface LabelAnnotation {
  description: string;
  score: number;
}

interface VisionResponse {
  webDetection?: {
    webEntities?: WebEntity[];
  };
  labelAnnotations?: LabelAnnotation[];
  faceAnnotations?: unknown[];
  landmarkAnnotations?: unknown[];
  logoAnnotations?: unknown[];
  textAnnotations?: unknown[];
  error?: {
    code: number;
    message: string;
  };
}

interface VisionApiResponse {
  responses: VisionResponse[];
  error?: {
    code: number;
    message: string;
  };
}

const CameraContainer: React.FC = () => {
  const [camera, setCamera] = useState<boolean>(false);
  const [cameraResult, setCameraResult] = useState<boolean>(false);
  const [result, setResult] = useState<string | null>(null);
  const [visionResponse, setVisionResponse] = useState<string>('');
  const [loading, setLoading] = useState<boolean>(false);
  const [googleVisionDetection, setGoogleVisionDetection] = useState<
    VisionResponse | undefined
  >(undefined);
  const [error, setError] = useState<string | null>(null);

  const takePicture = useCallback(async (cameraRef: RNCameraType | null) => {
    if (!cameraRef) {
      Alert.alert('Hata', 'Kamera referansı bulunamadı.');
      return;
    }

    try {
      const options = {quality: 0.5, base64: true};
      const data = await cameraRef.takePictureAsync(options);

      if (!data?.base64) {
        Alert.alert('Hata', 'Fotoğraf çekilemedi.');
        return;
      }

      setCameraResult(true);
      setResult(data.base64);
      setCamera(false);
      setError(null);
      setLoading(true);

      await callGoogleVisionApi(data.base64);
    } catch (err) {
      const errorMessage =
        err instanceof Error ? err.message : 'Fotoğraf çekilirken hata oluştu';
      setError(errorMessage);
      setLoading(false);
      Alert.alert('Hata', errorMessage);
    }
  }, []);

  const callGoogleVisionApi = useCallback(async (base64: string) => {
    if (
      !config.googleCloud.apiKey ||
      config.googleCloud.apiKey.includes('Your Api Key')
    ) {
      const errorMsg =
        'Google Vision API anahtarı bulunamadı. Lütfen config.ts dosyasını kontrol edin.';
      setError(errorMsg);
      setLoading(false);
      Alert.alert('Yapılandırma Hatası', errorMsg);
      return;
    }

    try {
      const apiUrl = `${config.googleCloud.api}${config.googleCloud.apiKey}`;

      const response = await fetch(apiUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          requests: [
            {
              image: {
                content: base64,
              },
              features: [
                {type: 'LABEL_DETECTION', maxResults: 10},
                {type: 'LANDMARK_DETECTION', maxResults: 5},
                {type: 'FACE_DETECTION', maxResults: 5},
                {type: 'LOGO_DETECTION', maxResults: 5},
                {type: 'TEXT_DETECTION', maxResults: 5},
                {type: 'DOCUMENT_TEXT_DETECTION', maxResults: 5},
                {type: 'SAFE_SEARCH_DETECTION', maxResults: 5},
                {type: 'IMAGE_PROPERTIES', maxResults: 5},
                {type: 'CROP_HINTS', maxResults: 5},
                {type: 'WEB_DETECTION', maxResults: 5},
              ],
            },
          ],
        }),
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        throw new Error(
          errorData.error?.message ||
            `API Hatası: ${response.status} ${response.statusText}`,
        );
      }

      const data: VisionApiResponse = await response.json();

      if (data.error) {
        setError(data.error.message || 'API yanıtında hata var');
        setGoogleVisionDetection(undefined);
      } else if (data.responses && data.responses[0]) {
        setGoogleVisionDetection(data.responses[0]);
        setError(null);
      } else {
        setError('Geçersiz API yanıtı');
        setGoogleVisionDetection(undefined);
      }
    } catch (err) {
      const errorMessage =
        err instanceof Error
          ? err.message
          : 'Google Vision API çağrısı sırasında hata oluştu';
      setError(errorMessage);
      setGoogleVisionDetection(undefined);
      console.error('Google Vision API Error:', err);
    } finally {
      setLoading(false);
    }
  }, []);

  const activeCamera = useCallback(() => {
    setCamera(true);
    setCameraResult(false);
    setError(null);
    setGoogleVisionDetection(undefined);
  }, []);

  const clickAgain = useCallback(() => {
    setCamera(true);
    setGoogleVisionDetection(undefined);
    setError(null);
    setLoading(false);
    setCameraResult(false);
  }, []);

  return (
    <Scan
      camera={camera}
      cameraResult={cameraResult}
      result={result}
      clickAgain={clickAgain}
      takePicture={takePicture}
      activeCamera={activeCamera}
      googleVisionDetetion={googleVisionDetection}
      loading={loading}
      error={error}
    />
  );
};

export default CameraContainer;
