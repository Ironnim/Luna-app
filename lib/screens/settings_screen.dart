import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import '../theme/luna_theme.dart';
import '../widgets/luna_motion.dart';
import '../widgets/mode_switcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  Future<void> _editName(BuildContext context) async {
    final ctrl = TextEditingController(text: state.profile.displayName);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Display Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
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
    final ctrl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.profile.hasPin ? 'Change 4-Digit PIN' : 'Set 4-Digit PIN'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Enter 4 digits'),
        ),
        actions: [
          if (state.profile.hasPin)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'REMOVE'),
              child: const Text('Remove PIN'),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final pin = ctrl.text.trim();
              if (RegExp(r'^\d{4}$').hasMatch(pin)) {
                Navigator.pop(ctx, pin);
              }
            },
            child: const Text('Save'),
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
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.profile.reminderBbtHour,
        minute: state.profile.reminderBbtMinute,
      ),
    );
    if (picked == null) return;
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
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text('Personalize themes, privacy & offline reminders', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),

          // Profile
          LunaCard(
            palette: palette,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile & Mode', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: palette.primarySoft,
                    child: Icon(Icons.person_rounded, color: palette.primary),
                  ),
                  title: const Text('Display Name'),
                  subtitle: Text(p.displayName.isEmpty ? 'Not set (generic greeting)' : p.displayName),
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
                    title: const Text('Estimated Due Date'),
                    subtitle: Text(DateFormat('MMMM d, yyyy').format(state.pregnancy.dueDate)),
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
                Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Instant live theme switching, saved locally', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                ...LunaPalette.all.map((t) {
                  final selected = t.id == p.themeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SquishTap(
                      pressedScale: 0.96,
                      selectionHaptic: true,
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
                            // Dual-swatch preview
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
                                  Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  Text(t.subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5)),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(Icons.check_circle_rounded, color: palette.primary, size: 22),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Divider(height: 18),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Fahrenheit (°F)'),
                  subtitle: Text(
                    p.tempUnit == TempUnit.fahrenheit ? 'Currently showing °F' : 'Currently showing °C',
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
                Text('Cycle Defaults', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _SettingCounter(
                  label: 'Cycle length',
                  value: '${p.defaultCycleLength} days',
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
                  label: 'Period length',
                  value: '${p.defaultPeriodLength} days',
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
                  label: 'Luteal phase',
                  value: '${p.defaultLutealLength} days',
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
                Text('Privacy & App Lock', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.pin_rounded, color: palette.primary),
                  title: Text(p.hasPin ? 'PIN Lock enabled' : 'Set 4-Digit PIN'),
                  subtitle: Text(
                    p.hasPin ? 'Tap to change or remove PIN' : 'Protect Luna on launch',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _setPinDialog(context),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Biometric Unlock'),
                  subtitle: Text(
                    'Fingerprint / Face unlock on launch',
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
                Text('Smart Local Reminders', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Scheduled privately on your device', style: Theme.of(context).textTheme.bodySmall),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Upcoming Period'),
                  subtitle: Text('${p.reminderPeriodDaysBefore} days before estimated start', style: Theme.of(context).textTheme.bodySmall),
                  value: p.reminderPeriodEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    await state.updateProfile(
                      p.copyWith(reminderPeriodEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fertile Window Start'),
                  subtitle: Text('Alert when fertile window begins', style: Theme.of(context).textTheme.bodySmall),
                  value: p.reminderFertileEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
                    await state.updateProfile(
                      p.copyWith(reminderFertileEnabled: v),
                      reschedule: true,
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily BBT Logging'),
                  subtitle: Text('Every morning at $bbtTimeStr', style: Theme.of(context).textTheme.bodySmall),
                  value: p.reminderBbtEnabled,
                  onChanged: (v) async {
                    if (v) await NotificationService.instance.requestPermissions();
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
                      onPressed: () => _pickBbtTime(context),
                      icon: const Icon(Icons.schedule_rounded, size: 17),
                      label: Text('Change time ($bbtTimeStr)'),
                    ),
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
                Icon(Icons.shield_rounded, color: palette.accentFertile, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Luna v1.0.0 · Strictly offline.\nNo INTERNET permission, no cloud sync, no ads, no telemetry.',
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
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final String label;
  final String value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          SquishTap(
            pressedScale: 0.80,
            selectionHaptic: true,
            onTap: onDec,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.remove_rounded, size: 18, color: cs.primary),
            ),
          ),
          SizedBox(
            width: 72,
            child: LunaBumpValue(
              value: value,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
          ),
          SquishTap(
            pressedScale: 0.80,
            selectionHaptic: true,
            onTap: onInc,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, size: 18, color: cs.primary),
            ),
          ),
        ],
      ),
    );
  }
}
