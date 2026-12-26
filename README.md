<p align="center">
  <img src="docs/social-preview.jpg" alt="Rosava — 100% Offline, Privacy-First Period, Ovulation, BBT &amp; Pregnancy Tracker for Android" width="100%" />
</p>

<h1 align="center">Rosava</h1>

<p align="center">
  <strong>100% Offline, Privacy-First Period, Ovulation, BBT &amp; Pregnancy Tracker for Android</strong>
</p>

<p align="center">
  <a href="https://github.com/Ironnim/rosava-period-tracker/releases/latest">
    <img src="https://img.shields.io/github/v/release/Ironnim/rosava-period-tracker?color=F0627D&label=release&style=flat-square" alt="Latest Release" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-26A69A?style=flat-square" alt="MIT License" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-3.x-6C7BFF?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Android-7.0%2B%20(API%2024)-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/offline-100%25%20(zero%20INTERNET)-1F8467?style=flat-square" alt="100% Offline" />
  <img src="https://img.shields.io/badge/languages-EN%20%7C%20FR%20%7C%20HI%20%7C%20GU-F2A65A?style=flat-square" alt="Languages: EN | FR | HI | GU" />
</p>

<p align="center">
  <a href="https://ironnim.github.io/rosava-period-tracker/"><strong>Landing Page</strong></a> ·
  <a href="https://github.com/Ironnim/rosava-period-tracker/releases/latest"><strong>Download APK</strong></a> ·
  <a href="#auto-updates-via-obtainium"><strong>Obtainium</strong></a> ·
  <a href="#key-features"><strong>Features</strong></a> ·
  <a href="TECH_SPEC.md"><strong>Tech Spec</strong></a>
</p>

---

## Download &amp; Auto-Updates

### Direct APK Download
**[Download Latest APK (`Rosava-release.apk`) →](https://github.com/Ironnim/rosava-period-tracker/releases/latest)**

> **Upgrading from Luna?** Rosava keeps the exact same Android `applicationId` (`com.luna.cycletracker`) and persistent release signing key so installing `Rosava-release.apk` updates cleanly **in place** without losing any local cycle history.

### Auto-Updates via Obtainium
Get automatic, verified release updates without Google Play:
1. Install [Obtainium](https://github.com/ImranR98/Obtainium) on your Android device.
2. Tap **Add App** and paste:
   ```text
   https://github.com/Ironnim/rosava-period-tracker
   ```
3. Tap **Add** — Obtainium automatically tracks GitHub Releases and notifies you whenever a new signed `Rosava-release.apk` is published.

*(GitHub Actions verifies the persistent signing certificate and confirms zero `INTERNET` permission on every single release build.)*

---

## Why Rosava?

| Feature | Rosava | Mainstream Period Trackers |
| :--- | :---: | :---: |
| **100% Offline Local Storage** (`INTERNET` permission stripped) | ✅ Yes | ❌ Cloud-required |
| **Zero Accounts, Telemetry &amp; Trackers** | ✅ Yes | ❌ Email &amp; analytics required |
| **Zero Ads &amp; Zero Paywalls** | ✅ Free forever (MIT) | ❌ Subscriptions / upsells |
| **One-Tap Local JSON Backup &amp; Restore** | ✅ Yes | ❌ Locked in proprietary cloud |
| **On-Device LH / OPK Strip Scanner &amp; BBT Coverline** | ✅ Included | ⚠️ Often paid tier |
| **Multi-Language Support (`EN`, `FR`, `HI`, `GU`)** | ✅ Built in | ⚠️ Varies |

---

## Key Features

- **Smart 3-State Period Logging:** One-tap **Log Period** auto-marks your usual cycle days; **No Bleeding / Ended** clears remaining auto-filled days early while keeping logged symptoms; **Still Bleeding? +1 Day** adds strictly one day at a time.
- **High-Contrast 4-Color Hormone &amp; Cycle Curve:** Fixed semantic palette across every light &amp; dark theme — Coral-Pink (`#F0627D`) period/estrogen, Clear Teal (`#26A69A`) fertile window, Indigo-Blue (`#6C7BFF`) ovulation/LH peak, and Warm Amber (`#F2A65A`) progesterone.
- **On-Device BBT &amp; LH Strip Scanner:** Camera capture &amp; gallery picker with guided strip overlay, pure-Dart T/C pixel-intensity analyzer, manual fine-tune sliders, automatic **Low / High / Peak** tagging, WebP storage compression (`≤1080px`), lazy gallery scrolling, and dual-axis **BBT + LH Overlay** with 3-over-6 coverline detection.
- **3 Adaptive Modes:** Seamlessly switch between **Track Cycle**, **Trying to Conceive (TTC)**, and **Pregnancy** (gestational week/day, trimester progress, and due-date countdown).
- **Actionable Phase Insights ("Now What?"):** Compact daily summary + 2 practical tips tailored to your current phase, plus a **"What does this mean? →"** deep-dive sheet.
- **Cycle Pattern Spotting &amp; Reflections:** Plain-language patterns from your logs plus gentle *"Why is this different?"* reflection tags whenever a cycle shifts ≥4 days from your usual average.
- **5 Themes + Night Mode Toggle:** Pink Coral (default), Lavender &amp; White, Soft Sage, Warm Peach, and **Midnight Plum** OLED dark mode, all meeting WCAG AA contrast and 48dp touch targets.
- **Multi-Language Localization:** Instant switching across **English (`en`)**, **French (`fr`)**, **Hindi (`hi`)**, and **Gujarati (`gu`)**.
- **Privacy, Backups &amp; Reminders:** Optional 4-digit salted SHA-256 PIN + biometric unlock, local **Backup &amp; Restore** (`rosava_backup_YYYY-MM-DD.json`, backwards-compatible with `luna_backup_*.json`), gentle 30-day backup reminder, restock heads-up, and an active-period-only **Product Change Timer (4h / 6h / 8h)**.

---

## Screenshots

| Home &amp; Hormone Curve | Calendar &amp; Predictions | BBT + LH Charts | LH Strip Scanner |
| :---: | :---: | :---: | :---: |
| ![Home screen](docs/screenshots/home.png) | ![Calendar screen](docs/screenshots/calendar.png) | ![Charts screen](docs/screenshots/charts.png) | ![Tests screen](docs/screenshots/tests.png) |

> *Drop PNG/WebP screenshots into `docs/screenshots/` (`home.png`, `calendar.png`, `charts.png`, `tests.png`) to populate the showcase table above.*

---

## Local Development &amp; Verification

```bash
flutter pub get
flutter gen-l10n
flutter analyze --no-fatal-infos
flutter test -r expanded
flutter build apk --release
```

### Privacy Guarantee
Rosava explicitly strips `android.permission.INTERNET` via `tools:node="remove"` in [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml), and every release APK is verified automatically in GitHub Actions with `aapt dump permissions`. Your cycle history never leaves your phone unless you explicitly export a local JSON backup.

## License
Released under the [MIT License](LICENSE) © 2026 Ironnim.
