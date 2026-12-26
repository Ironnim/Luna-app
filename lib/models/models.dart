import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../theme/luna_theme.dart';

/// Calendar-safe date utilities using UTC midnight to avoid DST day-count drift.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime todayDate() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

String toIsoDate(DateTime d) {
  final dd = dateOnly(d);
  final y = dd.year.toString().padLeft(4, '0');
  final m = dd.month.toString().padLeft(2, '0');
  final day = dd.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

int daysBetween(DateTime from, DateTime to) {
  return dateOnly(to).difference(dateOnly(from)).inDays;
}

DateTime addDays(DateTime d, int days) =>
    DateTime.utc(d.year, d.month, d.day + days);

String formatShortDate(DateTime d) => DateFormat('MMM d').format(dateOnly(d));

enum AppMode {
  trackCycle,
  ttc,
  pregnancy;

  String get label {
    switch (this) {
      case AppMode.trackCycle:
        return 'Track Cycle';
      case AppMode.ttc:
        return 'TTC';
      case AppMode.pregnancy:
        return 'Pregnancy';
    }
  }

  String get fullLabel {
    switch (this) {
      case AppMode.trackCycle:
        return 'Track Cycle';
      case AppMode.ttc:
        return 'Trying to Conceive';
      case AppMode.pregnancy:
        return 'Pregnancy';
    }
  }

  String get displayTitle {
    switch (this) {
      case AppMode.trackCycle:
        return 'Track Cycle';
      case AppMode.ttc:
        return 'Trying to Conceive (TTC)';
      case AppMode.pregnancy:
        return 'Pregnancy';
    }
  }

  String get description {
    switch (this) {
      case AppMode.trackCycle:
        return 'Period countdown, cycle trends & daily logs';
      case AppMode.ttc:
        return 'LH strip scanner, BBT shift & peak fertility';
      case AppMode.pregnancy:
        return 'Weekly growth, trimesters & due-date tracker';
    }
  }

  static AppMode fromString(String? raw) {
    return AppMode.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AppMode.trackCycle,
    );
  }
}

enum TempUnit {
  celsius,
  fahrenheit;

  String get symbol => this == TempUnit.celsius ? '°C' : '°F';

  double formatFromCelsius(double c) =>
      this == TempUnit.celsius ? c : (c * 9 / 5) + 32;

  double toCelsius(double value) =>
      this == TempUnit.celsius ? value : (value - 32) * 5 / 9;

  String displayTemp(double c, {int decimals = 2}) =>
      '${formatFromCelsius(c).toStringAsFixed(decimals)}$symbol';

  static TempUnit fromString(String? raw) {
    return raw == 'fahrenheit' ? TempUnit.fahrenheit : TempUnit.celsius;
  }
}

enum FlowLevel {
  spotting,
  light,
  medium,
  heavy;

  String get label {
    switch (this) {
      case FlowLevel.spotting:
        return 'Spotting';
      case FlowLevel.light:
        return 'Light';
      case FlowLevel.medium:
        return 'Medium';
      case FlowLevel.heavy:
        return 'Heavy';
    }
  }

  static FlowLevel? fromString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final v in FlowLevel.values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}

enum CervicalMucus {
  dry,
  sticky,
  creamy,
  watery,
  eggWhite;

  String get label {
    switch (this) {
      case CervicalMucus.dry:
        return 'Dry';
      case CervicalMucus.sticky:
        return 'Sticky';
      case CervicalMucus.creamy:
        return 'Creamy';
      case CervicalMucus.watery:
        return 'Watery';
      case CervicalMucus.eggWhite:
        return 'Egg White';
    }
  }

  static CervicalMucus? fromString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final v in CervicalMucus.values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}

enum IntimacyType {
  none,
  protectedSex,
  unprotectedSex,
  highLibido;

  String get label {
    switch (this) {
      case IntimacyType.none:
        return 'None';
      case IntimacyType.protectedSex:
        return 'Protected';
      case IntimacyType.unprotectedSex:
        return 'Unprotected';
      case IntimacyType.highLibido:
        return 'High Drive';
    }
  }

