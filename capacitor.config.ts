import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'app.miniaturelab.client',
  appName: 'MiniatureLab',
  webDir: 'dist',
  server: {
    androidScheme: 'https',
  },
  plugins: {
    Keyboard: {
      resize: 'ionic',
    },
    StatusBar: {
      style: 'DARK',
      backgroundColor: '#362434',
      overlaysWebView: false,
    },
  },
};

export default config;
