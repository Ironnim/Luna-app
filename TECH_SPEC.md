# Luna — Clean-Room Technical Specification (`TECH_SPEC.md`)

> **Scope & Clean-Room Notice:** This specification documents high-level architectural findings, on-device signal-processing concepts, domain data structures, and server-side vs. local-first boundaries observed from static inspection of the two reference split-APK bundles (`Premom.apks` v1.118.0 and `Flo.apks` v10.13.0) using `morluto/rea` (`rea-agents`), `readelf`, `strings`, and targeted `jadx` inspection. **Luna** is implemented 100% from scratch with original code, assets, formulas, and UI design—no proprietary code, ML weights, artwork, or network endpoints are reused.

---

## 1. Reference Bundle Inspection Summary

### Tooling Used
- **`morluto/rea` (`rea-agents` CLI):** `identify-flutter-build` on `Premom`'s `split_config.arm64_v8a.apk` confirmed a Flutter AOT build (`Dart 3.12.2 stable`, `android_arm64`, snapshot hash `ace654289f5abc240509fc941453ebc5`, engine build ID `495e71106a82e63b2cc8fee291b7759b06561706`). Note: `decode-android-resources` on `base.apk` returned empty metadata fields under the current CLI wrapper; manifest badging and resource structure were cross-checked directly via Android SDK `aapt`.
- **Native & DEX Inspection:** `aapt dump badging`, `readelf -Ws`, `strings`, Python `zipfile`/`sqlite3`, and targeted `jadx --single-class` on `TestStripAnalyzer` (Premom's JNI bridge contract).

### Premom (`premom.eh.com.ehpremomapp` v1.118.0, split APKs: `base.apk` + `arm64_v8a` + `en` + `xxhdpi`)
1. **Architecture:** Flutter UI (`libflutter.so`, `libapp.so`) integrated with native C++/JNI computer vision libraries (`libopencv_java4.so`, `libpaddle_light_api_shared.so`, `libtest-strip-detector-v2.so`, `libtest-strip-analyzer.so`).
2. **LH / OPK Strip Scanning Pipeline (observed JNI & native symbols):**
   - **Frame ingestion & orientation:** `TestStripDetectorPaddle.yuv2argbAndRotate90` converts live camera YUV preview frames to ARGB.
   - **Strip localization:** Paddle Lite detector (`Detect_Strip`) locates a 4-corner quadrilateral (`DetectResult` with 4 `Point` vertices) and measures crop sharpness (`cut strip sharpness`).
   - **Geometric rectification & enhancement:** OpenCV (`Canny`, `HoughLinesP`, `getRotationMatrix2D`, `warpAffine`, `GaussianBlur`, `threshold`, `adaptiveThreshold`) straightens the strip, verifies minimum dimensions (`>= 16 px`) and aspect ratio (`4..35`), handles 180° orientation (`rotated180`), and applies contrast enhancement (`TestStripAnalyzer.enhancement`).
   - **Line detection & valley finding:** `Locate_READ` (`ctLinePredict`) locates Control (C) and Test (T) line axes along the strip (`C line axi`, `nTPosi`) and evaluates intensity profiles using peak/valley analysis (`IsPeakValley`).
   - **Manual adjustment fallback:** `analyseByFileWithPosition(path, cPos, tPos)` returns `AnalyzeManual` so users can manually reposition C/T lines when lighting is poor or lines are faint.
   - **Ratio & classification:** Outputs a floating-point T/C ratio (`strip ratio`) mapped to Low, High, and Peak surge categories.
3. **Home Hormone Curve & BBT Charting:**
   - Smooth phase curve (`HormoneEducationCycleCurvePainter`) visualizes menstrual → follicular → ovulatory LH peak → luteal dynamics.
   - BBT charting (`ChartCoverLineF`, `ChartCoverLinePlotPoints`, `processBbtChartData`) renders temperature points against a computed coverline to highlight the biphasic post-ovulation thermal shift.
   - Structured daily log taxonomy: Cervical Mucus (Dry, Sticky, Creamy, Watery, Egg White), OPK results, HCG, Intimacy, Bleeding/Flow, and Symptoms.

### Flo (`org.iggymedia.periodtracker` v10.13.0, split APKs: `base.apk` + `arm64_v8a` + `xxhdpi`)
1. **Architecture:** Native Android/Kotlin with Realm local database (`librealm-jni.so`), Rive (`librive-android.so`), Yoga (`libyoga.so`), Room billing cache (`CachedProduct`, `ProductMetadata`), and Health Connect integration declarations.
2. **Cycle Predictions & Calendar Structure:**
   - **Calendar repositories:** `MonthlyCalendarRepository`, `YearlyCalendarRepository`, and `RangeCalendarModel` model per-day state objects (`CalendarDay` with color/gradient/background/mask metadata) separately from raw cycle logs so rendering stays smooth.
   - **Week strip & Period Editor:** `GetWeekDayUseCase`, `SemicircleDayState`, and `PeriodEditor` support one-tap period date editing that invalidates and recomputes downstream forecasts.
   - **Prediction engine:** Combines `LocalEstimations` on-device computation with server-assisted BFF hydration (`BffCalendarInitializerGlobalObserver`, `RetryCalendarRequestsUseCase`), gated by `ShouldShowPredictionsUseCase` and `PredictionInsightFinder`.
3. **Symptom Logging & Life-Stage Modes:**
   - Modular bottom-sheet picker (`SymptomsLogPanelViewController`, `SymptomsPanelPreferences`, `SymptomsSectionsPreferences`) supports fast chip-based logging and frequency/score charts (`SymptomsScoreChartBar`).
   - Mode switching (`core/base/feature/pregnancy/`: `CompletedWeeks`, `CurrentWeeks`, `PregnancyFacade`, `PregnancyFinishChangeUserPurposeUseCase`) cleanly swaps dashboard goals and calculations between cycle tracking, TTC, and pregnancy.

---

## 2. Server-Side Dependencies vs. Luna's 100% Local-First Replacements

| Observed Remote / Commercial Feature | Premom / Flo Dependency | Luna 100% Offline Replacement |
| --- | --- | --- |
| Account sync, cloud DB, BFF calendar API | Retrofit, GraphQL, BFF observers, Realm cloud | **Local SQLite (`sqflite`)** single-device database with zero network permissions (`INTERNET` omitted from release manifest) |
| Subscriptions, paywalls, billing promos | Play Billing, Stripe, `html-promo/` configs, `default_product_db.db` | **None** — 100% unlocked, free, ad-free, zero paywalls |
| Telemetry, attribution, crash reporting | Firebase, Crashlytics, Sentry, AppsFlyer, Adjust, Singular, Amplitude | **None** — zero analytics, zero trackers |
| AI chat & telehealth | `ask_ai.json`, WebRTC/Jingle (`libjingle_peerconnection_so.so`) | **On-device rule-based insight engine** computing cycle averages, variability, fertile countdowns, and phase tips locally |
| Cloud/ML strip vision (`Paddle Lite` `.nb` models) | Proprietary `logofeature.nb` & `detect_CT.nb` + `libopencv_java4.so` | **Pure-Dart on-device image luminance/color-absorption analyzer** (`image` package) with guided rectangular camera/gallery overlay, background whitening, C/T valley detection, automatic T/C ratio math, and interactive manual fine-tune slider + C/T position handles |
| Bluetooth thermometer / 4-in-1 reader | BLE scan/connect permissions & device firmware updates | **Fast local BBT & OPK entry** with °C/°F unit conversion and instant chart recalculation |
| Health Connect cloud bridges | 25+ Health Connect read/write permissions | **Self-contained local storage** with minimal Android permissions (`CAMERA`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_BIOMETRIC`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`) |

---

## 3. Luna Clean-Room Architecture & Algorithms

### Technology Choice
- **Flutter 3.50.0 (Dart 3.14.0):** Preinstalled and battle-tested in this environment with Android SDK 34/35/36, producing a fast, self-contained ARM/universal release APK with silky 60fps `CustomPainter` SVG-style curves, dual-axis charts, bottom-sheet modals, and zero JS runtime overhead.

### Data Model (Local SQLite: `luna_offline.db`)
1. `user_profile` (singleton row): `id`, `display_name`, `mode` (`trackCycle` | `ttc` | `pregnancy`), `theme_id` (`pinkCoral` | `lavender` | `softSage` | `warmPeach` | `midnightPlum`), `temp_unit` (`C` | `F`), `default_cycle_length` (28), `default_period_length` (5), `default_luteal_length` (14), `lmp_date`, `due_date`, `onboarding_done`, `pin_hash`, `pin_salt`, `biometric_enabled`, `reminder_period_enabled`, `reminder_period_days_before`, `reminder_fertile_enabled`, `reminder_bbt_enabled`, `reminder_bbt_hour`, `reminder_bbt_minute`.
2. `period_days`: `date` (`YYYY-MM-DD`, PK), `flow` (`spotting` | `light` | `medium` | `heavy`).
3. `daily_logs`: `date` (`YYYY-MM-DD`, PK), `flow`, `cervical_mucus`, `symptoms_json`, `moods_json`, `intimacy`, `bbt_celsius` (always stored internally in °C for consistency), `notes`, `updated_at`.
4. `lh_tests`: `id` (PK autoincrement), `date`, `recorded_at`, `image_path` (app-private local directory), `tc_ratio` (REAL), `auto_ratio` (REAL), `control_intensity` (REAL), `test_intensity` (REAL), `c_position` (0.0–1.0), `t_position` (0.0–1.0), `tag` (`low` | `high` | `peak`), `notes`.

### Cycle Prediction Engine (`CycleEngine`)
1. **Period Grouping:** Sorts logged `period_days`, merging contiguous dates (gap ≤ 1 day; bridging 1-day missing gaps optional if same cycle) into distinct `CyclePeriod` spans. Ignores isolated `spotting` alone unless marked as a period start.
2. **Rolling Averages & Irregular-Cycle Adjustment:**
   - Computes cycle lengths between consecutive period start dates, filtering extreme non-physiological outliers (keeping `18–60` days for baseline statistics, while flagging any cycle `< 21` or `> 35` days or cycle-length std dev `>= 7` days / range `>= 9` days as **irregular**).
   - Uses a **recency-weighted rolling average** across up to the last 6 completed cycles (newer cycles receive higher linear weights `1..n`), falling back to `user_profile.default_cycle_length` when no completed cycle exists.
   - Uses the average of up to the last 6 period durations (clamped to `2–10` days).
   - If cycles are irregular, widens the predicted fertile window buffer (±1 day) and surfaces a clear variability insight banner.
3. **Ovulation Estimation with Local Biological Overrides:**
   - **Baseline:** `predictedNextPeriodStart - defaultLutealLength` (14 days default, adjusted if historical confirmed ovulation gives a personal luteal average clamped to `10–17` days).
   - **Override 1 — Peak LH Surge (highest priority for timing):** For a cycle with an LH test tagged `peak` (`ratio >= 1.0`), estimates ovulation at **`peakDate + 1 day`** (typical 24–36 hr LH-to-ovulation interval), updating fertile window (`ovulation - 5` to `ovulation + 1`) and predicted next period (`ovulation + lutealLength`).
   - **Override 2 — BBT Thermal Shift (retrospective confirmation):** Implements the standard **3-over-6 symptothermal rule** in °C: locates 3 consecutive temperatures that are each ≥ `0.1 °C` above the highest of the preceding 6 temperatures (with the 3rd temperature ≥ `0.2 °C` above the baseline coverline, where `coverline = max(preceding 6) + 0.05 °C`). Marks the day before the shift as confirmed ovulation (`shiftStart - 1 day`).
   - When both Peak LH and BBT shift exist within 4 days, confirms ovulation with high confidence and uses the peak-aligned day.
4. **Hormone Curve Model:** Smooth piecewise-interpolated physiological curves for Estrogen (E2), LH (sharp surge centered on ovulation day − 0.5), Progesterone (PdG rising post-ovulation in luteal phase), and FSH baseline, mapped dynamically to the current cycle's actual/predicted length and ovulation day.
5. **Pregnancy Mode Engine:** Uses `dueDate` if explicitly set, or `lmpDate + 280 days` (Naegele's rule), computing gestational age (`weeks + days`, clamped `0..42w`), trimester (`1st: 0–13w`, `2nd: 14–27w`, `3rd: 28w+`), days remaining, and progress percentage.

### On-Device LH Strip Analyzer (`StripAnalyzer`)
1. **Image Normalization & ROI Crop:** Decodes photo bytes (camera capture or gallery pick), auto-rotates via EXIF orientation, and crops to the strip guide region (aspect-normalized horizontal strip rectangle with Control line on the left/right reference half and Test line on the sample half).
2. **Background Illumination Compensation & Color Signal Extraction:**
   - Converts each pixel to a **chrominance/dye-absorption score** favoring pink/magenta/red lateral-flow test dye:
     `absorption = (backgroundRef - min(G, B))` normalized with perceptual darkness relative to the local white strip background (estimated from the 85th–92nd percentile brightness rows/columns of the strip pad, compensating for dim or warm indoor lighting).
   - Projects a 1D intensity profile perpendicular to the strip axis (averaging across the center 50% width band to eliminate edge shadows and glare).
   - Applies a gentle 3-tap/5-tap smoothing kernel and subtracts a rolling baseline (white-pad trend) so uneven illumination gradients do not skew T vs. C.
3. **Automatic C/T Peak Finding & T/C Ratio:**
   - Searches the Control zone (default `0.15–0.48` or higher-intensity anchor side) for the dominant peak `C`, then searches the Test zone (offset cleanly from `C`, `0.52–0.88`) for the local maximum `T` (automatically flipping orientation if the right peak is stronger and no prior Peak tag is expected, with manual C/T swap/position controls).
   - Integrates peak prominence (`mean` over a narrow band centered on the peak minus local baseline), producing:
     `ratio = clamp(testIntensity / max(controlIntensity, epsilon), 0.0, 3.0)` (rounded to 2 decimals).
   - If the user drags the **manual fine-tune slider**, `tc_ratio` updates immediately and re-tags while preserving `auto_ratio` for transparency.
4. **Threshold Classification:**
   - **Low:** `ratio < 0.50`
   - **High:** `0.50 <= ratio < 1.00`
   - **Peak:** `ratio >= 1.00`

### Visual Design & Theme System
- 5 live-switching themes persisted in SQLite:
  1. **Pink Coral** (Default — Flo-inspired blush `#FFF6F8`, primary `#F25C78`, crisp white `18px` cards)
  2. **Lavender & White** (Premom-inspired `#F5F2FF`, fertile purple `#7C4DFF`)
  3. **Soft Sage** (Botanical `#F3F7F4`, sage green `#4E8A6E`, cream cards)
  4. **Warm Peach** (Sunset `#FFF7F2`, coral-peach `#EB7A53`, warm cream)
  5. **Midnight Plum** (OLED dark `#0D0A12`, elevated `#191322`, soft rose `#F47C98` & violet `#A78BFA`)

### Privacy & Local Notifications
- **App Lock:** Optional 4-digit PIN hashed with a per-user random salt via SHA-256 (`crypto`), plus optional Biometric unlock (`local_auth`). Locks on cold launch and when resuming from background.
- **Smart Local Reminders:** Toggleable `flutter_local_notifications` + `timezone` scheduled locally for:
  - Upcoming period (`N` days before predicted start)
  - Fertile window start
  - Daily BBT reminder at user-selected hour/minute
- **Security hardening:** Remove `android.permission.INTERNET` from main `AndroidManifest.xml` (verify no network calls exist anywhere in Luna's Dart code).