  static IntimacyType? fromString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final v in IntimacyType.values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}

enum LhTag {
  low,
  high,
  peak;

  String get label {
    switch (this) {
      case LhTag.low:
        return 'Low';
      case LhTag.high:
        return 'High';
      case LhTag.peak:
        return 'Peak';
    }
  }

  static LhTag fromRatio(double ratio) {
    if (ratio >= 1.0) return LhTag.peak;
    if (ratio >= 0.5) return LhTag.high;
    return LhTag.low;
  }

  static LhTag fromString(String? raw) {
    return LhTag.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => LhTag.low,
    );
  }
}

enum CyclePhase {
  period,
  follicular,
  fertile,
  ovulation,
  luteal;

  String get label {
    switch (this) {
      case CyclePhase.period:
        return 'Period';
      case CyclePhase.follicular:
        return 'Follicular';
      case CyclePhase.fertile:
        return 'Fertile Window';
      case CyclePhase.ovulation:
        return 'Ovulation Day';
      case CyclePhase.luteal:
        return 'Luteal Phase';
    }
  }
}

class LunaLogOptions {
  static const List<String> cycleSymptoms = [
    'Cramps',
    'Bloating',
    'Headache',
    'Fatigue',
    'Tender Breasts',
    'Backache',
    'Acne',
    'Nausea',
    'Ovulation Pain',
    'Cravings',
    'Insomnia',
    'Hot Flashes',
  ];

  static const List<String> pregnancySymptoms = [
    'Morning Sickness',
    'Fatigue',
    'Heartburn',
    'Swelling',
    'Backache',
    'Tender Breasts',
    'Food Aversions',
    'Cravings',
    'Round Ligament',
    'Baby Kicks',
    'Headache',
    'Insomnia',
  ];

  static const List<String> moods = [
    'Calm',
    'Happy',
    'Energetic',
    'Sensitive',
    'Anxious',
    'Irritable',
    'Sad',
    'Focused',
    'Grateful',
  ];
}

class LunaReflectionTags {
  static const String stress = 'stress';
  static const String travel = 'travel';
  static const String sleep = 'sleep';
  static const String illness = 'illness';
  static const String routine = 'routine';

  static const List<String> all = [
    stress,
    travel,
    sleep,
    illness,
    routine,
  ];
}

@immutable
class CycleReflection {
  const CycleReflection({
    required this.cycleStart,
    this.tags = const [],
    this.note = '',
  });

  final DateTime cycleStart;
  final List<String> tags;
  final String note;

  CycleReflection copyWith({
    List<String>? tags,
    String? note,
  }) {
    return CycleReflection(
      cycleStart: cycleStart,
      tags: tags ?? this.tags,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
    'cycle_start': toIsoDate(cycleStart),
    'tags_json': jsonEncode(tags),
    'note': note,
    'updated_at': DateTime.now().toIso8601String(),
  };

  factory CycleReflection.fromMap(Map<String, Object?> map) {
    List<String> decodeTags(Object? raw) {
      if (raw is! String || raw.isEmpty) return const [];
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
      return const [];
    }

    return CycleReflection(
      cycleStart: parseIsoDate(map['cycle_start']! as String),
      tags: decodeTags(map['tags_json']),
      note: (map['note'] as String?) ?? '',
    );
  }
}

@immutable
class UserProfile {
  const UserProfile({
    this.displayName = '',
    this.mode = AppMode.trackCycle,
    this.themeId = LunaThemeId.pinkCoral,
    this.previousLightThemeId = LunaThemeId.pinkCoral,
    this.languageCode = 'en',
    this.tempUnit = TempUnit.celsius,
    this.defaultCycleLength = 28,
    this.defaultPeriodLength = 5,
    this.defaultLutealLength = 14,
    this.lmpDate,
    this.dueDate,
    this.onboardingDone = false,
    this.pinHash,
    this.pinSalt,
    this.biometricEnabled = false,
    this.reminderPeriodEnabled = true,
    this.reminderPeriodDaysBefore = 2,
    this.reminderRestockEnabled = true,
    this.reminderFertileEnabled = true,
    this.reminderBbtEnabled = false,
    this.reminderBbtHour = 7,
    this.reminderBbtMinute = 0,
    this.productTimerEndIso,
    this.productTimerHours,
    this.lastBackupAtIso,
    this.backupReminderDismissedAtIso,
  });

