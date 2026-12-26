# AGENTS.md — Rosava Build, Versioning & Release Rules

Permanent operating guide for any future Antigravity / coding-agent session working on **Rosava** (formerly Luna).

## Project Identity
- **App Name:** Rosava
- **Repository:** `https://github.com/Ironnim/rosava-period-tracker` (public, MIT license, default branch `main`)
- **Fixed Android Package ID (`applicationId`):** `com.luna.cycletracker` (**never change this ID** — changing it breaks in-place upgrades from Luna/older Rosava builds and wipes local SQLite cycle history!)
- **Privacy Guarantee:** 100% offline, zero accounts, zero telemetry, zero ads. Keep `<uses-permission android:name="android.permission.INTERNET" tools:node="remove" />` in `android/app/src/main/AndroidManifest.xml`.
- **Release Signing:** Persistent RSA 4096-bit keystore (`alias: luna-release`, cert SHA-256 `CA:54:74:4D:FB:03:5E:EE:F5:68:38:17:FD:60:F2:38:7D:A2:82:F0:AF:B8:70:49:FD:0D:6A:44:FD:63:B4:9A`, valid until May 12, 2054).
  - **GitHub Actions CI (primary release path):** Stored in repository secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`) and decoded temporarily by `.github/workflows/release.yml` into `android/app/luna-release-key.jks` + `android/key.properties`.
  - **Local VM fallback:** `/home/antigravity/signing/luna-release-key.jks` and `/home/antigravity/signing/key.properties`. (`android/app/build.gradle.kts` checks `android/key.properties` first, then `/home/antigravity/signing/key.properties`, and fails fast in CI if missing.)

---

## Mandatory Update & Automated Release Workflow

Every time an update or feature change is requested for Rosava, follow these steps **in order**:

### a. Pull latest `main`
```bash
git checkout main
git pull origin main
```
Confirm the working tree is clean before editing.

### b. Consult UI/UX Pro Max before UI changes, implement & verify
Before making any UI/UX, theme, layout, accessibility, or chart-styling change, consult the bundled **UI/UX Pro Max** skill in `.agents/skills/ui-ux-pro-max/` (use `SKILL.md`, `data/stacks/flutter.csv`, and `python3 .agents/skills/ui-ux-pro-max/scripts/search.py "<query>" --domain ux`). Maintain Android **48dp minimum touch targets**, **WCAG AA contrast (≥ 4.5:1 for normal text)**, clean wrapping across `en`, `fr`, `hi`, and `gu`, and the fixed 4-color semantic graph palette (`#F0627D`, `#26A69A`, `#6C7BFF`, `#F2A65A`).

Apply the requested changes cleanly, preserve the offline-only architecture and existing visual/motion design (`LunaPalette`, `LunaChartColors`, `SquishTap`, `FrostedGlassContainer`, `LunaAmbientBackground`, `BouncingScrollPhysics`), add or update unit/layout/E2E tests for changed behavior, and run:
```bash
flutter analyze --no-fatal-infos
flutter test -r expanded
```
Fix all analyzer errors/warnings and test failures before continuing.

### c. Bump version & Android build number in `pubspec.yaml`
Increment **both** the semantic version and the integer build number (`+N`) in `pubspec.yaml`:
- Patch / bugfix / polish: `2.0.0+8` → `2.0.1+9`
- Minor / new feature: `2.0.0+8` → `2.1.0+9`
- Major / breaking change: `2.0.0+8` → `3.0.0+9`

Never reuse a previous build number (`versionCode`), or Android will refuse to install the update over an existing installation.

### d. Commit and push all source changes to `main`
- **NEVER** commit `./signing/`, `android/key.properties`, `android/app/*.jks`, `build/`, `.dart_tool/`, `./reference_apks/`, `./deliverables/`, `*.jks`, `*.keystore`, `key.properties`, `signing_credentials.txt`, `*.apk`, `*.apks`, `*.aab`, or `android/local.properties`.
- **NEVER** print or echo keystore passwords or `GH_TOKEN`.
- Stage, verify no forbidden files are staged, commit with a clear message including the new version, and push to `main`:
  ```bash
  git status
  git add -A
  git commit -m "v2.0.1: <concise summary>"
  git push origin main
  ```

