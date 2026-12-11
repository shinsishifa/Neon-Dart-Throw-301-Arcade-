# 🎯 Neon Dart 301 — Dart Web Arcade

**Neon Dart 301** is a cyberpunk arcade dart game built completely in **Dart** (`dart:html`) and compiled to JavaScript for instant browser play on GitHub Pages.

---

## 🌟 Key Features

* **Pure Dart Web Architecture:** Written using native `dart:html` Canvas 2D rendering without heavy external frameworks.
* **Authentic 301 Scoring Rules:** Features standard 20-sector clockwise board numbering, double/triple multiplier rings, single/double bullseyes, and bust protection.
* **Two-Stage Precision Aiming:** Lock the horizontal and vertical crosshairs independently to line up your shot.
* **Persistent Best Record:** Automatically tracks your lowest dart checkout count via `window.localStorage`.

---

## 🛠️ How to Compile & Deploy on GitHub Pages

1. **Compile Dart to JavaScript** inside your project folder:
   ```bash
   dart compile js -O2 web/main.dart -o web/main.dart.js

   to visit : https://shinsishifa.github.io/Neon-Dart-Throw-301-Arcade-/.
