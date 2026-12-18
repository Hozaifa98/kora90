{{flutter_js}}
{{flutter_build_config}}

// Loading state with real progress. The bar is driven by the bytes the browser
// has actually pulled for the three files the first screen needs (the engine,
// its wasm, then the app bundle). Nothing is downloaded twice: the engine
// fetches them itself and we only read the timings.
(function () {
  var bar = document.getElementById("kora-bar");
  var pct = document.getElementById("kora-pct");
  var status = document.getElementById("kora-status");
  var loader = document.getElementById("kora-loader");

  // Compressed sizes as the server sends them. Only used to turn real byte
  // counts into a percentage; the counts themselves come from the browser.
  var files = [
    { match: "canvaskit/canvaskit.js", bytes: 27633, label: "بنحمّل المحرك…" },
    { match: "canvaskit/canvaskit.wasm", bytes: 2952849, label: "بنحمّل المحرك…" },
    { match: "main.dart.js", bytes: 1073265, label: "بنحمّل التطبيق…" }
  ];
  var total = files.reduce(function (sum, f) { return sum + f.bytes; }, 0);

  var shown = 0.02;
  function paint(frac, label) {
    if (frac > 1) frac = 1;
    if (frac < shown) frac = shown;
    shown = frac;
    if (bar) bar.style.width = (frac * 100).toFixed(1) + "%";
    if (pct) pct.textContent = Math.round(frac * 100) + "%";
    if (label && status) status.textContent = label;
  }

  function doneBytes() {
    var entries = performance.getEntriesByType("resource");
    var got = 0;
    var label = files[0].label;
    for (var i = 0; i < files.length; i++) {
      for (var j = 0; j < entries.length; j++) {
        if (entries[j].name.indexOf(files[i].match) !== -1) {
          got += entries[j].transferSize || files[i].bytes;
          label = files[i].label;
          break;
        }
      }
    }
    return { got: got, label: label };
  }

  function tick() {
    var d = doneBytes();
    var real = (d.got / total) * 0.9;
    // Ease forward between real milestones, never past the next one by much.
    var eased = shown + 0.006;
    paint(Math.max(real, Math.min(eased, real + 0.06)), d.label);
    if (!finished) setTimeout(tick, 220);
  }

  var finished = false;
  paint(0.02, "بنحمّل المحرك…");
  tick();

  _flutter.loader.load({
    onEntrypointLoaded: function (engineInitializer) {
      return engineInitializer.initializeEngine().then(function (appRunner) {
        paint(0.94, "بنجهّز الشاشة…");
        return appRunner.runApp();
      });
    }
  });

  window.addEventListener("flutter-first-frame", function () {
    finished = true;
    paint(1, "جاهز");
    if (loader) {
      loader.style.opacity = "0";
      setTimeout(function () { loader.remove(); }, 240);
    }
  });
})();