### e. Push the matching `vX.Y.Z` tag — GitHub Actions handles the release APK!
**Skip manual binary uploads to `uploads.github.com`** (the remote VM's GitHub proxy blocks `uploads.github.com`). Simply push a tag matching the semantic version in `pubspec.yaml`:
```bash
git tag v2.0.1
git push origin v2.0.1
```
This automatically triggers `.github/workflows/release.yml`, which:
1. Sets up Java 21 and Flutter (`stable`, cached).
2. Decodes the 4 repository signing secrets into ephemeral `android/app/luna-release-key.jks` and `android/key.properties`.
3. Runs `flutter pub get`, `flutter test -r expanded`, and `flutter build apk --release`.
4. Verifies the APK signature matches the persistent cert SHA-256 and confirms zero `INTERNET` permission.
5. Publishes the matching GitHub Release with `generate_release_notes: true` and attaches **`Rosava-release.apk`**.
6. Cleans up ephemeral signing files (`if: always()`).

Monitor the workflow with `gh run list --repo Ironnim/rosava-period-tracker --limit 5` / `gh run watch <run-id> --repo Ironnim/rosava-period-tracker` and share the live GitHub Releases link once complete.

*(If you ever need to build a local release APK manually and `./signing/luna-release-key.jks` is missing in a fresh cloud session, pause and ask the user to upload their backed-up keystore and credentials before building so the signature never changes.)*

---

## Architecture Quick Reference
- `lib/main.dart` — App shell, `AnimatedTheme`, `LunaScrollBehavior` (`BouncingScrollPhysics`), `LunaAmbientBackground`, floating `FrostedBottomNav`, cold-start skeleton, storage error snackbars, lifecycle app lock.
- `lib/theme/luna_theme.dart` — 5 live-switching themes (Pink Coral default, Lavender & White, Soft Sage, Warm Peach, Midnight Plum OLED dark) & fixed 4-color semantic chart palette with WCAG AA ink helpers.
- `lib/models/models.dart` — Calendar-safe UTC date helpers and immutable models.
- `lib/data/luna_database.dart` & `lib/data/app_state.dart` — Local SQLite (`luna_offline.db` v3, preserved across rebrand) with parameterized queries, atomic `replaceAllData` restore, and optimistic updates with rollback.
- `lib/services/backup_service.dart` — Local versioned JSON export (`rosava_backup_YYYY-MM-DD.json`) & validated restore (backwards-compatible with legacy `luna_backup_*.json`).
- `lib/services/cycle_engine.dart` — Rolling weighted cycle prediction, irregular-cycle detection, Peak LH & 3-over-6 BBT thermal shift overrides, hormone curve math, pattern spotting, and Pregnancy Naegele tracker.
- `lib/services/strip_analyzer.dart` — Pure-Dart on-device OPK strip analyzer + lossy WebP compression (`maxWidth: 1080`, `quality: 82`).
- `lib/services/security_service.dart` — Salted SHA-256 PIN lock + `local_auth` biometrics.
- `lib/services/notification_service.dart` — Local scheduled notifications (period, restock, fertile window, daily BBT, product change timer).
- `lib/widgets/luna_motion.dart` & `lib/widgets/luna_empty_state.dart` — Reduced-motion-aware transitions, `SquishTap`, `FrostedBottomNav`, `LunaEmptyState`, and `LunaColdStartSkeleton`.
- `docs/index.html` — SEO-optimized GitHub Pages landing site (Midnight Plum + Coral-Pink `#F0627D`).
- `test/` — `cycle_engine_test.dart`, `strip_analyzer_test.dart`, `l10n_test.dart`, `layout_smoke_test.dart`, `e2e_flows_test.dart`.