  final String displayName;
  final AppMode mode;
  final LunaThemeId themeId;
  final LunaThemeId previousLightThemeId;
  final String languageCode;
  final TempUnit tempUnit;
  final int defaultCycleLength;
  final int defaultPeriodLength;
  final int defaultLutealLength;
  final DateTime? lmpDate;
  final DateTime? dueDate;
  final bool onboardingDone;
  final String? pinHash;
  final String? pinSalt;
  final bool biometricEnabled;
  final bool reminderPeriodEnabled;
  final int reminderPeriodDaysBefore;
  final bool reminderRestockEnabled;
  final bool reminderFertileEnabled;
  final bool reminderBbtEnabled;
  final int reminderBbtHour;
  final int reminderBbtMinute;
  final String? productTimerEndIso;
  final int? productTimerHours;
  final String? lastBackupAtIso;
  final String? backupReminderDismissedAtIso;

  bool get hasPin => pinHash != null && pinHash!.isNotEmpty;

  DateTime? get productTimerEnd {
    if (productTimerEndIso == null || productTimerEndIso!.isEmpty) return null;
    return DateTime.tryParse(productTimerEndIso!);
  }

  bool get hasActiveProductTimer {
    final end = productTimerEnd;
    return end != null && end.isAfter(DateTime.now());
  }

  DateTime? get lastBackupAt {
    if (lastBackupAtIso == null || lastBackupAtIso!.isEmpty) return null;
    return DateTime.tryParse(lastBackupAtIso!);
  }

  DateTime? get backupReminderDismissedAt {
    if (backupReminderDismissedAtIso == null ||
        backupReminderDismissedAtIso!.isEmpty) {
      return null;
    }
    return DateTime.tryParse(backupReminderDismissedAtIso!);
  }

  /// True when no backup has been exported in 30+ days and the gentle reminder
  /// has not been dismissed within the last 30 days.
  bool isBackupOverdueAt(DateTime now) {
    final last = lastBackupAt;
    if (last != null && now.difference(last).inDays < 30) {
      return false;
    }
    final dismissed = backupReminderDismissedAt;
    if (dismissed != null && now.difference(dismissed).inDays < 30) {
      return false;
    }
    return true;
  }

  bool get isBackupOverdue => isBackupOverdueAt(DateTime.now());

