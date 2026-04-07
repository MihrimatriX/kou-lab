declare module 'react-native-camera' {
  import {Component, LegacyRef} from 'react';
  import {ViewStyle, ImageStyle, TextStyle} from 'react-native';

  export interface CameraOptions {
    quality?: number;
    base64?: boolean;
    skipProcessing?: boolean;
    exif?: boolean;
    width?: number;
    height?: number;
    fixOrientation?: boolean;
    forceUpOrientation?: boolean;
    pauseAfterCapture?: boolean;
    mirrorImage?: boolean;
  }

  export interface TakePictureResponse {
    uri: string;
    base64?: string;
    width?: number;
    height?: number;
  }

  export interface AndroidCameraPermissionOptions {
    title: string;
    message: string;
    buttonPositive: string;
    buttonNegative: string;
  }

  export interface AndroidRecordAudioPermissionOptions {
    title: string;
    message: string;
    buttonPositive: string;
    buttonNegative: string;
  }

  export interface Barcode {
    data: string;
    type: string;
    bounds: {
      origin: {
        x: number;
        y: number;
      };
      size: {
        width: number;
        height: number;
      };
    };
  }

  export interface BarCodeReadEvent {
    barcodes: Barcode[];
  }

  export class RNCamera extends Component<RNCameraProps> {
    static Constants: {
      Type: {
        back: string;
        front: string;
      };
      FlashMode: {
        off: string;
        on: string;
        auto: string;
        torch: string;
      };
      CaptureMode: {
        still: string;
        video: string;
      };
      CaptureTarget: {
        memory: string;
        disk: string;
        temp: string;
        cameraRoll: string;
      };
      CaptureQuality: {
        low: string;
        medium: string;
        high: string;
        photo: string;
      };
      Orientation: {
        auto: string;
        landscapeLeft: string;
        landscapeRight: string;
        portrait: string;
        portraitUpsideDown: string;
      };
      VideoCodec: {
        H264: string;
        HEVC: string;
        JPEG: string;
        VP8: string;
        VP9: string;
      };
      BarCodeType: {
        aztec: string;
        code128: string;
        code39: string;
        code39mod43: string;
        code93: string;
        ean13: string;
        ean8: string;
        pdf417: string;
        qr: string;
        upce: string;
        interleaved2of5: string;
        itf14: string;
        datamatrix: string;
      };
      GoogleVisionBarcodeType: {
        UNKNOWN: string;
        CONTACT_INFO: string;
        EMAIL: string;
        ISBN: string;
        PHONE: string;
        PRODUCT: string;
        SMS: string;
        TEXT: string;
        URL: string;
        WIFI: string;
        GEO: string;
        CALENDAR_EVENT: string;
        DRIVER_LICENSE: string;
      };
    };

    takePictureAsync(options?: CameraOptions): Promise<TakePictureResponse>;
    recordAsync(options?: any): Promise<any>;
    stopRecording(): void;
    pausePreview(): void;
    resumePreview(): void;
  }

  export interface RNCameraProps {
    style?: ViewStyle | ImageStyle | TextStyle;
    ref?: LegacyRef<RNCamera>;
    type?: string;
    flashMode?: string;
    androidCameraPermissionOptions?: AndroidCameraPermissionOptions;
    androidRecordAudioPermissionOptions?: AndroidRecordAudioPermissionOptions;
    captureAudio?: boolean;
    onGoogleVisionBarcodesDetected?: (event: BarCodeReadEvent) => void;
    [key: string]: any;
  }
}
