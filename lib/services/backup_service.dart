import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import 'cycle_engine.dart';

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

class LunaBackupData {
  const LunaBackupData({
    required this.schemaVersion,
    required this.exportedAt,
    required this.profile,
    required this.periodDays,
    required this.dailyLogs,
    required this.lhTests,
    required this.reflections,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final UserProfile profile;
  final List<PeriodDay> periodDays;
  final List<DailyLog> dailyLogs;
  final List<LhTest> lhTests;
  final List<CycleReflection> reflections;

  int get cycleCount => CycleEngine.groupPeriodDays(periodDays).length;

  /// Count of user-logged records shown in the restore confirmation preview.
  int get logCount => dailyLogs.length + lhTests.length + reflections.length;
}

/// 100% local, versioned JSON backup & restore service.
/// Never transmits data off-device on its own; uses only Android's local share
/// sheet / SAF document picker under user control.
class BackupService {
  static const String appIdentifier = 'Rosava';
  static const Set<String> acceptedAppIdentifiers = {'Rosava', 'Luna'};
  static const int currentSchemaVersion = 1;
  static final RegExp _isoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static String backupFileName([DateTime? now]) {
    final d = now ?? DateTime.now();
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return 'rosava_backup_$y-$m-$day.json';
  }

  /// Serializes all non-secret Rosava user data into a pretty-printed versioned
  /// JSON string. Device lock secrets (`pin_hash`, `pin_salt`, `biometric_enabled`)
  /// are intentionally excluded so plaintext backup files never expose PIN hashes.
  static String encodeBackup({
    required UserProfile profile,
    required List<PeriodDay> periodDays,
    required List<DailyLog> dailyLogs,
    required List<LhTest> lhTests,
    required List<CycleReflection> reflections,
    DateTime? exportedAt,
  }) {
    final ts = (exportedAt ?? DateTime.now()).toUtc();
    final profileMap = profile.toMap()
      ..remove('pin_hash')
      ..remove('pin_salt')
      ..remove('biometric_enabled');

    final payload = <String, Object?>{
      'app': appIdentifier,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': ts.toIso8601String(),
      'data': <String, Object?>{
        'profile': profileMap,
        'periodDays': periodDays.map((d) => d.toMap()).toList(),
        'dailyLogs': dailyLogs.map((l) => l.toMap()).toList(),
        'lhTests': lhTests.map((t) => t.toMap()..remove('id')).toList(),
        'reflections': reflections.map((r) => r.toMap()).toList(),
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates structure, schema version, and field types before returning
  /// typed domain models ready for atomic transactional import.
  /// Accepts both `Rosava` and legacy `Luna` backup files seamlessly.
  static LunaBackupData parseAndValidate(
    String rawJson, {
    UserProfile? preserveSecurityFrom,
  }) {
    if (rawJson.trim().isEmpty) {
      throw const BackupValidationException('Backup file is empty.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const BackupValidationException('File is not valid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupValidationException('Backup root must be a JSON object.');
    }

    if (!acceptedAppIdentifiers.contains(decoded['app'])) {
      throw const BackupValidationException(
        'This file does not appear to be a Rosava backup.',
      );
    }

    final version = decoded['schemaVersion'];
    if (version is! int || version < 1 || version > currentSchemaVersion) {
      throw BackupValidationException(
        'Unsupported backup schema version: $version.',
      );
    }

    final exportedRaw = decoded['exportedAt'];
    final exportedAt = exportedRaw is String
        ? (DateTime.tryParse(exportedRaw) ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackupValidationException('Missing "data" section in backup.');
    }

    final profileRaw = data['profile'];
    if (profileRaw is! Map<String, dynamic>) {
      throw const BackupValidationException('Missing "profile" object in backup.');
    }

    final periodDaysRaw = data['periodDays'];
    final dailyLogsRaw = data['dailyLogs'];
    final lhTestsRaw = data['lhTests'];
    final reflectionsRaw = data['reflections'];

    if (periodDaysRaw is! List ||
        dailyLogsRaw is! List ||
        lhTestsRaw is! List ||
        reflectionsRaw is! List) {
      throw const BackupValidationException(
        'Backup data lists are missing or corrupted.',
      );
    }

    _validateOptionalIsoDate(profileRaw['lmp_date'], 'profile.lmp_date');
    _validateOptionalIsoDate(profileRaw['due_date'], 'profile.due_date');

    var profile = UserProfile.fromMap(profileRaw).copyWith(
      onboardingDone: true,
      clearPin: true,
      biometricEnabled: false,
    );
    if (preserveSecurityFrom != null) {
      profile = profile.copyWith(
        pinHash: preserveSecurityFrom.pinHash,
        pinSalt: preserveSecurityFrom.pinSalt,
        biometricEnabled: preserveSecurityFrom.biometricEnabled,
      );
    }

    final periodDays = <PeriodDay>[];
    for (var i = 0; i < periodDaysRaw.length; i++) {
      final item = periodDaysRaw[i];
      if (item is! Map<String, dynamic>) {
        throw BackupValidationException('Invalid period entry at index $i.');
      }
      _validateRequiredIsoDate(item['date'], 'periodDays[$i].date');
      periodDays.add(PeriodDay.fromMap(item));
    }

    final dailyLogs = <DailyLog>[];
    for (var i = 0; i < dailyLogsRaw.length; i++) {
      final item = dailyLogsRaw[i];
      if (item is! Map<String, dynamic>) {
        throw BackupValidationException('Invalid daily log entry at index $i.');
      }
      _validateRequiredIsoDate(item['date'], 'dailyLogs[$i].date');
      final log = DailyLog.fromMap(item);
      if (log.hasAnyData) dailyLogs.add(log);
    }

    final lhTests = <LhTest>[];
    for (var i = 0; i < lhTestsRaw.length; i++) {
      final item = lhTestsRaw[i];
      if (item is! Map<String, dynamic>) {
        throw BackupValidationException('Invalid LH test entry at index $i.');
      }
      _validateRequiredIsoDate(item['date'], 'lhTests[$i].date');
      final parsed = LhTest.fromMap(item);
      // Avoid dangling image links when restoring onto a fresh device.
      String? safePath = parsed.imagePath;
      if (safePath != null && safePath.isNotEmpty) {
        try {
          if (!File(safePath).existsSync()) {
            safePath = null;
          }
        } catch (_) {
          safePath = null;
        }
      } else {
        safePath = null;
      }
      lhTests.add(
        LhTest(
          date: parsed.date,
          recordedAt: parsed.recordedAt,
          imagePath: safePath,
          tcRatio: parsed.tcRatio,
          autoRatio: parsed.autoRatio,
          controlIntensity: parsed.controlIntensity,
          testIntensity: parsed.testIntensity,
          cPosition: parsed.cPosition,
          tPosition: parsed.tPosition,
          tag: parsed.tag,
          notes: parsed.notes,
        ),
      );
    }

    final reflections = <CycleReflection>[];
    for (var i = 0; i < reflectionsRaw.length; i++) {
      final item = reflectionsRaw[i];
      if (item is! Map<String, dynamic>) {
        throw BackupValidationException('Invalid reflection entry at index $i.');
      }
      _validateRequiredIsoDate(item['cycle_start'], 'reflections[$i].cycle_start');
      reflections.add(CycleReflection.fromMap(item));
    }

    return LunaBackupData(
      schemaVersion: version,
      exportedAt: exportedAt,
      profile: profile,
      periodDays: periodDays,
      dailyLogs: dailyLogs,
      lhTests: lhTests,
      reflections: reflections,
    );
  }

  /// Writes [jsonContent] to a temporary file and opens Android's share sheet
  /// (allowing the user to save directly to Files/local storage).
  /// Returns true unless the user explicitly dismissed the sheet.
  static Future<bool> exportViaShareSheet(
    String jsonContent, {
    DateTime? now,
  }) async {
    final dir = await getTemporaryDirectory();
    final fileName = backupFileName(now);
    final filePath = p.join(dir.path, fileName);
    final file = File(filePath);
    await file.writeAsBytes(Uint8List.fromList(utf8.encode(jsonContent)), flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'application/json', name: fileName)],
        title: fileName,
        text: fileName,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  /// Opens the native Android document picker filtered for `.json` files and
  /// returns raw UTF-8 text, or `null` if the user canceled.
  static Future<String?> pickBackupFileJson() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return null;
    final bytes = await files.first.readAsBytes();
    return utf8.decode(bytes);
  }

  static void _validateRequiredIsoDate(Object? raw, String field) {
    if (raw is! String || !_isValidIsoDate(raw)) {
      throw BackupValidationException('Invalid date in $field.');
    }
  }

  static void _validateOptionalIsoDate(Object? raw, String field) {
    if (raw == null) return;
    if (raw is! String || !_isValidIsoDate(raw)) {
      throw BackupValidationException('Invalid date in $field.');
    }
  }

  static bool _isValidIsoDate(String raw) {
    if (!_isoDatePattern.hasMatch(raw)) return false;
    final parts = raw.split('-');
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    if (y < 1900 || y > 2200 || m < 1 || m > 12 || d < 1 || d > 31) {
      return false;
    }
    final dt = DateTime.utc(y, m, d);
    return dt.year == y && dt.month == m && dt.day == d;
  }
}
