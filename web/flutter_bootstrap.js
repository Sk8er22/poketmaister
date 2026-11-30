{{flutter_js}}
{{flutter_build_config}}

const tabIcon = document.getElementById('poketmaister-tab-icon');
const systemAppearance = window.matchMedia('(prefers-color-scheme: dark)');
let tabAppearance = 'system';

function refreshTabIcon() {
  if (!tabIcon) return;
  const dark = tabAppearance === 'dark' || (tabAppearance === 'system' && systemAppearance.matches);
  const nextIcon = new URL(dark ? 'favicon-dark.png' : 'favicon.png', document.baseURI).href;
  if (tabIcon.href !== nextIcon) tabIcon.href = nextIcon;
}

window.poketmaisterSetAppearance = (appearance) => {
  if (appearance !== 'light' && appearance !== 'dark' && appearance !== 'system') return;
  tabAppearance = appearance;
  refreshTabIcon();
};
systemAppearance.addEventListener('change', refreshTabIcon);
refreshTabIcon();

const offlineBuild = /* POKETMAISTER_OFFLINE */ false;
if (offlineBuild && 'serviceWorker' in navigator) {
  navigator.serviceWorker.register(
    new URL('poketmaister-worker.js', document.baseURI),
    { updateViaCache: 'none' },
  ).catch((error) => console.warn('Could not prepare Pocketmaister for offline use.', error));
}

_flutter.loader.load({
  config: {
    canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
    canvasKitVariant: 'full',
  },
});