  UserProfile copyWith({
    String? displayName,
    AppMode? mode,
    LunaThemeId? themeId,
    LunaThemeId? previousLightThemeId,
    String? languageCode,
    TempUnit? tempUnit,
    int? defaultCycleLength,
    int? defaultPeriodLength,
    int? defaultLutealLength,
    DateTime? lmpDate,
    bool clearLmpDate = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? onboardingDone,
    String? pinHash,
    String? pinSalt,
    bool clearPin = false,
    bool? biometricEnabled,
    bool? reminderPeriodEnabled,
    int? reminderPeriodDaysBefore,
    bool? reminderRestockEnabled,
    bool? reminderFertileEnabled,
    bool? reminderBbtEnabled,
    int? reminderBbtHour,
    int? reminderBbtMinute,
    String? productTimerEndIso,
    int? productTimerHours,
    bool clearProductTimer = false,
    String? lastBackupAtIso,
    bool clearLastBackupAt = false,
    String? backupReminderDismissedAtIso,
    bool clearBackupReminderDismissedAt = false,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      mode: mode ?? this.mode,
      themeId: themeId ?? this.themeId,
      previousLightThemeId: previousLightThemeId ?? this.previousLightThemeId,
      languageCode: languageCode ?? this.languageCode,
      tempUnit: tempUnit ?? this.tempUnit,
      defaultCycleLength: defaultCycleLength ?? this.defaultCycleLength,
      defaultPeriodLength: defaultPeriodLength ?? this.defaultPeriodLength,
      defaultLutealLength: defaultLutealLength ?? this.defaultLutealLength,
      lmpDate: clearLmpDate ? null : (lmpDate ?? this.lmpDate),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      onboardingDone: onboardingDone ?? this.onboardingDone,
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      pinSalt: clearPin ? null : (pinSalt ?? this.pinSalt),
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      reminderPeriodEnabled:
          reminderPeriodEnabled ?? this.reminderPeriodEnabled,
      reminderPeriodDaysBefore:
          reminderPeriodDaysBefore ?? this.reminderPeriodDaysBefore,
      reminderRestockEnabled:
          reminderRestockEnabled ?? this.reminderRestockEnabled,
      reminderFertileEnabled:
          reminderFertileEnabled ?? this.reminderFertileEnabled,
      reminderBbtEnabled: reminderBbtEnabled ?? this.reminderBbtEnabled,
      reminderBbtHour: reminderBbtHour ?? this.reminderBbtHour,
      reminderBbtMinute: reminderBbtMinute ?? this.reminderBbtMinute,
      productTimerEndIso: clearProductTimer
          ? null
          : (productTimerEndIso ?? this.productTimerEndIso),
      productTimerHours: clearProductTimer
          ? null
          : (productTimerHours ?? this.productTimerHours),
      lastBackupAtIso: clearLastBackupAt
          ? null
          : (lastBackupAtIso ?? this.lastBackupAtIso),
      backupReminderDismissedAtIso: clearBackupReminderDismissedAt
          ? null
          : (backupReminderDismissedAtIso ?? this.backupReminderDismissedAtIso),
    );
  }

  Map<String, Object?> toMap() => {
    'id': 1,
    'display_name': displayName,
    'mode': mode.name,
    'theme_id': themeId.name,
    'previous_light_theme_id': previousLightThemeId.name,
    'language_code': languageCode,
    'temp_unit': tempUnit.name,
    'default_cycle_length': defaultCycleLength,
    'default_period_length': defaultPeriodLength,
    'default_luteal_length': defaultLutealLength,
    'lmp_date': lmpDate != null ? toIsoDate(lmpDate!) : null,
    'due_date': dueDate != null ? toIsoDate(dueDate!) : null,
    'onboarding_done': onboardingDone ? 1 : 0,
    'pin_hash': pinHash,
    'pin_salt': pinSalt,
    'biometric_enabled': biometricEnabled ? 1 : 0,
    'reminder_period_enabled': reminderPeriodEnabled ? 1 : 0,
    'reminder_period_days_before': reminderPeriodDaysBefore,
    'reminder_restock_enabled': reminderRestockEnabled ? 1 : 0,
    'reminder_fertile_enabled': reminderFertileEnabled ? 1 : 0,
    'reminder_bbt_enabled': reminderBbtEnabled ? 1 : 0,
    'reminder_bbt_hour': reminderBbtHour,
    'reminder_bbt_minute': reminderBbtMinute,
    'product_timer_end_iso': productTimerEndIso,
    'product_timer_hours': productTimerHours,
    'last_backup_at_iso': lastBackupAtIso,
    'backup_reminder_dismissed_at_iso': backupReminderDismissedAtIso,
  };

