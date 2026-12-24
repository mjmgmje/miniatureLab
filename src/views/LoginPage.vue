<template>
  <ion-page>
    <ion-content class="ml-login-content" :fullscreen="true">
      <main class="ml-login">
        <div class="ml-login-hero">
          <img
            class="ml-login-hero-image"
            src="/login-workbench.webp"
            alt=""
            width="960"
            height="1280"
            fetchpriority="high"
          >
          <div class="ml-login-brand">
            <BrandMark />
          </div>
        </div>

        <section class="ml-login-panel" aria-labelledby="login-title">
          <div class="ml-login-body">
            <h1 id="login-title">{{ t('auth.loginTitle') }}</h1>
            <p class="ml-login-description">{{ t('auth.loginBody') }}</p>

            <div class="ml-login-actions">
              <p v-if="!authStore.configured" class="ml-login-notice" role="status">
                {{ t('profile.supabaseMissing') }}
              </p>
              <p v-else-if="authStore.errorMessage" class="ml-login-notice" role="alert">
                {{ authStore.errorMessage }}
              </p>
              <button
                v-if="authStore.configured"
                class="ml-login-google"
                type="button"
                :disabled="authStore.busy"
                :aria-busy="authStore.busy"
                @click="onLogin"
              >
                <ion-spinner v-if="authStore.busy" name="crescent" aria-hidden="true" />
                <ion-icon v-else :icon="logoGoogle" aria-hidden="true" />
                <span>{{ t(authStore.busy ? 'auth.signingIn' : 'auth.googleButton') }}</span>
              </button>
              <p v-if="authStore.configured" class="ml-login-hint">{{ t('auth.loginAccessHint') }}</p>
            </div>
          </div>
        </section>
      </main>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { IonContent, IonIcon, IonPage, IonSpinner } from '@ionic/vue';
