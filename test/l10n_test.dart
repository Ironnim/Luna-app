import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/l10n/app_localizations.dart';
import 'package:luna/l10n/l10n_helpers.dart';
import 'package:luna/theme/luna_theme.dart';

void main() {
  test('AppLocalizations loads all 4 languages cleanly with distinct copy', () {
    final locales = ['en', 'fr', 'hi', 'gu'];
    final greetings = <String>{};

    for (final code in locales) {
      final l10n = lookupAppLocalizations(Locale(code));
      expect(l10n.navHome, isNotEmpty);
      expect(l10n.navCalendar, isNotEmpty);
      expect(l10n.navCharts, isNotEmpty);
      expect(l10n.navTests, isNotEmpty);
      expect(l10n.navSettings, isNotEmpty);
      expect(l10n.nowWhatHeader, isNotEmpty);
      expect(l10n.whatDoesThisMean, isNotEmpty);
      expect(l10n.logPeriod, isNotEmpty);
      expect(l10n.noBleedingEnded, isNotEmpty);
      expect(l10n.stillBleedingTitle, isNotEmpty);
      expect(l10n.reminderRestockTitle, isNotEmpty);
      expect(l10n.reflectionTitle, isNotEmpty);
      expect(l10n.activePeriodTitle(2, 5), contains('2'));
      expect(l10n.startPeriodSubtitle(5), contains('5'));
      expect(l10n.stillBleedingSubtitle('May 6', 6), contains('6'));
      expect(l10n.appName, 'Rosava');
      expect(l10n.patternPrePeriod('Cramps', 2, 3), contains('Cramps'));
      expect(l10n.offlineBadge, contains('Rosava v2.0.3'));
      expect(l10n.todayLabel, isNotEmpty);
      expect(l10n.backupTitle, isNotEmpty);
      expect(l10n.exportBackup, isNotEmpty);
      expect(l10n.restoreBackup, isNotEmpty);
      expect(l10n.lastBackedUpNever, isNotEmpty);
      expect(l10n.lastBackedUp('Dec 26, 2026'), contains('Dec 26, 2026'));
      expect(l10n.restoreConfirmBody(2, 5), contains('2'));
      expect(l10n.restoreConfirmBody(2, 5), contains('5'));
      expect(l10n.backupOverdueBadge, isNotEmpty);
      expect(l10n.storageSaveFailedSnack, isNotEmpty);
      expect(l10n.emptyHomeBody, isNotEmpty);
      expect(l10n.emptyCalendarBody, isNotEmpty);
      expect(l10n.emptyBbtLhBody, isNotEmpty);
      expect(l10n.emptyHistoryBody, isNotEmpty);
      expect(l10n.emptyTestsBody, isNotEmpty);
      expect(l10n.scanFirstLhStrip, isNotEmpty);
      greetings.add(l10n.goodMorning);
      expect(localizedGreeting(l10n, 'Maya', DateTime(2026, 1, 1, 8)), contains('Maya'));
    }

    expect(greetings.length, 4, reason: 'Each language should have its own localized greeting');
  });

  test('Fixed semantic chart palette stays identical across all 5 themes', () {
    for (final p in LunaPalette.all) {
      expect(p.accentPeriod, const Color(0xFFF0627D));
      expect(p.accentFertile, const Color(0xFF26A69A));
      expect(p.accentOvulation, const Color(0xFF6C7BFF));
      expect(p.accentLuteal, const Color(0xFFF2A65A));
    }
  });
}
