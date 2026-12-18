{{flutter_js}}
{{flutter_build_config}}

// Loading state with real progress: the bar tracks the bytes the app actually
// needs before it can paint (engine, its wasm, then the app bundle). The three
// files are fetched here first, so the engine then reads them from the HTTP
// cache instead of downloading them a second time.
(function () {
  var bar = document.getElementById("kora-bar");
  var pct = document.getElementById("kora-pct");
  var status = document.getElementById("kora-status");

  var shown = 0;
  function show(frac, label) {
    if (frac > 1) frac = 1;
    if (frac < shown) frac = shown;
    shown = frac;
    if (bar) bar.style.width = (frac * 100).toFixed(1) + "%";
    if (pct) pct.textContent = Math.round(frac * 100) + "%";
    if (label && status) status.textContent = label;
  }

  var files = [
    { url: "canvaskit/canvaskit.js", label: "بنحمّل المحرك…" },
    { url: "canvaskit/canvaskit.wasm", label: "بنحمّل المحرك…" },
    { url: "main.dart.js", label: "بنحمّل التطبيق…" }
  ];

  var total = 0;
  var loaded = 0;

  function pull(file) {
    return fetch(file.url, { credentials: "same-origin" }).then(function (res) {
      if (!res.ok || !res.body) return null;
      var len = parseInt(res.headers.get("content-length") || "0", 10);
      if (len > 0) total += len;
      var reader = res.body.getReader();
      function pump() {
        return reader.read().then(function (chunk) {
          if (chunk.done) return;
          loaded += chunk.value ? chunk.value.length : 0;
          if (total > 0) show((loaded / total) * 0.9, file.label);
          return pump();
        });
      }
      return pump();
    }).catch(function () {
      return null;
    });
  }

  show(0.02, "بنحمّل المحرك…");

  var prefetch = Promise.all(files.map(pull)).then(function () {
    show(0.9, "بنجهّز الشاشة…");
  });

  prefetch.then(function () {
    _flutter.loader.load({
      onEntrypointLoaded: function (engineInitializer) {
        return engineInitializer.initializeEngine().then(function (appRunner) {
          return appRunner.runApp();
        });
      }
    });
  });

  window.addEventListener("flutter-first-frame", function () {
    show(1, "جاهز");
    var loader = document.getElementById("kora-loader");
    if (loader) {
      loader.style.opacity = "0";
      setTimeout(function () { loader.remove(); }, 260);
    }
    document.body.style.background = "#000000";
  });
})();