  factory UserProfile.fromMap(Map<String, Object?> map) {
    final prevRaw = map['previous_light_theme_id'] as String?;
    final prevId = LunaPalette.fromString(prevRaw).id;
    return UserProfile(
      displayName: (map['display_name'] as String?) ?? '',
      mode: AppMode.fromString(map['mode'] as String?),
      themeId: LunaPalette.fromString(map['theme_id'] as String?).id,
      previousLightThemeId:
          prevId == LunaThemeId.midnightPlum ? LunaThemeId.pinkCoral : prevId,
      languageCode: _normalizeLang(map['language_code'] as String?),
      tempUnit: TempUnit.fromString(map['temp_unit'] as String?),
      defaultCycleLength: (map['default_cycle_length'] as int?) ?? 28,
      defaultPeriodLength: (map['default_period_length'] as int?) ?? 5,
      defaultLutealLength: (map['default_luteal_length'] as int?) ?? 14,
      lmpDate: map['lmp_date'] is String
          ? parseIsoDate(map['lmp_date']! as String)
          : null,
      dueDate: map['due_date'] is String
          ? parseIsoDate(map['due_date']! as String)
          : null,
      onboardingDone: ((map['onboarding_done'] as int?) ?? 0) == 1,
      pinHash: map['pin_hash'] as String?,
      pinSalt: map['pin_salt'] as String?,
      biometricEnabled: ((map['biometric_enabled'] as int?) ?? 0) == 1,
      reminderPeriodEnabled:
          ((map['reminder_period_enabled'] as int?) ?? 1) == 1,
      reminderPeriodDaysBefore:
          (map['reminder_period_days_before'] as int?) ?? 2,
      reminderRestockEnabled:
          ((map['reminder_restock_enabled'] as int?) ?? 1) == 1,
      reminderFertileEnabled:
          ((map['reminder_fertile_enabled'] as int?) ?? 1) == 1,
      reminderBbtEnabled: ((map['reminder_bbt_enabled'] as int?) ?? 0) == 1,
      reminderBbtHour: (map['reminder_bbt_hour'] as int?) ?? 7,
      reminderBbtMinute: (map['reminder_bbt_minute'] as int?) ?? 0,
      productTimerEndIso: map['product_timer_end_iso'] as String?,
      productTimerHours: map['product_timer_hours'] as int?,
      lastBackupAtIso: map['last_backup_at_iso'] as String?,
      backupReminderDismissedAtIso:
          map['backup_reminder_dismissed_at_iso'] as String?,
    );
  }

  static String _normalizeLang(String? raw) {
    switch (raw) {
      case 'fr':
      case 'hi':
      case 'gu':
      case 'en':
        return raw!;
      default:
        return 'en';
    }
  }
}

@immutable
class PeriodDay {
  const PeriodDay({required this.date, required this.flow});

  final DateTime date;
  final FlowLevel flow;

  Map<String, Object?> toMap() => {
    'date': toIsoDate(date),
    'flow': flow.name,
  };

  factory PeriodDay.fromMap(Map<String, Object?> map) => PeriodDay(
    date: parseIsoDate(map['date']! as String),
    flow: FlowLevel.fromString(map['flow'] as String?) ?? FlowLevel.medium,
  );
}

@immutable
class DailyLog {
  const DailyLog({
    required this.date,
    this.flow,
    this.cervicalMucus,
    this.symptoms = const [],
    this.moods = const [],
    this.intimacy,
    this.bbtCelsius,
    this.notes = '',
  });

  final DateTime date;
  final FlowLevel? flow;
  final CervicalMucus? cervicalMucus;
  final List<String> symptoms;
  final List<String> moods;
  final IntimacyType? intimacy;
  final double? bbtCelsius;
  final String notes;

  bool get hasAnyData =>
      flow != null ||
      cervicalMucus != null ||
      symptoms.isNotEmpty ||
      moods.isNotEmpty ||
      (intimacy != null && intimacy != IntimacyType.none) ||
      bbtCelsius != null ||
      notes.trim().isNotEmpty;

