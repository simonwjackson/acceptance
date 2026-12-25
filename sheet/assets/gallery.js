// The gallery's live components on a docs page: start the shell's widgets (Flutter web,
// multi-view) in the page's host elements. Each view sizes to its content's
// height (no height cap) and follows the page's Dark / Light switch:
// Flutter reads window.acceptanceAppearance at start-up and installs
// window.acceptanceSetAppearance, called here when sheet.js changes
// <html data-appearance>.
(function () {
  const root = document.documentElement;
  // Each host names its component: <div class="fview" data-component="...">.
  const hosts = [...document.querySelectorAll('.fview[data-component]')];
  window.acceptanceAppearance = root.dataset.appearance || 'dark';
  new MutationObserver(() => {
    window.acceptanceAppearance = root.dataset.appearance;
    if (window.acceptanceSetAppearance) window.acceptanceSetAppearance(root.dataset.appearance);
  }).observe(root, { attributes: true, attributeFilter: ['data-appearance'] });
  if (!window._flutter || !_flutter.loader) return;
  const base = 'flutter/';
  _flutter.loader.load({
    // CanvasKit from the site when the bundle carries it (build-config.js
    // sets window._galleryCanvasKit), else from Flutter's CDN.
    config: Object.assign(
      { entrypointBaseUrl: base, assetBase: base },
      window._galleryCanvasKit ? { canvasKitBaseUrl: window._galleryCanvasKit } : {},
    ),
    onEntrypointLoaded: async (engineInitializer) => {
      const engine = await engineInitializer.initializeEngine({
        multiViewEnabled: true,
        assetBase: base,
      });
      const app = await engine.runApp();
      for (const host of hosts) {
        app.addView({
          hostElement: host,
          initialData: { component: host.dataset.component },
          viewConstraints: { minHeight: 0, maxHeight: Infinity },
        });
      }
    },
  });
})();
