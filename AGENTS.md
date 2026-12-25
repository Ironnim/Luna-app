# AGENTS.md — Luna Build, Versioning & Release Rules

Permanent operating guide for any future Antigravity / coding-agent session working on **Luna**.

## Project Identity
- **App Name:** Luna
- **Repository:** `https://github.com/Ironnim/Luna-app` (private, default branch `main`)
- **Fixed Android Package ID:** `com.luna.cycletracker` (never change this ID — changing it breaks in-place upgrades and wipes user data)
- **Privacy Guarantee:** 100% offline, zero accounts, zero telemetry, zero ads. Keep `<uses-permission android:name="android.permission.INTERNET" tools:node="remove" />` in `android/app/src/main/AndroidManifest.xml`.
- **Release Signing Keystore Location:** `/home/antigravity/signing/luna-release-key.jks` (relative to workspace root: `./signing/luna-release-key.jks`) with `/home/antigravity/signing/key.properties` (`alias: luna-release`, RSA 4096-bit, SHA-256 fingerprint `CA:54:74:4D:FB:03:5E:EE:F5:68:38:17:FD:60:F2:38:7D:A2:82:F0:AF:B8:70:49:FD:0D:6A:44:FD:63:B4:9A`, valid until May 12, 2054).

---

## Mandatory Update & Release Workflow

Every time an update or feature change is requested for Luna, follow these steps **in order**:

### a. Pull latest `main`
```bash
git checkout main
git pull origin main
```
Confirm the working tree is clean before editing.

### b. Implement changes & verify with tests and analyzer
Apply the requested changes cleanly, preserve the offline-only architecture and existing visual/motion design (`LunaPalette`, `SquishTap`, `FrostedGlassContainer`, `BouncingScrollPhysics`), add or update unit/layout tests for changed behavior, and run:
```bash
flutter analyze --no-fatal-infos
flutter test -r expanded
```
Fix all analyzer errors/warnings and test failures before continuing.

### c. Bump version & Android build number in `pubspec.yaml`
Increment **both** the semantic version and the integer build number (`+N`) in `pubspec.yaml`:
- Patch / bugfix / polish: `1.0.0+1` → `1.0.1+2`
- Minor / new feature: `1.0.1+2` → `1.1.0+3`
- Major / breaking change: `1.1.0+3` → `2.0.0+4`

Never reuse a previous build number (`versionCode`), or Android will refuse to install the update over an existing installation.

### d. Verify the persistent release keystore BEFORE building
Check that `./signing/luna-release-key.jks` and `./signing/key.properties` exist in the workspace root (referenced by `android/app/build.gradle.kts` at `/home/antigravity/signing/key.properties`):
- **If `./signing/luna-release-key.jks` or `./signing/key.properties` is missing** (for example, in a fresh cloud session):
  - **STOP and pause immediately.**
  - Ask the user to upload their backed-up `luna-release-key.jks` and `signing_credentials.txt` (or provide the alias/passwords securely via file upload), restore `key.properties` with `chmod 600`, and verify the cert SHA-256 matches `CA:54:74:4D:FB:03:5E:EE:F5:60:F2:38:7D:A2:82:F0:AF:B8:70:49:FD:0D:6A:44:FD:63:B4:9A` **before** building.
  - **Never** generate a new keystore or ship a debug-signed APK as an update, because Android will reject upgrades or wipe logged SQLite data.
- Once verified, build and verify the signed release APK:
  ```bash
  flutter build apk --release
  cp -f build/app/outputs/flutter-apk/app-release.apk /home/antigravity/deliverables/Luna-release.apk
  /opt/android-sdk/build-tools/36.0.0/apksigner verify --verbose --print-certs /home/antigravity/deliverables/Luna-release.apk
  /opt/android-sdk/build-tools/36.0.0/aapt dump permissions /home/antigravity/deliverables/Luna-release.apk
  ```
  Confirm:
  1. `apksigner verify` prints `Verifies` and matches the SHA-256 fingerprint above.
  2. `aapt dump permissions` does **not** include `android.permission.INTERNET`.
- **Gradle tip:** If `repo.maven.apache.org` returns HTTP `429 Too Many Requests` in a cloud VM, route Maven Central requests to Google's mirror `https://maven-central.storage-download.googleapis.com/maven2/` (while excluding `org.jetbrains.*` from `gradlePluginPortal()` via `~/.gradle/init.d/`).

### e. Commit and push all source changes to `main`
- **NEVER** commit `./signing/`, `build/`, `.dart_tool/`, `./reference_apks/`, `./deliverables/`, `*.jks`, `*.keystore`, `key.properties`, `signing_credentials.txt`, `*.apk`, `*.apks`, `*.aab`, or `android/local.properties`.
- **NEVER** print or echo keystore passwords or `GH_TOKEN`.
- Stage, verify no forbidden files are staged, commit with a clear message including the new version, and push to `main`:
  ```bash
  git status
  git add -A
  git commit -m "v1.0.1: <concise summary>"
  git push origin main
  ```

### f. Create matching GitHub Release & upload `Luna-release.apk`
Create a GitHub Release whose tag matches the semantic version in `pubspec.yaml` (e.g., `v1.0.1` for `1.0.1+2`) with concise release notes and attach the signed `Luna-release.apk` as a release asset:
```bash
gh release create v1.0.1 /home/antigravity/deliverables/Luna-release.apk \
  --repo Ironnim/Luna-app \
  --target main \
  --title "Luna v1.0.1" \
  --notes "<concise summary of changes, verification, and SHA-256>"
```
Confirm the release and uploaded APK asset are live, and share the direct GitHub Releases link with the user.

---

## Architecture Quick Reference
- `lib/main.dart` — App shell, `AnimatedTheme`, `LunaScrollBehavior` (`BouncingScrollPhysics`), floating `FrostedBottomNav`, lifecycle app lock.
- `lib/theme/luna_theme.dart` — 5 live-switching themes (Pink Coral default, Lavender & White, Soft Sage, Warm Peach, Midnight Plum OLED dark) & bubbly `26px` `LunaCard`.
- `lib/models/models.dart` — Calendar-safe UTC date helpers and immutable models.
- `lib/data/luna_database.dart` & `lib/data/app_state.dart` — Local SQLite (`luna_offline.db`) persistence & state controller.
- `lib/services/cycle_engine.dart` — Rolling weighted cycle prediction, irregular-cycle detection, Peak LH & 3-over-6 BBT thermal shift overrides, hormone curve math, and Pregnancy Naegele tracker.
- `lib/services/strip_analyzer.dart` — Pure-Dart on-device OPK strip analyzer (dye-absorption extraction, background whitening, C/T peak finding, T/C ratio, Low/High/Peak classification).
- `lib/services/security_service.dart` — Salted SHA-256 PIN lock + `local_auth` biometrics.
- `lib/services/notification_service.dart` — Local scheduled notifications (period, fertile window, daily BBT).
- `lib/widgets/luna_motion.dart` — `SquishTap`, `FrostedGlassContainer`, `LunaFadeSlideSwitcher`, `FrostedBottomNav`.
- `test/` — `cycle_engine_test.dart`, `strip_analyzer_test.dart`, `layout_smoke_test.dart` (`360x780` overflow checks).