  DailyLog copyWith({
    FlowLevel? flow,
    bool clearFlow = false,
    CervicalMucus? cervicalMucus,
    bool clearMucus = false,
    List<String>? symptoms,
    List<String>? moods,
    IntimacyType? intimacy,
    bool clearIntimacy = false,
    double? bbtCelsius,
    bool clearBbt = false,
    String? notes,
  }) {
    return DailyLog(
      date: date,
      flow: clearFlow ? null : (flow ?? this.flow),
      cervicalMucus:
          clearMucus ? null : (cervicalMucus ?? this.cervicalMucus),
      symptoms: symptoms ?? this.symptoms,
      moods: moods ?? this.moods,
      intimacy: clearIntimacy ? null : (intimacy ?? this.intimacy),
      bbtCelsius: clearBbt ? null : (bbtCelsius ?? this.bbtCelsius),
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() => {
    'date': toIsoDate(date),
    'flow': flow?.name,
    'cervical_mucus': cervicalMucus?.name,
    'symptoms_json': jsonEncode(symptoms),
    'moods_json': jsonEncode(moods),
    'intimacy': intimacy?.name,
    'bbt_celsius': bbtCelsius,
    'notes': notes,
    'updated_at': DateTime.now().toIso8601String(),
  };

  factory DailyLog.fromMap(Map<String, Object?> map) {
    List<String> decodeList(Object? raw) {
      if (raw is! String || raw.isEmpty) return const [];
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
      return const [];
    }

    return DailyLog(
      date: parseIsoDate(map['date']! as String),
      flow: FlowLevel.fromString(map['flow'] as String?),
      cervicalMucus: CervicalMucus.fromString(map['cervical_mucus'] as String?),
      symptoms: decodeList(map['symptoms_json']),
      moods: decodeList(map['moods_json']),
      intimacy: IntimacyType.fromString(map['intimacy'] as String?),
      bbtCelsius: (map['bbt_celsius'] as num?)?.toDouble(),
      notes: (map['notes'] as String?) ?? '',
    );
  }
}

@immutable
class LhTest {
  const LhTest({
    this.id,
    required this.date,
    required this.recordedAt,
    this.imagePath,
    required this.tcRatio,
    required this.autoRatio,
    required this.controlIntensity,
    required this.testIntensity,
    this.cPosition = 0.32,
    this.tPosition = 0.68,
    required this.tag,
    this.notes = '',
  });

  final int? id;
  final DateTime date;
  final DateTime recordedAt;
  final String? imagePath;
  final double tcRatio;
  final double autoRatio;
  final double controlIntensity;
  final double testIntensity;
  final double cPosition;
  final double tPosition;
  final LhTag tag;
  final String notes;

  LhTest copyWith({
    int? id,
    double? tcRatio,
    LhTag? tag,
    double? cPosition,
    double? tPosition,
    String? notes,
  }) {
    return LhTest(
      id: id ?? this.id,
      date: date,
      recordedAt: recordedAt,
      imagePath: imagePath,
      tcRatio: tcRatio ?? this.tcRatio,
      autoRatio: autoRatio,
      controlIntensity: controlIntensity,
      testIntensity: testIntensity,
      cPosition: cPosition ?? this.cPosition,
      tPosition: tPosition ?? this.tPosition,
      tag: tag ?? this.tag,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'date': toIsoDate(date),
    'recorded_at': recordedAt.toIso8601String(),
    'image_path': imagePath,
    'tc_ratio': tcRatio,
    'auto_ratio': autoRatio,
    'control_intensity': controlIntensity,
    'test_intensity': testIntensity,
    'c_position': cPosition,
    't_position': tPosition,
    'tag': tag.name,
    'notes': notes,
  };

  factory LhTest.fromMap(Map<String, Object?> map) => LhTest(
    id: map['id'] as int?,
    date: parseIsoDate(map['date']! as String),
    recordedAt:
        DateTime.tryParse((map['recorded_at'] as String?) ?? '') ??
        DateTime.now(),
    imagePath: map['image_path'] as String?,
    tcRatio: (map['tc_ratio'] as num?)?.toDouble() ?? 0.0,
    autoRatio: (map['auto_ratio'] as num?)?.toDouble() ?? 0.0,
    controlIntensity: (map['control_intensity'] as num?)?.toDouble() ?? 0.0,
    testIntensity: (map['test_intensity'] as num?)?.toDouble() ?? 0.0,
    cPosition: (map['c_position'] as num?)?.toDouble() ?? 0.32,
    tPosition: (map['t_position'] as num?)?.toDouble() ?? 0.68,
    tag: LhTag.fromString(map['tag'] as String?),
    notes: (map['notes'] as String?) ?? '',
  );
}
