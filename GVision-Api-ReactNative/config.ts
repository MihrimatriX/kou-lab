interface GoogleCloudConfig {
  api: string;
}

interface Config {
  googleCloud: GoogleCloudConfig;
}

// API anahtarı kaynak kodda tutulmaz. android/local.properties dosyasındaki
// GOOGLE_VISION_API_KEY satırından (ya da aynı adlı ortam değişkeninden) derlemede
// okunur ve MainActivity tarafından App bileşenine "visionApiKey" olarak verilir.
const config: Config = {
  googleCloud: {
    api: 'https://vision.googleapis.com/v1/images:annotate',
  },
};

export default config;
