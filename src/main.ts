import { IonicVue } from '@ionic/vue';
import { createPinia } from 'pinia';
import { createApp } from 'vue';

import App from './App.vue';
import { applyTheme, readStoredTheme } from './domain/theme';
import { i18n } from './i18n';
import { setupNativeChrome } from './native/setupNativeChrome';
import router from './router';
import { useAuthStore } from './stores/auth';
import '@ionic/vue/css/core.css';
import '@ionic/vue/css/normalize.css';
import '@ionic/vue/css/structure.css';
import '@ionic/vue/css/typography.css';
import '@ionic/vue/css/padding.css';
import '@ionic/vue/css/float-elements.css';
import '@ionic/vue/css/text-alignment.css';
import '@ionic/vue/css/text-transformation.css';
import '@ionic/vue/css/flex-utils.css';
import '@ionic/vue/css/display.css';
import '@ionic/vue/css/palettes/dark.class.css';
import './theme/variables.css';
import './theme/app.css';

applyTheme(readStoredTheme());

const pinia = createPinia();
const app = createApp(App).use(IonicVue).use(pinia).use(router).use(i18n);

router.isReady().then(async () => {
  await setupNativeChrome();
  await useAuthStore().initialize();
  app.mount('#app');
});
