# Luna

A clean-room, **100% offline, ad-free** Android menstrual cycle, fertility (TTC), LH strip scanner, and pregnancy tracker built with Flutter and local SQLite storage.

- **Package ID:** `com.luna.cycletracker`
- **Privacy:** Zero `INTERNET` permission, no accounts, no telemetry, no ads, no cloud calls.
- **Tech Spec:** See [TECH_SPEC.md](TECH_SPEC.md).

## Key Features

- **Personalized Home Dashboard:** Time-aware greeting, 3-mode switcher (**Track Cycle**, **TTC**, **Pregnancy**), scrollable week strip with Cycle Day status dots, animated hormone curve with a breathing Cycle Day pulse marker, dynamic insights, and quick actions.
- **Interactive Calendar:** Vertical-scrolling monthly calendar highlighting logged periods, predicted periods, fertile window, and ovulation day, with one-tap **Edit Period** mode and bottom-sheet daily logs.
- **On-Device LH / OPK Strip Scanner:** Camera capture & gallery picker with guided strip overlay, pure-Dart pixel-intensity T/C ratio analyzer, manual C/T marker sliders, fine-tune ratio slider, automatic **Low (<0.50) / High (0.50–0.99) / Peak (≥1.00)** tagging, and strip comparison gallery.
- **Charts & Trends:** Dual-axis **BBT + LH Overlay** chart (`°C` / `°F` toggle) with automatic 3-over-6 coverline detection, plus cycle length & period duration history flagging irregular cycles.
- **5 Live-Switching Themes:** Pink Coral (default), Lavender & White, Soft Sage, Warm Peach, and Midnight Plum (OLED dark).
- **Motion & Tactile Polish:** Floating frosted-glass bottom navigation bar, spring `SquishTap` micro-interactions with haptics, `BouncingScrollPhysics`, and smooth mode/tab/theme transitions.
- **Privacy & Local Reminders:** Optional 4-digit salted SHA-256 PIN lock, biometric unlock (`local_auth`), and local scheduled notifications for period, fertile window, and daily BBT reminders.

## Local Development

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

### Release Signing
Place your private keystore outside the repository at `/home/antigravity/signing/key.properties` and `/home/antigravity/signing/luna-release-key.jks` (never commit keystores or passwords). If `key.properties` is absent, release builds fall back to the local debug signing config.
