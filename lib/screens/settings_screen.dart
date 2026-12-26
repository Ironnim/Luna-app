import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import '../theme/luna_theme.dart';
import '../widgets/luna_motion.dart';
import '../widgets/mode_switcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.state,
    this.onExportBackup,
    this.onPickBackupJson,
  });

  final AppState state;

  /// Optional test seams allowing headless widget tests to exercise Backup &
  /// Restore dialogs without native share-sheet or file-picker channels.
  final Future<bool> Function(String jsonContent)? onExportBackup;
  final Future<String?> Function()? onPickBackupJson;

  Future<void> _exportBackup(BuildContext context) async {
    final l10n = context.l10n;
    try {
      final jsonStr = state.exportBackupJson();
      final exported = onExportBackup != null
          ? await onExportBackup!(jsonStr)
          : await BackupService.exportViaShareSheet(jsonStr);
      if (exported) {
        await state.markBackupExported();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.backupExportedSnack)),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.backupExportFailedSnack)),
        );
      }
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    final l10n = context.l10n;
    String? rawJson;
    try {
      rawJson = onPickBackupJson != null
          ? await onPickBackupJson!()
          : await BackupService.pickBackupFileJson();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.backupInvalidSnack('$e'))),
        );
      }
      return;
    }
    if (rawJson == null || !context.mounted) return;

    LunaBackupData parsed;
    try {
      parsed = BackupService.parseAndValidate(
        rawJson,
        preserveSecurityFrom: state.profile,
      );
    } on BackupValidationException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.backupInvalidSnack(e.message))),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('restore-confirm-dialog'),
        title: Text(l10n.restoreConfirmTitle),
        content: Text(l10n.restoreConfirmBody(parsed.cycleCount, parsed.logCount)),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('restore-confirm-btn'),
            style: FilledButton.styleFrom(
              backgroundColor: state.palette.primary,
              foregroundColor: state.palette.onPrimary,
              minimumSize: const Size(0, 48),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.restoreAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final ok = await state.restoreBackup(parsed);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? l10n.restoreSuccessSnack : l10n.restoreFailedSnack),
        ),
      );
    }
  }

  Future<void> _editName(BuildContext context) async {
    final l10n = context.l10n;
    final ctrl = TextEditingController(text: state.profile.displayName);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.displayName),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Maya'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null) {
      await state.updateProfile(state.profile.copyWith(displayName: res));
    }
  }

  Future<void> _setPinDialog(BuildContext context) async {
    final l10n = context.l10n;
    final ctrl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.profile.hasPin ? l10n.pinEnabled : l10n.setPin),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '••••'),
        ),
        actions: [
          if (state.profile.hasPin)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'REMOVE'),
              child: const Text('Remove'),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              final pin = ctrl.text.trim();
              if (RegExp(r'^\d{4}$').hasMatch(pin)) {
                Navigator.pop(ctx, pin);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res == null) return;
    if (res == 'REMOVE') {
      await state.updateProfile(
        state.profile.copyWith(clearPin: true, biometricEnabled: false),
      );
    } else {
      final salt = SecurityService.generateSalt();
      final hash = SecurityService.hashPin(res, salt);
      await state.updateProfile(
        state.profile.copyWith(pinHash: hash, pinSalt: salt),
      );
    }
  }

  Future<void> _toggleBiometric(BuildContext context, bool enabled) async {
    if (!enabled) {
      await state.updateProfile(state.profile.copyWith(biometricEnabled: false));
      return;
    }
    final available = await state.security.canUseBiometrics();
    if (!available) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometric hardware is not enrolled on this device.')),
        );
      }
      return;
    }
    await state.updateProfile(state.profile.copyWith(biometricEnabled: true));
  }

  Future<void> _pickBbtTime(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.profile.reminderBbtHour,
        minute: state.profile.reminderBbtMinute,
      ),
    );
    if (picked == null) return;
    state.setReminderStrings(
      reminderStringsFromL10n(l10n, state.profile.reminderPeriodDaysBefore),
    );
    await state.updateProfile(
      state.profile.copyWith(
        reminderBbtHour: picked.hour,
        reminderBbtMinute: picked.minute,
      ),
      reschedule: true,
    );
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final base = state.pregnancy.dueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(base.year, base.month, base.day),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 300)),
    );
    if (picked == null) return;
    await state.updateProfile(state.profile.copyWith(dueDate: dateOnly(picked)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = state.palette;
    final p = state.profile;
    final bbtTimeStr = TimeOfDay(hour: p.reminderBbtHour, minute: p.reminderBbtMinute)
        .format(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: kLunaScrollPhysics,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
        children: [
          Text(l10n.settingsTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(l10n.settingsSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),

          // Language Selector (instant switch, persisted locally)
          LunaCard(
            key: const ValueKey('language-selector-card'),
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.translate_rounded, color: palette.primaryInk, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l10n.languageTitle, style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.languageSubtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: LunaLanguageOption.all.map((opt) {
                    final selected = p.languageCode == opt.code;
                    return SquishTap(
                      key: ValueKey('lang-${opt.code}'),
                      pressedScale: 0.93,
                      selectionHaptic: true,
                      selected: selected,
                      semanticLabel: opt.nativeName,
                      onTap: () => state.setLanguage(opt.code),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48, minWidth: 72),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutBack,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          decoration: BoxDecoration(
                            color: selected
                                ? palette.primary
                                : palette.surfaceAlt.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? palette.primary : palette.border,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                opt.nativeName,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.2,
                                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                  color: selected ? palette.onPrimary : palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Profile
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.profileAndMode, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: palette.primarySoft,
                    child: Icon(Icons.person_rounded, color: palette.primaryInk),
                  ),
                  title: Text(l10n.displayName),
                  subtitle: Text(
                    p.displayName.isEmpty ? l10n.displayNameUnset : p.displayName,
                  ),
                  trailing: const Icon(Icons.edit_rounded, size: 18),
                  onTap: () => _editName(context),
                ),
                const SizedBox(height: 8),
                ModeSwitcherPill(
                  palette: palette,
                  selected: p.mode,
                  onChanged: state.setMode,
                ),
                if (p.mode == AppMode.pregnancy) ...[
                  const Divider(height: 22),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.estimatedDueDate),
                    subtitle: Text(
                      formatLocalizedDate(state.pregnancy.dueDate, 'MMMM d, yyyy', l10n.localeName),
                    ),
                    trailing: const Icon(Icons.calendar_today_rounded, size: 18),
                    onTap: () => _pickDueDate(context),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Appearance / 5-Theme Picker
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.appearanceTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l10n.appearanceSubtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                ...LunaPalette.all.map((t) {
                  final selected = t.id == p.themeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SquishTap(
                      pressedScale: 0.96,
                      selectionHaptic: true,
                      selected: selected,
                      semanticLabel: localizedThemeName(l10n, t.id),
                      onTap: () => state.setTheme(t.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.primarySoft.withValues(alpha: 0.72)
                              : palette.surfaceAlt.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? palette.primary : palette.border,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: t.background,
                                shape: BoxShape.circle,
                                border: Border.all(color: t.border, width: 1.5),
                              ),
                              child: Center(
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: t.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizedThemeName(l10n, t.id),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                                  ),
                                  Text(
                                    localizedThemeSubtitle(l10n, t.id),
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(Icons.check_circle_rounded, color: palette.primaryInk, size: 22),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Divider(height: 18),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.useFahrenheit),
                  subtitle: Text(
                    p.tempUnit == TempUnit.fahrenheit ? l10n.showingF : l10n.showingC,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.tempUnit == TempUnit.fahrenheit,
                  onChanged: (_) => state.toggleTempUnit(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Cycle Defaults
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.cycleDefaultsTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _SettingCounter(
                  palette: palette,
                  label: l10n.cycleLengthLabel,
                  value: l10n.daysUnit(p.defaultCycleLength),
                  onDec: () => state.updateProfile(
                    p.copyWith(defaultCycleLength: (p.defaultCycleLength - 1).clamp(21, 45)),
                    reschedule: true,
                  ),
                  onInc: () => state.updateProfile(
                    p.copyWith(defaultCycleLength: (p.defaultCycleLength + 1).clamp(21, 45)),
                    reschedule: true,
                  ),
                ),
                _SettingCounter(
                  palette: palette,
                  label: l10n.periodLengthLabel,
                  value: l10n.daysUnit(p.defaultPeriodLength),
                  onDec: () => state.updateProfile(
                    p.copyWith(defaultPeriodLength: (p.defaultPeriodLength - 1).clamp(2, 10)),
                    reschedule: true,
                  ),
                  onInc: () => state.updateProfile(
                    p.copyWith(defaultPeriodLength: (p.defaultPeriodLength + 1).clamp(2, 10)),
                    reschedule: true,
                  ),
                ),
                _SettingCounter(
                  palette: palette,
                  label: l10n.lutealPhaseLabel,
                  value: l10n.daysUnit(p.defaultLutealLength),
                  onDec: () => state.updateProfile(
                    p.copyWith(defaultLutealLength: (p.defaultLutealLength - 1).clamp(10, 17)),
                    reschedule: true,
                  ),
                  onInc: () => state.updateProfile(
                    p.copyWith(defaultLutealLength: (p.defaultLutealLength + 1).clamp(10, 17)),
                    reschedule: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Privacy & App Lock
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.privacyTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.pin_rounded, color: palette.primaryInk),
                  title: Text(p.hasPin ? l10n.pinEnabled : l10n.setPin),
                  subtitle: Text(
                    p.hasPin ? l10n.pinEnabledSub : l10n.pinDisabledSub,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _setPinDialog(context),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.biometricUnlock),
                  subtitle: Text(
                    l10n.biometricSub,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.biometricEnabled,
                  onChanged: (v) => _toggleBiometric(context, v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Smart Local Reminders
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.remindersTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l10n.remindersSubtitle, style: Theme.of(context).textTheme.bodySmall),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderRestockTitle),
                  subtitle: Text(
                    l10n.reminderRestockSub,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.reminderRestockEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    state.setReminderStrings(
                      reminderStringsFromL10n(l10n, p.reminderPeriodDaysBefore),
                    );
                    await state.updateProfile(
                      p.copyWith(reminderRestockEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderPeriodTitle),
                  subtitle: Text(
                    l10n.reminderPeriodSub(p.reminderPeriodDaysBefore),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.reminderPeriodEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    state.setReminderStrings(
                      reminderStringsFromL10n(l10n, p.reminderPeriodDaysBefore),
                    );
                    await state.updateProfile(
                      p.copyWith(reminderPeriodEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderFertileTitle),
                  subtitle: Text(
                    l10n.reminderFertileSub,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.reminderFertileEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    state.setReminderStrings(
                      reminderStringsFromL10n(l10n, p.reminderPeriodDaysBefore),
                    );
                    await state.updateProfile(
                      p.copyWith(reminderFertileEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderBbtTitle),
                  subtitle: Text(
                    l10n.reminderBbtSub(bbtTimeStr),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: p.reminderBbtEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    state.setReminderStrings(
                      reminderStringsFromL10n(l10n, p.reminderPeriodDaysBefore),
                    );
                    await state.updateProfile(
                      p.copyWith(reminderBbtEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                if (p.reminderBbtEnabled)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: palette.primaryInk,
                        minimumSize: const Size(0, 48),
                      ),
                      onPressed: () => _pickBbtTime(context),
                      icon: const Icon(Icons.schedule_rounded, size: 17),
                      label: Text(l10n.changeTime(bbtTimeStr)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Local Backup & Restore
          LunaCard(
            key: const ValueKey('backup-restore-card'),
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.backup_rounded, color: palette.primaryInk, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.backupTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.backupSubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  p.lastBackupAt != null
                      ? l10n.lastBackedUp(
                          formatLocalizedDate(
                            p.lastBackupAt!.toLocal(),
                            'MMM d, yyyy',
                            l10n.localeName,
                          ),
                        )
                      : l10n.lastBackedUpNever,
                  key: const ValueKey('last-backup-label'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: palette.textSecondary,
                      ),
                ),
                if (p.isBackupOverdue) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const ValueKey('backup-overdue-badge'),
                    padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                    decoration: BoxDecoration(
                      color: LunaChartColors.progesterone.withValues(
                        alpha: palette.brightness == Brightness.dark ? 0.16 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: LunaChartColors.progesterone.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: LunaChartColors.progesteroneInk(palette.brightness),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.backupOverdueBadge,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  height: 1.3,
                                  color: palette.textPrimary,
                                ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('backup-overdue-dismiss-btn'),
                          tooltip: l10n.dismiss,
                          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                          onPressed: state.dismissBackupReminder,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('export-backup-btn'),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: palette.onPrimary,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _exportBackup(context),
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.exportBackup,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('restore-backup-btn'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.primaryInk,
                          side: BorderSide(color: palette.primaryInk.withValues(alpha: 0.6)),
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _restoreBackup(context),
                        icon: const Icon(Icons.restore_rounded, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.restoreBackup,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surfaceAlt.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: LunaChartColors.fertileInk(palette.brightness),
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.offlineBadge,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingCounter extends StatelessWidget {
  const _SettingCounter({
    required this.palette,
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final LunaPalette palette;
  final String label;
  final String value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.25),
            ),
          ),
          SquishTap(
            pressedScale: 0.84,
            selectionHaptic: true,
            semanticLabel: '$label -',
            onTap: onDec,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove_rounded, size: 18, color: palette.primaryInk),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: LunaBumpValue(
                  value: value,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
            ),
          ),
          SquishTap(
            pressedScale: 0.84,
            selectionHaptic: true,
            semanticLabel: '$label +',
            onTap: onInc,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_rounded, size: 18, color: palette.primaryInk),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
