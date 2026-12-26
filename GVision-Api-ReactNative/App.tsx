import React from 'react';
import {SafeAreaProvider} from 'react-native-safe-area-context';
import CameraContainer from './screens/CameraContainer';

interface AppProps {
  visionApiKey?: string;
}

const App: React.FC<AppProps> = ({visionApiKey = ''}) => {
  return (
    <SafeAreaProvider>
      <CameraContainer apiKey={visionApiKey} />
    </SafeAreaProvider>
  );
};

export default App;
