import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import '../widgets/luna_motion.dart';
import '../widgets/mode_switcher.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.state});
  final AppState state;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  AppMode _mode = AppMode.trackCycle;
  DateTime _lastPeriod = addDays(todayDate(), -12);
  DateTime _dueDate = addDays(todayDate(), 180);
  int _cycleLength = 28;
  int _periodLength = 5;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final now = DateTime.now();
    final initial = isDue ? _dueDate : _lastPeriod;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: isDue ? now : now.subtract(const Duration(days: 120)),
      lastDate: isDue ? now.add(const Duration(days: 300)) : now,
    );
    if (picked == null) return;
    setState(() {
      if (isDue) {
        _dueDate = dateOnly(picked);
      } else {
        _lastPeriod = dateOnly(picked);
      }
    });
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    await widget.state.completeOnboarding(
      displayName: _nameCtrl.text,
      mode: _mode,
      lastPeriodDate: _lastPeriod,
      cycleLength: _cycleLength,
      periodLength: _periodLength,
      dueDate: _mode == AppMode.pregnancy ? _dueDate : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: ListView(
          physics: kLunaScrollPhysics,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 36),
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [palette.primary, palette.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.nightlight_round, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome to Luna', style: Theme.of(context).textTheme.headlineMedium),
                      Text(
                        'Private · 100% offline · Ad-free',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            LunaCard(
              palette: palette,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What should Luna call you?', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Stored strictly on your device for your daily greeting. Leave blank if you prefer.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'Your first name or nickname',
                      prefixIcon: Icon(Icons.person_outline_rounded, color: palette.primary),
                      filled: true,
                      fillColor: palette.surfaceAlt.withValues(alpha: 0.55),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: palette.border),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LunaCard(
              palette: palette,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Choose your focus', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Switch anytime from the Home header or Settings.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  ModeSwitcherPill(
                    palette: palette,
                    selected: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LunaCard(
              palette: palette,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _mode == AppMode.pregnancy ? 'Estimated due date' : 'Your cycle basics',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (_mode == AppMode.pregnancy)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: palette.primarySoft,
                        child: Icon(Icons.event_rounded, color: palette.primary),
                      ),
                      title: const Text('Estimated Due Date'),
                      subtitle: Text(DateFormat('MMMM d, yyyy').format(_dueDate)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickDate(isDue: true),
                    )
                  else ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: palette.primarySoft,
                        child: Icon(Icons.calendar_today_rounded, color: palette.primary, size: 20),
                      ),
                      title: const Text('Last period start date'),
                      subtitle: Text(DateFormat('MMMM d, yyyy').format(_lastPeriod)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickDate(isDue: false),
                    ),
                    const Divider(height: 20),
                    _StepperRow(
                      label: 'Typical cycle length',
                      value: '$_cycleLength days',
                      palette: palette,
                      onDec: () => setState(() => _cycleLength = (_cycleLength - 1).clamp(21, 45)),
                      onInc: () => setState(() => _cycleLength = (_cycleLength + 1).clamp(21, 45)),
                    ),
                    const SizedBox(height: 12),
                    _StepperRow(
                      label: 'Typical period length',
                      value: '$_periodLength days',
                      palette: palette,
                      onDec: () => setState(() => _periodLength = (_periodLength - 1).clamp(2, 10)),
                      onInc: () => setState(() => _periodLength = (_periodLength + 1).clamp(2, 10)),
                    ),
                  ],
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
                  Icon(Icons.verified_user_rounded, color: palette.accentFertile, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No accounts, no cloud sync, no ads, and zero internet permission. Everything stays inside local SQLite on your phone.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _saving ? null : _finish,
                child: Text(
                  _saving ? 'Setting up Luna...' : 'Get Started',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.palette,
    required this.onDec,
    required this.onInc,
  });

  final String label;
  final String value;
  final LunaPalette palette;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.titleSmall)),
        IconButton.filledTonal(
          style: IconButton.styleFrom(
            backgroundColor: palette.surfaceAlt,
            foregroundColor: palette.primary,
          ),
          onPressed: onDec,
          icon: const Icon(Icons.remove_rounded, size: 18),
        ),
        SizedBox(
          width: 72,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        IconButton.filledTonal(
          style: IconButton.styleFrom(
            backgroundColor: palette.surfaceAlt,
            foregroundColor: palette.primary,
          ),
          onPressed: onInc,
          icon: const Icon(Icons.add_rounded, size: 18),
        ),
      ],
    );
  }
}
