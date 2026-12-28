// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Rosava';

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navCharts => 'Charts';

  @override
  String get navTests => 'Tests';

  @override
  String get navSettings => 'Settings';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get nightModeToggleTooltip => 'Toggle Night Mode';

  @override
  String get switchMode => 'Switch';

  @override
  String get chooseFocusTitle => 'Choose your focus';

  @override
  String get chooseFocusSubtitle =>
      'Your dashboard, charts, and tips adapt instantly.';

  @override
  String get modeTrackTitle => 'Track Cycle';

  @override
  String get modeTrackDesc => 'Period countdown, cycle trends & daily logs';

  @override
  String get modeTtcTitle => 'Trying to Conceive (TTC)';

  @override
  String get modeTtcDesc => 'LH strip scanner, BBT shift & peak fertility';

  @override
  String get modePregnancyTitle => 'Pregnancy';

  @override
  String get modePregnancyDesc =>
      'Weekly growth, trimesters & due-date tracker';

  @override
  String get curveTitle => 'Cycle & Hormone Curve';

  @override
  String get curveTitleTtc => 'LH & Hormone Curve';

  @override
  String curveSubtitle(String phase, int days) {
    return '$phase · $days-day cycle';
  }

  @override
  String get legendPeriod => 'Period';

  @override
  String get legendEstrogen => 'Estrogen';

  @override
  String get legendFertile => 'Fertile Window';

  @override
  String get legendOvulation => 'Ovulation';

  @override
  String get legendLhPeak => 'LH Peak';

  @override
  String get legendProgesterone => 'Progesterone';

  @override
  String get legendPredicted => 'Predicted';

  @override
  String dayPill(int day) {
    return 'Day $day';
  }

  @override
  String get phasePeriod => 'Period';

  @override
  String get phaseFollicular => 'Follicular';

  @override
  String get phaseFertile => 'Fertile Window';

  @override
  String get phaseOvulation => 'Ovulation Day';

  @override
  String get phaseLuteal => 'Luteal Phase';

  @override
  String get axisFoll => 'Foll.';

  @override
  String get axisLuteal => 'Luteal';

  @override
  String insightPeriodDay(int day) {
    return 'Period Day $day';
  }

  @override
  String insightPeriodSub(String date) {
    return 'Rest, hydrate, and log flow changes anytime. Next ovulation est. $date.';
  }

  @override
  String get insightOvulation => 'Ovulation Day';

  @override
  String get insightOvulationTtc => 'Peak Fertility · Ovulation Day';

  @override
  String insightOvulationSub(String date) {
    return 'Peak chance day. Predicted next period: $date.';
  }

  @override
  String insightDaysToOvulation(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Days',
      one: 'Day',
    );
    return '$days $_temp0 to Ovulation';
  }

  @override
  String get insightFertileActive => 'Fertile Window Active';

  @override
  String insightFertileSub(String start, String end) {
    return 'You are in your fertile window ($start–$end).';
  }

  @override
  String get insightFertileTtcSub =>
      'Scan LH strips morning & afternoon to catch your surge peak.';

  @override
  String insightFollicularSub(String date) {
    return 'Estimated fertile window opens $date.';
  }

  @override
  String insightPeriodInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Days',
      one: 'Day',
    );
    return 'Period in $days $_temp0';
  }

  @override
  String get insightPeriodExpectedSoon => 'Period Expected Soon';

  @override
  String insightLutealSub(int cycle, int period) {
    return 'Cycle average: ${cycle}d · Period avg: ${period}d.';
  }

  @override
  String get irregularBadge => 'Irregular';

  @override
  String irregularBufferNote(String note) {
    return '$note · Fertile buffer widened (±1d)';
  }

  @override
  String get ovSourceConfirmed => 'Ovulation confirmed by Peak LH + BBT shift';

  @override
  String get ovSourceLh => 'Adjusted from Peak LH strip';

  @override
  String get ovSourceBbt => 'Adjusted from BBT 3-over-6 thermal shift';

  @override
  String ovSourcePredicted(int cycle, int period) {
    return 'Rolling avg: ${cycle}d cycle · ${period}d period';
  }

  @override
  String get nowWhatHeader => 'Now What?';

  @override
  String get whatDoesThisMean => 'What does this mean? →';

  @override
  String get learnMoreHormones => 'What your hormones are doing';

  @override
  String get learnMoreSymptoms => 'Why common symptoms happen';

  @override
  String get learnMoreNormal => 'What\'s typical & normal';

  @override
  String get gotItButton => 'Got it';

  @override
  String get phasePeriodSummary =>
      'Your uterus is shedding its lining and hormone levels are at their calmest baseline.';

  @override
  String get phasePeriodTip1 =>
      'Prioritize warm drinks, iron-rich foods, and gentle movement.';

  @override
  String get phasePeriodTip2 =>
      'Log flow intensity daily so Rosava refines your usual period length.';

  @override
  String get phasePeriodHormones =>
      'Estrogen and progesterone dip low at the start of Cycle Day 1, triggering bleeding. By days 3–5, FSH quietly nudges new follicles to begin growing.';

  @override
  String get phasePeriodSymptoms =>
      'Mild prostaglandins cause uterine contractions (cramps), lower backache, or fatigue, especially during the heaviest first 1–2 days.';

  @override
  String get phasePeriodNormal =>
      'Periods typically last 2–7 days with heavier flow early on and lighter spotting as they wrap up. Severe pain that disrupts daily life is worth checking with a clinician.';

  @override
  String get phaseFollicularSummary =>
      'Rising estrogen helps your energy, focus, and mood bounce back cleanly after your period.';

  @override
  String get phaseFollicularTip1 =>
      'Great window for higher-intensity workouts, planning, and socializing.';

  @override
  String get phaseFollicularTip2 =>
      'Watch cervical mucus shift from dry toward creamy or watery.';

  @override
  String get phaseFollicularHormones =>
      'Estrogen climbs steadily to rebuild the uterine lining while FSH matures a dominant follicle inside the ovary.';

  @override
  String get phaseFollicularSymptoms =>
      'Skin often clears and bloating eases. You may feel lighter, more rested, and notice growing hydration.';

  @override
  String get phaseFollicularNormal =>
      'The follicular phase varies most from person to person (typically 10–20 days), which is why cycle lengths shift when life changes.';

  @override
  String get phaseOvulationSummary =>
      'Estrogen peaks and an LH surge signals your ovary to release an egg—your most fertile days.';

  @override
  String get phaseOvulationTip1 =>
      'In TTC mode, scan LH strips 1–2 times daily to catch the surge peak.';

  @override
  String get phaseOvulationTip2 =>
      'Log watery or egg-white cervical mucus to confirm fertile timing.';

  @override
  String get phaseOvulationHormones =>
      'Peak estrogen triggers a sharp luteinizing hormone (LH) spike, releasing an egg roughly 24–36 hours later.';

  @override
  String get phaseOvulationSymptoms =>
      'Higher libido, clearer stretchy mucus, tender breasts, or a brief one-sided twinge (mittelschmerz) can show up.';

  @override
  String get phaseOvulationNormal =>
      'The egg stays viable for about 12–24 hours, while sperm can live up to 5 days—making the 5 days before plus ovulation day your fertile window.';

  @override
  String get phaseLutealSummary =>
      'Progesterone rises to support calm rest and steadier temperatures before the next cycle.';

  @override
  String get phaseLutealTip1 =>
      'Favor steady meals, magnesium-rich snacks, and consistent bedtime.';

  @override
  String get phaseLutealTip2 =>
      'Track cramps, headaches, or mood shifts to spot pre-period patterns.';

  @override
  String get phaseLutealHormones =>
      'After ovulation, the follicle forms the corpus luteum and releases progesterone, raising resting body temperature (BBT) slightly.';

  @override
  String get phaseLutealSymptoms =>
      'Bloating, cravings, breast tenderness, and mood sensitivity appear as progesterone climbs and then drops if no pregnancy begins.';

  @override
  String get phaseLutealNormal =>
      'A healthy luteal phase is typically 10–16 days and fairly consistent per person. Tracking BBT reveals the post-ovulation thermal shift.';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get logPeriod => 'Log Period';

  @override
  String startPeriodSubtitle(int days) {
    return 'Start period · marks $days usual days';
  }

  @override
  String activePeriodTitle(int day, int total) {
    return 'Period · Day $day of $total';
  }

  @override
  String get activePeriodTapHint => 'Tap to log today\'s flow & symptoms';

  @override
  String get noBleedingEnded => 'No Bleeding / Ended';

  @override
  String get stillBleedingTitle => 'Still Bleeding? +1 Day';

  @override
  String stillBleedingSubtitle(String date, int day) {
    return 'Adds just $date (Day $day)';
  }

  @override
  String get scanLhShort => 'Scan LH';

  @override
  String get logBbtShort => 'Log BBT';

  @override
  String get dailyLogsShort => 'Daily Logs';

  @override
  String get autoTcRatio => 'Auto T/C';

  @override
  String lastTc(String ratio) {
    return 'Last $ratio';
  }

  @override
  String get morningTemp => 'Morning temp';

  @override
  String get editEntries => 'Edit entries';

  @override
  String get flowCmMood => 'Flow, CM, mood';

  @override
  String get intimacyNotes => 'Intimacy & Notes';

  @override
  String loggedIntimacy(String label) {
    return 'Logged: $label';
  }

  @override
  String tapToLogIntimacy(String date) {
    return 'Tap to log intimacy for $date';
  }

  @override
  String latestLhStrip(String tag) {
    return 'Latest LH Strip · $tag';
  }

  @override
  String latestLhStripSub(String ratio, String date) {
    return 'T/C $ratio on $date';
  }

  @override
  String get compare => 'Compare';

  @override
  String get timerChipLabel => 'Timer';

  @override
  String timerActiveLabel(String remaining) {
    return 'Timer · $remaining';
  }

  @override
  String get timerSheetTitle => 'Product Change Timer';

  @override
  String get timerSheetSubtitle =>
      'Private local notification to change your pad, tampon, or cup.';

  @override
  String timerHoursOption(int hours) {
    return '$hours hours';
  }

  @override
  String get timerCancel => 'Cancel active timer';

  @override
  String timerStartedSnack(int hours) {
    return 'Reminder set for ${hours}h from now.';
  }

  @override
  String get timerCanceledSnack => 'Product change timer canceled.';

  @override
  String get timerNotifTitle => 'Rosava · Time to refresh';

  @override
  String timerNotifBody(int hours) {
    return 'Friendly reminder: it has been $hours hours—check or change your pad, tampon, or cup.';
  }

  @override
  String get restockNotifTitle => 'Rosava · Restock your bag';

  @override
  String get restockNotifBody =>
      'Period likely in 2 days — keep supplies handy.';

  @override
  String get periodNotifTitle => 'Rosava · Period reminder';

  @override
  String periodNotifBody(int days) {
    return 'Your period is estimated to start in $days days.';
  }

  @override
  String get fertileNotifTitle => 'Rosava · Fertile window';

  @override
  String get fertileNotifBody => 'Your estimated fertile window begins today.';

  @override
  String get bbtNotifTitle => 'Rosava · Morning BBT check';

  @override
  String get bbtNotifBody =>
      'Log your basal body temperature before getting out of bed.';

  @override
  String get chartsTitle => 'Charts & Trends';

  @override
  String get chartsSubtitle => 'BBT shift, LH surge & cycle history';

  @override
  String get bbtLhOverlay => 'BBT + LH Overlay';

  @override
  String coverlineDetected(String temp) {
    return 'Coverline $temp · Shift detected';
  }

  @override
  String get coverlineHint =>
      '3-over-6 rule detects thermal shift automatically';

  @override
  String get keyCoverlineShift => 'Coverline / Shift';

  @override
  String get keyLhPeak => 'LH Peak (≥1.0)';

  @override
  String get keyLhHigh => 'LH High (0.5–0.99)';

  @override
  String get avgCycle => 'Avg Cycle';

  @override
  String get avgPeriod => 'Avg Period';

  @override
  String get irregularLabel => 'Irregular';

  @override
  String get flaggedLabel => 'Flagged';

  @override
  String get regularLabel => 'Regular';

  @override
  String lutealApprox(int days) {
    return 'Luteal ~${days}d';
  }

  @override
  String get cycleHistoryTitle => 'Cycle Length & Period History';

  @override
  String get cycleHistorySubtitle =>
      'Shaded band marks typical 21–35 day range. \"!\" flags irregular cycles.';

  @override
  String get recentCyclesTitle => 'Recent Cycles';

  @override
  String cycleFlowSummary(int cycle, int period) {
    return '${cycle}d · ${period}d flow';
  }

  @override
  String get cyclePatternsTitle => 'Cycle Patterns';

  @override
  String get cyclePatternsEmpty =>
      'Keep logging daily symptoms across a couple of cycles and Rosava will highlight gentle patterns here.';

  @override
  String patternPrePeriod(String symptoms, int count, int total) {
    return '$symptoms often appear 1–2 days before your period ($count of $total cycles).';
  }

  @override
  String patternPeriodLength(int days) {
    return 'Your period typically lasts $days days across recent cycles.';
  }

  @override
  String patternOvulationTiming(int day) {
    return 'Your fertile signs tend to cluster around Cycle Day $day.';
  }

  @override
  String patternSteady(int days) {
    return 'Your recent cycle lengths have stayed steady around $days days.';
  }

  @override
  String get reflectionTitle => 'Why is this different?';

  @override
  String reflectionPrompt(int actual, int usual) {
    return 'This cycle (${actual}d) looks different from your usual $usual-day pattern — could stress, travel, sleep changes, or illness be a factor?';
  }

  @override
  String reflectionPeriodPrompt(int actual, int usual) {
    return 'This period (${actual}d) looks different from your usual $usual-day pattern — could stress, travel, sleep changes, or illness be a factor?';
  }

  @override
  String get reflectionTagStress => 'Stress';

  @override
  String get reflectionTagTravel => 'Travel';

  @override
  String get reflectionTagSleep => 'Sleep changes';

  @override
  String get reflectionTagIllness => 'Illness';

  @override
  String get reflectionTagRoutine => 'Routine shift';

  @override
  String get reflectionSaved => 'Saved to this cycle\'s note';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarEditHint => 'Tap days to add or remove period dates';

  @override
  String get calendarViewHint => 'Tap any day to view or edit logs';

  @override
  String get editPeriod => 'Edit Period';

  @override
  String get done => 'Done';

  @override
  String get testsTitle => 'LH Strip Scanner';

  @override
  String get testsSubtitle =>
      '100% on-device T/C pixel-intensity analyzer · Low / High / Peak';

  @override
  String get alignStripHint => 'Align horizontal strip inside the frame';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get manualTcEntry => 'Enter manual T/C reading';

  @override
  String get stripGalleryTitle => 'Strip Comparison Gallery';

  @override
  String savedCount(int count) {
    return '$count saved';
  }

  @override
  String get noLhTests => 'No LH tests yet';

  @override
  String get noLhTestsSub =>
      'Low (<0.50) · High (0.50–0.99) · Peak (≥1.00)\nA Peak test automatically updates your ovulation day.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Personalize language, themes, privacy & reminders';

  @override
  String get profileAndMode => 'Profile & Mode';

  @override
  String get displayName => 'Display Name';

  @override
  String get displayNameUnset => 'Not set (generic greeting)';

  @override
  String get estimatedDueDate => 'Estimated Due Date';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle => 'Switch language instantly · saved locally';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle =>
      'Instant live theme switching, saved locally';

  @override
  String get useFahrenheit => 'Use Fahrenheit (°F)';

  @override
  String get showingF => 'Currently showing °F';

  @override
  String get showingC => 'Currently showing °C';

  @override
  String get cycleDefaultsTitle => 'Cycle Defaults';

  @override
  String get cycleLengthLabel => 'Cycle length';

  @override
  String get periodLengthLabel => 'Period length';

  @override
  String get lutealPhaseLabel => 'Luteal phase';

  @override
  String daysUnit(int days) {
    return '$days days';
  }

  @override
  String get privacyTitle => 'Privacy & App Lock';

  @override
  String get pinEnabled => 'PIN Lock enabled';

  @override
  String get setPin => 'Set 4-Digit PIN';

  @override
  String get pinEnabledSub => 'Tap to change or remove PIN';

  @override
  String get pinDisabledSub => 'Protect Rosava on launch';

  @override
  String get biometricUnlock => 'Biometric Unlock';

  @override
  String get biometricSub => 'Fingerprint / Face unlock on launch';

  @override
  String get remindersTitle => 'Smart Local Reminders';

  @override
  String get remindersSubtitle => 'Scheduled privately on your device';

  @override
  String get reminderRestockTitle => 'Restock your bag';

  @override
  String get reminderRestockSub => 'Gentle heads-up 2 days before your period';

  @override
  String get reminderPeriodTitle => 'Upcoming Period';

  @override
  String reminderPeriodSub(int days) {
    return '$days days before estimated start';
  }

  @override
  String get reminderFertileTitle => 'Fertile Window Start';

  @override
  String get reminderFertileSub => 'Alert when fertile window begins';

  @override
  String get reminderBbtTitle => 'Daily BBT Logging';

  @override
  String reminderBbtSub(String time) {
    return 'Every morning at $time';
  }

  @override
  String changeTime(String time) {
    return 'Change time ($time)';
  }

  @override
  String get offlineBadge =>
      'Rosava v2.0.3 · Strictly offline.\nNo INTERNET permission, no cloud sync, no ads, no telemetry.';

  @override
  String get themePinkCoral => 'Pink Coral';

  @override
  String get themePinkCoralSub => 'Warm blush & coral rose';

  @override
  String get themeLavender => 'Lavender & White';

  @override
  String get themeLavenderSub => 'Crisp white with soft lilac accents';

  @override
  String get themeSoftSage => 'Soft Sage';

  @override
  String get themeSoftSageSub => 'Fresh mint-eucalyptus & warm white';

  @override
  String get themeWarmPeach => 'Warm Peach';

  @override
  String get themeWarmPeachSub => 'Gentle sunset & terracotta';

  @override
  String get themeMidnightPlum => 'Midnight Plum';

  @override
  String get themeMidnightPlumSub => 'OLED dark with vibrant chart colors';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saveLog => 'Save Log';

  @override
  String get dailyLogTitle => 'Daily Log';

  @override
  String get menstrualFlow => 'Menstrual Flow';

  @override
  String get cervicalMucus => 'Cervical Mucus';

  @override
  String get bbtLabel => 'Basal Body Temperature (BBT)';

  @override
  String get physicalSymptoms => 'Physical Symptoms';

  @override
  String get pregnancySymptoms => 'Pregnancy Symptoms';

  @override
  String get moods => 'Moods';

  @override
  String get intimacy => 'Intimacy';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Add a private note (stored only on this device)...';

  @override
  String pregTrimester(int num) {
    return 'Trimester $num';
  }

  @override
  String pregDaysLeft(int days) {
    return '${days}d left';
  }

  @override
  String pregDueDateLine(String date) {
    return 'Estimated due date: $date';
  }

  @override
  String pregCalendarSub(String date) {
    return 'Due $date';
  }

  @override
  String get pregDueDateAction => 'Due Date';

  @override
  String get pregUpdateInSettings => 'Update in Settings';

  @override
  String get logToday => 'Log today';

  @override
  String get backupTitle => 'Backup & Restore';

  @override
  String get backupSubtitle =>
      'Save or restore a local JSON copy on this device';

  @override
  String lastBackedUp(String date) {
    return 'Last backed up: $date';
  }

  @override
  String get lastBackedUpNever => 'Last backed up: Never';

  @override
  String get backupOverdueBadge =>
      'No backup exported in 30+ days. Save a local copy to keep your data safe.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get exportBackup => 'Export Backup';

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get backupExportedSnack => 'Backup file ready to save locally.';

  @override
  String get backupExportFailedSnack =>
      'Could not export backup. Please try again.';

  @override
  String backupInvalidSnack(String reason) {
    return 'Invalid backup file: $reason';
  }

  @override
  String get restoreConfirmTitle => 'Restore Backup?';

  @override
  String restoreConfirmBody(int cycles, int logs) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: 'cycles',
      one: 'cycle',
    );
    String _temp1 = intl.Intl.pluralLogic(
      logs,
      locale: localeName,
      other: 'logs',
      one: 'log',
    );
    return 'This will restore $cycles $_temp0 and $logs $_temp1, replacing your current data on this device.';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreSuccessSnack => 'Backup restored successfully.';

  @override
  String get restoreFailedSnack =>
      'Could not restore backup. Your existing data is safe.';

  @override
  String get storageSaveFailedSnack =>
      'Could not save changes. Reverted to previous state.';

  @override
  String get emptyHomeBody =>
      'Log your first period to unlock cycle predictions and fertile windows.';

  @override
  String get emptyCalendarBody =>
      'Log your first period to see predictions and fertile days on your calendar.';

  @override
  String get emptyBbtLhBody =>
      'Log morning BBT or scan an LH strip to chart your curve here.';

  @override
  String get emptyHistoryBody =>
      'Log at least two periods to unlock cycle length and duration trends.';

  @override
  String get emptyPatternsAction => 'Open Daily Logs';

  @override
  String get emptyTestsBody =>
      'Scan your first LH strip to track your surge and refine ovulation.';

  @override
  String get scanFirstLhStrip => 'Scan First Strip';

  @override
  String get todayLabel => 'Today';
}
