import React from 'react';
import {SafeAreaProvider} from 'react-native-safe-area-context';
import CameraContainer from './screens/CameraContainer';

const App: React.FC = () => {
  return (
    <SafeAreaProvider>
      <CameraContainer />
    </SafeAreaProvider>
  );
};

export default App;
