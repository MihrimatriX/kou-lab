interface GoogleCloudConfig {
  api: string;
  apiKey: string;
}

interface Config {
  googleCloud: GoogleCloudConfig;
}

const config: Config = {
  googleCloud: {
    api: 'https://vision.googleapis.com/v1/images:annotate?key=',
    apiKey: 'Your Api Key Replaces Here',
  },
};

export default config;
