import { initializeApp } from '@firebase/app';
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from '@firebase/app-check';
import { getAI, getGenerativeModel, GoogleAIBackend, InferenceMode, InferenceSource } from '@firebase/ai';
import { createLocalAI } from './adapter_core.js';

window.poketmaisterLocalAI = createLocalAI({ host: window, sdk: {
  initializeApp, initializeAppCheck, ReCaptchaEnterpriseProvider,
  getAI, getGenerativeModel, GoogleAIBackend, InferenceMode, InferenceSource,
} });
