import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import '../widgets/luna_motion.dart';
import '../widgets/mode_switcher.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.state});
  final AppState state;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  final TextEditingController _nameCtrl = TextEditingController();
  late final AnimationController _heroFloat;

  static const int _totalSteps = 5;
  int _step = 0;

  AppMode _mode = AppMode.trackCycle;
  DateTime _lastPeriod = addDays(todayDate(), -12);
  DateTime _dueDate = addDays(todayDate(), 180);
  int _cycleLength = 28;
  int _periodLength = 5;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _heroFloat = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
    _nameCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _heroFloat.dispose();
    super.dispose();
  }

  void _goTo(int nextStep) {
    FocusScope.of(context).unfocus();
    final target = nextStep.clamp(0, _totalSteps - 1);
    HapticFeedback.lightImpact();
    setState(() => _step = target);
    _pageCtrl.animateToPage(
      target,
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
    );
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
    HapticFeedback.selectionClick();
    setState(() {
      if (isDue) {
        _dueDate = dateOnly(picked);
      } else {
        _lastPeriod = dateOnly(picked);
      }
    });
  }

  Future<void> _finish() async {
    if (_saving) return;
    HapticFeedback.mediumImpact();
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

  String _liveGreeting() {
    final name = _nameCtrl.text.trim();
    final hour = DateTime.now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return name.isEmpty ? prefix : '$prefix, $name';
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final isLast = _step == _totalSteps - 1;

    return Scaffold(
      backgroundColor: palette.background,
      body: LunaAmbientBackground(
        palette: palette,
        child: SafeArea(
          child: Column(
            children: [
              // Minimal top navigation + expanding capsule progress dots
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: AnimatedOpacity(
                        opacity: _step > 0 ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        child: _step > 0
                            ? SquishTap(
                                pressedScale: 0.85,
                                selectionHaptic: true,
                                onTap: () => _goTo(_step - 1),
                                child: FrostedGlassContainer(
                                  palette: palette,
                                  borderRadius: BorderRadius.circular(999),
                                  blurSigma: 14,
                                  child: Center(
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      size: 20,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_totalSteps, (i) {
                          final active = i == _step;
                          final done = i < _step;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 340),
                            curve: Curves.easeOutBack,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 7,
                            width: active ? 28 : 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? palette.primary
                                  : (done
                                      ? palette.primary.withValues(alpha: 0.45)
                                      : palette.border),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: _step == 1
                          ? TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(44, 44),
                              ),
                              onPressed: () {
                                _nameCtrl.clear();
                                _goTo(2);
                              },
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // One-by-one animated slide deck
              Expanded(
                child: PageView(
                  controller: _pageCtrl,
                  physics: kLunaScrollPhysics,
                  onPageChanged: (i) {
                    if (_step != i) {
                      HapticFeedback.selectionClick();
                      setState(() => _step = i);
                    }
                  },
                  children: [
                    _buildWelcomeSlide(context, palette),
                    _buildNameSlide(context, palette),
                    _buildFocusSlide(context, palette),
                    _buildDateSlide(context, palette),
                    _buildRhythmSlide(context, palette),
                  ],
                ),
              ),

              // Bottom floating bubbly CTA pill
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
                child: SquishTap(
                  pressedScale: 0.94,
                  onTap: _saving
                      ? null
                      : () {
                          if (isLast) {
                            _finish();
                          } else {
                            _goTo(_step + 1);
                          }
                        },
                  child: Container(
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          palette.primary,
                          Color.lerp(palette.primary, palette.secondary, 0.35)!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: palette.primary.withValues(alpha: 0.38),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Row(
                        key: ValueKey('cta-$_step-$_saving'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _saving
                                ? 'Preparing Rosava...'
                                : _step == 0
                                    ? "Let's begin"
                                    : isLast
                                        ? 'Start tracking'
                                        : 'Continue',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (!_saving) ...[
                            const SizedBox(width: 8),
                            Icon(
                              isLast
                                  ? Icons.auto_awesome_rounded
                                  : Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSlide(BuildContext context, LunaPalette palette) {
    return SingleChildScrollView(
      physics: kLunaScrollPhysics,
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 16),
      child: Column(
        children: [
          const SizedBox(height: 18),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _heroFloat,
              builder: (context, _) {
                final t = _heroFloat.value;
                return SizedBox(
                  height: 230,
                  width: 230,
                  child: CustomPaint(
                    painter: _LunaWelcomeOrbitPainter(
                      palette: palette,
                      phase: t,
                    ),
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(0, math.sin(t * math.pi) * -8),
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                palette.primary,
                                Color.lerp(palette.primary, palette.secondary, 0.42)!,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: palette.primary.withValues(alpha: 0.40),
                                blurRadius: 34,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.nightlight_round,
                            color: Colors.white,
                            size: 56,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Meet Rosava',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your cycle, fertility, and wellness space—designed to stay calm, beautiful, and completely yours.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15.5,
                  color: palette.textSecondary,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              _TrustPill(palette: palette, icon: Icons.wifi_off_rounded, label: '100% offline'),
              _TrustPill(palette: palette, icon: Icons.lock_rounded, label: 'No account'),
              _TrustPill(palette: palette, icon: Icons.auto_awesome_rounded, label: 'Ad-free'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNameSlide(BuildContext context, LunaPalette palette) {
    return SingleChildScrollView(
      physics: kLunaScrollPhysics,
      padding: const EdgeInsets.fromLTRB(26, 36, 26, 16),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(Icons.waving_hand_rounded, color: palette.primary, size: 32),
          ),
          const SizedBox(height: 24),
          Text(
            'What should Rosava\ncall you?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: 1.18,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Saved strictly on this phone for your daily greeting.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 30),
          LunaCard(
            palette: palette,
            radius: 28,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: TextField(
              controller: _nameCtrl,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Name or nickname',
                hintStyle: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondary.withValues(alpha: 0.7),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 22),
          FrostedGlassContainer(
            palette: palette,
            borderRadius: BorderRadius.circular(999),
            blurSigma: 12,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: LunaBumpValue(
              value: _liveGreeting(),
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: palette.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusSlide(BuildContext context, LunaPalette palette) {
    return SingleChildScrollView(
      physics: kLunaScrollPhysics,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'What brings you\nhere today?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: 1.18,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick one to personalize Rosava. Switch anytime later.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 24),
          LunaCard(
            palette: palette,
            radius: 30,
            padding: const EdgeInsets.all(14),
            child: ModeSwitcherPill(
              palette: palette,
              selected: _mode,
              onChanged: (m) => setState(() => _mode = m),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSlide(BuildContext context, LunaPalette palette) {
    final isPreg = _mode == AppMode.pregnancy;
    final selectedDate = isPreg ? _dueDate : _lastPeriod;
    final pregPreview = CycleEngine.computePregnancy(
      profile: UserProfile(mode: AppMode.pregnancy, dueDate: _dueDate),
    );

    return SingleChildScrollView(
      physics: kLunaScrollPhysics,
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
      child: Column(
        children: [
          Text(
            isPreg
                ? 'When is your\nestimated due date?'
                : 'When did your last\nperiod start?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: 1.18,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            isPreg
                ? 'Used locally to calculate weeks and trimester.'
                : 'Helps Rosava map your current Cycle Day right away.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 30),
          SquishTap(
            pressedScale: 0.94,
            onTap: () => _pickDate(isDue: isPreg),
            child: LunaCard(
              palette: palette,
              radius: 36,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: palette.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      DateFormat('MMMM').format(selectedDate).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: palette.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LunaBumpValue(
                    value: '${selectedDate.day}',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: palette.textPrimary,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEEE · yyyy').format(selectedDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_calendar_rounded, size: 17, color: palette.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Tap to change date',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: palette.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isPreg) ...[
            const SizedBox(height: 20),
            FrostedGlassContainer(
              palette: palette,
              borderRadius: BorderRadius.circular(999),
              blurSigma: 12,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Text(
                'Week ${pregPreview.weeks} + ${pregPreview.daysRemainder}d · Trimester ${pregPreview.trimester}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: palette.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRhythmSlide(BuildContext context, LunaPalette palette) {
    final isPreg = _mode == AppMode.pregnancy;
    if (isPreg) {
      final preg = CycleEngine.computePregnancy(
        profile: UserProfile(mode: AppMode.pregnancy, dueDate: _dueDate),
      );
      final name = _nameCtrl.text.trim();
      return SingleChildScrollView(
        physics: kLunaScrollPhysics,
        padding: const EdgeInsets.fromLTRB(26, 36, 26, 16),
        child: Column(
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.celebration_rounded, color: palette.primary, size: 38),
            ),
            const SizedBox(height: 22),
            Text(
              name.isEmpty ? "You're all set!" : "You're all set, $name!",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 10),
            Text(
              'Track every week, symptom, and milestone privately right on your device.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.5),
            ),
            const SizedBox(height: 28),
            LunaCard(
              palette: palette,
              radius: 30,
              child: Column(
                children: [
                  Text(
                    '${preg.weeks}w ${preg.daysRemainder}d',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trimester ${preg.trimester} · ${preg.daysRemaining} days to go',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final estNext = addDays(_lastPeriod, _cycleLength);
    return SingleChildScrollView(
      physics: kLunaScrollPhysics,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        children: [
          Text(
            "What's your usual\ncycle rhythm?",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: 1.18,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rosava learns automatically from the dates you log.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 26),
          _BubblyStepperCard(
            palette: palette,
            label: 'Cycle length',
            hint: 'Days from period start to next',
            value: '$_cycleLength days',
            onDec: () => setState(() => _cycleLength = (_cycleLength - 1).clamp(21, 45)),
            onInc: () => setState(() => _cycleLength = (_cycleLength + 1).clamp(21, 45)),
          ),
          const SizedBox(height: 14),
          _BubblyStepperCard(
            palette: palette,
            label: 'Period length',
            hint: 'Typical days of bleeding',
            value: '$_periodLength days',
            onDec: () => setState(() => _periodLength = (_periodLength - 1).clamp(2, 10)),
            onInc: () => setState(() => _periodLength = (_periodLength + 1).clamp(2, 10)),
          ),
          const SizedBox(height: 20),
          FrostedGlassContainer(
            palette: palette,
            borderRadius: BorderRadius.circular(999),
            blurSigma: 12,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: LunaBumpValue(
              value: 'Next period est. ${DateFormat('MMM d').format(estNext)}',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: palette.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  const _TrustPill({
    required this.palette,
    required this.icon,
    required this.label,
  });

  final LunaPalette palette;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FrostedGlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(999),
      blurSigma: 12,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: palette.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BubblyStepperCard extends StatelessWidget {
  const _BubblyStepperCard({
    required this.palette,
    required this.label,
    required this.hint,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final LunaPalette palette;
  final String label;
  final String hint;
  final String value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      palette: palette,
      radius: 28,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SquishTap(
                pressedScale: 0.78,
                selectionHaptic: true,
                onTap: onDec,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove_rounded, size: 22, color: palette.primary),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: LunaBumpValue(
                      value: value,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              SquishTap(
                pressedScale: 0.78,
                selectionHaptic: true,
                onTap: onInc,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_rounded, size: 22, color: palette.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LunaWelcomeOrbitPainter extends CustomPainter {
  _LunaWelcomeOrbitPainter({required this.palette, required this.phase});
  final LunaPalette palette;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // Soft breathing halo rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = palette.primary.withValues(alpha: 0.16);
    canvas.drawCircle(c, 74 + phase * 6, ringPaint);
    canvas.drawCircle(c, 98 - phase * 4, ringPaint..color = palette.secondary.withValues(alpha: 0.13));

    // Gently orbiting sparkle dots
    final dotColors = [
      palette.primary,
      palette.secondary,
      palette.accentLuteal,
      palette.accentFertile,
    ];
    for (var i = 0; i < 4; i++) {
      final angle = (phase * 0.45 + i * 0.5) * math.pi;
      final r = i.isEven ? 74 + phase * 6 : 98 - phase * 4;
      final pos = Offset(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);
      canvas.drawCircle(
        pos,
        i.isEven ? 6.0 : 4.5,
        Paint()..color = dotColors[i].withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LunaWelcomeOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.palette.id != palette.id;
}
