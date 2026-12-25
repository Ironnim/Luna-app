import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' as mui;
import '../models/models.dart';
import '../services/notification_service.dart';
import '../theme/luna_theme.dart';
import 'app_localizations.dart';

/// Combined localization delegates for both embedded `flutter_localizations`
/// and standalone `material_ui` / `cupertino_ui` packages. Ensures non-English
/// locales work identically across Flutter 3.50.0 and 3.50.2+/3.50.4+ gen-l10n.
final List<LocalizationsDelegate<dynamic>> lunaLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  fl.GlobalMaterialLocalizations.delegate,
  fl.GlobalCupertinoLocalizations.delegate,
  fl.GlobalWidgetsLocalizations.delegate,
  ...mui.GlobalMaterialLocalizations.delegates,
];

extension LunaL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String localizedGreeting(
  AppLocalizations l10n,
  String displayName, [
  DateTime? now,
]) {
  final hour = (now ?? DateTime.now()).hour;
  final prefix = hour < 12
      ? l10n.goodMorning
      : (hour < 17 ? l10n.goodAfternoon : l10n.goodEvening);
  final name = displayName.trim();
  return name.isEmpty ? prefix : l10n.greetingNamed(prefix, name);
}

String localizedModeTitle(AppLocalizations l10n, AppMode mode) => switch (mode) {
      AppMode.trackCycle => l10n.modeTrackTitle,
      AppMode.ttc => l10n.modeTtcTitle,
      AppMode.pregnancy => l10n.modePregnancyTitle,
    };

String localizedModeDesc(AppLocalizations l10n, AppMode mode) => switch (mode) {
      AppMode.trackCycle => l10n.modeTrackDesc,
      AppMode.ttc => l10n.modeTtcDesc,
      AppMode.pregnancy => l10n.modePregnancyDesc,
    };

String localizedPhaseLabel(AppLocalizations l10n, CyclePhase phase) =>
    switch (phase) {
      CyclePhase.period => l10n.phasePeriod,
      CyclePhase.follicular => l10n.phaseFollicular,
      CyclePhase.fertile => l10n.phaseFertile,
      CyclePhase.ovulation => l10n.phaseOvulation,
      CyclePhase.luteal => l10n.phaseLuteal,
    };

String localizedThemeName(AppLocalizations l10n, LunaThemeId id) => switch (id) {
      LunaThemeId.pinkCoral => l10n.themePinkCoral,
      LunaThemeId.lavender => l10n.themeLavender,
      LunaThemeId.softSage => l10n.themeSoftSage,
      LunaThemeId.warmPeach => l10n.themeWarmPeach,
      LunaThemeId.midnightPlum => l10n.themeMidnightPlum,
    };

String localizedThemeSubtitle(AppLocalizations l10n, LunaThemeId id) =>
    switch (id) {
      LunaThemeId.pinkCoral => l10n.themePinkCoralSub,
      LunaThemeId.lavender => l10n.themeLavenderSub,
      LunaThemeId.softSage => l10n.themeSoftSageSub,
      LunaThemeId.warmPeach => l10n.themeWarmPeachSub,
      LunaThemeId.midnightPlum => l10n.themeMidnightPlumSub,
    };

String localizedReflectionTag(AppLocalizations l10n, String tag) => switch (tag) {
      LunaReflectionTags.stress => l10n.reflectionTagStress,
      LunaReflectionTags.travel => l10n.reflectionTagTravel,
      LunaReflectionTags.sleep => l10n.reflectionTagSleep,
      LunaReflectionTags.illness => l10n.reflectionTagIllness,
      LunaReflectionTags.routine => l10n.reflectionTagRoutine,
      _ => tag,
    };

LunaReminderStrings reminderStringsFromL10n(
  AppLocalizations l10n,
  int periodDaysBefore,
) =>
    LunaReminderStrings(
      periodTitle: l10n.periodNotifTitle,
      periodBody: l10n.periodNotifBody(periodDaysBefore),
      restockTitle: l10n.restockNotifTitle,
      restockBody: l10n.restockNotifBody,
      fertileTitle: l10n.fertileNotifTitle,
      fertileBody: l10n.fertileNotifBody,
      bbtTitle: l10n.bbtNotifTitle,
      bbtBody: l10n.bbtNotifBody,
    );

String formatLocalizedDate(DateTime d, String pattern, String localeName) {
  try {
    return DateFormat(pattern, localeName).format(dateOnly(d));
  } catch (_) {
    return DateFormat(pattern).format(dateOnly(d));
  }
}

String formatLocalizedShortDate(DateTime d, AppLocalizations l10n) =>
    formatLocalizedDate(d, 'MMM d', l10n.localeName);

String safeWeekdayShort(DateTime d, String localeName) {
  final raw = formatLocalizedDate(d, 'E', localeName);
  // Keep grapheme clusters safe for Devanagari/Gujarati scripts.
  if (localeName == 'en' || localeName == 'fr') {
    final cleaned = raw.replaceAll('.', '');
    return cleaned.length > 2 ? cleaned.substring(0, 2) : cleaned;
  }
  return raw;
}

class LunaLanguageOption {
  const LunaLanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  final String code;
  final String nativeName;
  final String englishName;

  static const List<LunaLanguageOption> all = [
    LunaLanguageOption(code: 'en', nativeName: 'English', englishName: 'English'),
    LunaLanguageOption(code: 'fr', nativeName: 'Français', englishName: 'French'),
    LunaLanguageOption(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    LunaLanguageOption(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
  ];
}