import { logoGoogle } from 'ionicons/icons';
import { watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import BrandMark from '@/components/BrandMark.vue';
import { LOGIN_PATH, POST_AUTH_PATH } from '@/config/authConstants';
import { useAuthStore } from '@/stores/auth';

const { t } = useI18n();
const router = useRouter();
const route = useRoute();
const authStore = useAuthStore();

// Native OAuth returns from Browser.open before the session arrives via appUrlOpen.
// Only redirect while the login route is active: Ionic can cache this page.
watch(
  () => authStore.isAuthenticated && route.path === LOGIN_PATH,
  async (shouldRedirect) => {
    if (shouldRedirect) {
      await router.replace(POST_AUTH_PATH);
    }
  },
  { immediate: true },
);

async function onLogin(): Promise<void> {
  if (authStore.busy || !authStore.configured || authStore.isAuthenticated) return;
  await authStore.loginWithGoogle();
}
</script>

<style scoped>
.ml-login-content {
  --background: var(--ml-bg);
  --padding-bottom: 0;
}

.ml-login {
  display: grid;
  min-height: 100%;
  grid-template-rows: minmax(clamp(300px, 42vh, 500px), 1fr) auto;
  background: var(--ml-bg);
  color: var(--ml-text);
}

.ml-login-hero {
  position: relative;
  min-width: 0;
  overflow: hidden;
  isolation: isolate;
  background: #201824;
}

.ml-login-hero-image {
  position: absolute;
  top: calc(44px + env(safe-area-inset-top, 0px));
  left: 0;
  width: 100%;
  height: calc(100% - 44px - env(safe-area-inset-top, 0px));
  object-fit: cover;
  object-position: center 45%;
}

.ml-login-hero::after {
  position: absolute;
  z-index: 1;
  inset: 0;
  background: linear-gradient(
    180deg,
    #201824 0%,
    rgba(32, 24, 36, 0.9) 12%,
    transparent 30%,
    transparent 79%,
    var(--ml-bg) 100%
  );
  pointer-events: none;
  content: '';
}

.ml-login-brand {
  position: relative;
  z-index: 2;
  width: fit-content;
  max-width: 100%;
  padding: calc(18px + env(safe-area-inset-top, 0px)) 25px 0;
}

.ml-login-brand :deep(.ml-brand) {
  gap: 9px;
  color: #fff;
  font-size: 1.24rem;
  font-weight: 720;
  letter-spacing: -0.035em;
}

.ml-login-brand :deep(.ml-brand-mark) {
  width: 34px;
  height: 34px;
}

.ml-login-panel {
  display: grid;
  align-items: center;
  justify-items: center;
  min-width: 0;
  padding: 18px 26px calc(30px + env(safe-area-inset-bottom, 0px));
}

.ml-login-body {
  width: 100%;
  max-width: 420px;
}

.ml-login-body h1 {
  margin: 0;
  color: var(--ml-text);
  font-size: clamp(2.05rem, 8.3vw, 2.85rem);
  font-weight: 750;
  line-height: 1.06;
  letter-spacing: -0.045em;
  text-wrap: balance;
}

.ml-login-description {
  max-width: 36ch;
  margin: 13px 0 0;
  color: var(--ml-text-muted);
  font-size: 1rem;
  line-height: 1.55;
}

.ml-login-actions {
  display: grid;
  gap: 12px;
  margin-top: 30px;
}

.ml-login-google {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
  width: 100%;
  min-height: 56px;
  margin: 0;
  padding: 13px 18px;
  border: 1px solid #d5d2d7;
  border-radius: 15px;
  background: #fff;
  color: #262329;
  font: inherit;
  font-size: 1rem;
  font-weight: 650;
  line-height: 1.3;
  box-shadow: 0 5px 16px rgba(0, 0, 0, 0.1);
  cursor: pointer;
  transition: background-color 140ms ease, transform 140ms ease;
  -webkit-tap-highlight-color: transparent;
}

.ml-login-google ion-icon,
.ml-login-google ion-spinner {
  flex: 0 0 22px;
  width: 22px;
  height: 22px;
  color: #4285f4;
  --color: #4285f4;
}

.ml-login-google:active:not(:disabled) {
  transform: scale(0.985);
  background: #f0edf3;
}

.ml-login-google:focus-visible {
  outline: 3px solid var(--ml-accent);
  outline-offset: 4px;
}

.ml-login-google:disabled {
  opacity: 0.72;
  cursor: wait;
}

.ml-login-hint {
  margin: 0;
  color: var(--ml-text-muted);
  font-size: 0.78rem;
  line-height: 1.5;
  text-align: center;
}

.ml-login-notice {
  margin: 0;
  padding: 12px 14px;
  border: 1px solid var(--ml-border);
  border-left: 3px solid var(--ion-color-warning);
  border-radius: 12px;
  background: var(--ml-surface);
  color: var(--ml-text);
  font-size: 0.9rem;
  line-height: 1.5;
  overflow-wrap: anywhere;
}

/* Keep the warm light theme's photo edge crisp instead of fading to beige. */
:global(html[data-theme='piedra'] .ml-login-hero) {
  border-radius: 0 0 24px 24px;
}

:global(html[data-theme='piedra'] .ml-login-hero::after) {
  background: linear-gradient(
    180deg,
    #201824 0%,
    rgba(32, 24, 36, 0.9) 12%,
    transparent 30%,
    transparent 83%,
    rgba(32, 24, 36, 0.4) 100%
  );
}

@media (max-width: 759px) and (max-height: 700px) {
  .ml-login {
    grid-template-rows: minmax(235px, 1fr) auto;
  }

  .ml-login-hero-image {
    object-position: center 16%;
  }

  .ml-login-panel {
    padding: 14px 22px calc(18px + env(safe-area-inset-bottom, 0px));
  }

  .ml-login-body h1 {
    font-size: clamp(1.7rem, 8vw, 2.1rem);
  }

  .ml-login-description {
    margin-top: 10px;
    font-size: 0.95rem;
  }

  .ml-login-actions {
    gap: 10px;
    margin-top: 20px;
  }
}

@media (min-width: 760px) and (min-aspect-ratio: 1/1) {
  .ml-login {
    grid-template-columns: minmax(0, 1.08fr) minmax(0, 0.92fr);
    grid-template-rows: minmax(100%, auto);
  }

  .ml-login-hero {
    min-height: 440px;
  }

  :global(html[data-theme='piedra'] .ml-login-hero) {
    border-radius: 0;
  }

  .ml-login-hero-image {
    top: 0;
    height: 100%;
    object-position: center 43%;
  }

  .ml-login-hero::after,
  :global(html[data-theme='piedra'] .ml-login-hero::after) {
    background: linear-gradient(180deg, rgba(32, 24, 36, 0.86) 0%, transparent 22%);
  }

  .ml-login-brand {
    padding: calc(30px + env(safe-area-inset-top, 0px)) 36px 0;
  }

  .ml-login-panel {
    padding: 48px clamp(36px, 5vw, 80px);
  }

  .ml-login-body h1 {
    font-size: clamp(2.4rem, 4vw, 3.35rem);
  }
}

@media (prefers-reduced-motion: reduce) {
  .ml-login-google {
    transition: none;
  }
}
</style>
