import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import '../widgets/daily_log_sheet.dart';
import '../widgets/hormone_curve_painter.dart';
import '../widgets/luna_motion.dart';
import '../widgets/mode_switcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenTab,
    this.referenceToday,
  });

  final AppState state;
  final ValueChanged<int> onOpenTab;

  /// Optional override for deterministic widget tests. Defaults to [todayDate].
  final DateTime? referenceToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = state.palette;
    final mode = state.profile.mode;
    final today = dateOnly(referenceToday ?? todayDate());
    final activeDate = state.selectedDate;
    final pred = state.prediction;
    final preg = state.pregnancy;
    final activeLog = state.logFor(activeDate);
    final smartPeriod = state.smartPeriodStatus(activeDate);
    final isNight = state.isNightMode;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: kLunaScrollPhysics,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedGreeting(l10n, state.profile.displayName),
                      style: Theme.of(context).textTheme.headlineMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formatLocalizedDate(today, 'EEEE, MMMM d', l10n.localeName),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: l10n.nightModeToggleTooltip,
                child: SquishTap(
                  key: const ValueKey('night-mode-toggle'),
                  pressedScale: 0.88,
                  semanticLabel: l10n.nightModeToggleTooltip,
                  onTap: state.toggleNightMode,
                  child: FrostedGlassContainer(
                    palette: palette,
                    borderRadius: BorderRadius.circular(999),
                    padding: EdgeInsets.zero,
                    blurSigma: 14,
                    borderColor: palette.primary.withValues(alpha: 0.28),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, anim) => RotationTransition(
                            turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                          child: Icon(
                            isNight ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                            key: ValueKey(isNight),
                            color: isNight ? LunaChartColors.progesterone : palette.primaryInk,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LunaPopIn(
            delayMs: 40,
            child: ModePickerButton(
              palette: palette,
              selected: mode,
              onChanged: state.setMode,
            ),
          ),
          const SizedBox(height: 16),
          LunaFadeSlideSwitcher(
            duration: lunaDuration(context, 220),
            child: Column(
              key: ValueKey(mode),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: mode == AppMode.pregnancy
                  ? [
                      LunaPopIn(
                        delayMs: 30,
                        child: _PregnancyHeroCard(palette: palette, status: preg),
                      ),
                      const SizedBox(height: 14),
                      LunaPopIn(
                        delayMs: 60,
                        child: _PregnancyInsightCard(palette: palette, status: preg),
                      ),
                    ]
                  : [
                      LunaPopIn(
                        delayMs: 25,
                        child: _WeekStripCard(
                          palette: palette,
                          prediction: pred,
                          selectedDate: activeDate,
                          today: today,
                          onSelect: state.selectDate,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LunaPopIn(
                        delayMs: 50,
                        child: HormoneCurveCard(
                          palette: palette,
                          prediction: pred,
                          activeDate: activeDate,
                          mode: mode,
                          hasLoggedPeriods: state.periodDays.isNotEmpty,
                          onLogFirstPeriod: () => state.startNewPeriod(activeDate),
                        ),
                      ),
                      if (state.periodDays.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        LunaPopIn(
                          delayMs: 75,
                          child: _NowWhatPhaseCard(
                            palette: palette,
                            phase: pred.phaseFor(activeDate),
                          ),
                        ),
                        const SizedBox(height: 14),
                        LunaPopIn(
                          delayMs: 100,
                          child: _DynamicInsightCard(
                            palette: palette,
                            prediction: pred,
                            activeDate: activeDate,
                            mode: mode,
                            latestLh: state.lhTests.isNotEmpty ? state.lhTests.first : null,
                          ),
                        ),
                      ],
                    ],
            ),
          ),
          const SizedBox(height: 18),
          Text(l10n.quickActions, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (mode == AppMode.pregnancy) ...[
            Row(
              children: [
                Expanded(
                  child: _CompactActionTile(
                    palette: palette,
                    icon: Icons.edit_note_rounded,
                    color: palette.primaryInk,
                    title: l10n.dailyLogsShort,
                    subtitle: activeLog.symptoms.isEmpty
                        ? l10n.flowCmMood
                        : '${activeLog.symptoms.length}',
                    onTap: () => showDailyLogSheet(context, state: state, date: activeDate),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CompactActionTile(
                    palette: palette,
                    icon: Icons.calendar_month_rounded,
                    color: LunaChartColors.fertileInk(palette.brightness),
                    title: l10n.navCalendar,
                    subtitle: l10n.pregCalendarSub(
                      formatLocalizedShortDate(preg.dueDate, l10n),
                    ),
                    onTap: () => onOpenTab(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _CompactActionTile(
                    palette: palette,
                    icon: Icons.favorite_outline_rounded,
                    color: LunaChartColors.ovulationInk(palette.brightness),
                    title: l10n.intimacy,
                    subtitle: activeLog.intimacy?.label ?? l10n.logToday,
                    onTap: () => showDailyLogSheet(
                      context,
                      state: state,
                      date: activeDate,
                      focusIntimacy: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CompactActionTile(
                    palette: palette,
                    icon: Icons.event_available_rounded,
                    color: LunaChartColors.progesteroneInk(palette.brightness),
                    title: l10n.pregDueDateAction,
                    subtitle: l10n.pregUpdateInSettings,
                    onTap: () => onOpenTab(4),
                  ),
                ),
              ],
            ),
          ] else ...[
            // Top Row: Full-Width Smart Period Hero Bar (3-state state machine)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: _SmartPeriodHeroBar(
                state: state,
                status: smartPeriod,
                activeDate: activeDate,
                onOpenDailyLog: () => showDailyLogSheet(
                  context,
                  state: state,
                  date: activeDate,
                ),
                onOpenTimerSheet: () => _showProductTimerSheet(context, state),
              ),
            ),
            const SizedBox(height: 12),
            // Bottom Row: 3 Equal Compact Tiles side-by-side (zero truncation, reserved minHeight)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 112),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _CompactTripleTile(
                        palette: palette,
                        icon: Icons.camera_alt_rounded,
                        color: LunaChartColors.ovulationInk(palette.brightness),
                        title: l10n.scanLhShort,
                        subtitle: state.lhTests.isEmpty
                            ? l10n.autoTcRatio
                            : l10n.lastTc(state.lhTests.first.tcRatio.toStringAsFixed(2)),
                        onTap: () => onOpenTab(3),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CompactTripleTile(
                        palette: palette,
                        icon: Icons.thermostat_rounded,
                        color: LunaChartColors.progesteroneInk(palette.brightness),
                        title: l10n.logBbtShort,
                        subtitle: activeLog.bbtCelsius != null
                            ? state.profile.tempUnit.displayTemp(activeLog.bbtCelsius!)
                            : l10n.morningTemp,
                        onTap: () => showDailyLogSheet(
                          context,
                          state: state,
                          date: activeDate,
                          focusBbt: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CompactTripleTile(
                        palette: palette,
                        icon: Icons.edit_note_rounded,
                        color: LunaChartColors.fertileInk(palette.brightness),
                        title: l10n.dailyLogsShort,
                        subtitle: activeLog.hasAnyData ? l10n.editEntries : l10n.flowCmMood,
                        onTap: () => showDailyLogSheet(
                          context,
                          state: state,
                          date: activeDate,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Intimacy & Notes (tight 12px spacing above, zero empty gap)
            LunaCard(
              palette: palette,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () => showDailyLogSheet(
                context,
                state: state,
                date: activeDate,
                focusIntimacy: true,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LunaChartColors.ovulationLh.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: LunaChartColors.ovulationInk(palette.brightness),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.intimacyNotes, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 1),
                        Text(
                          activeLog.intimacy != null && activeLog.intimacy != IntimacyType.none
                              ? l10n.loggedIntimacy(activeLog.intimacy!.label)
                              : l10n.tapToLogIntimacy(
                                  formatLocalizedShortDate(activeDate, l10n),
                                ),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.28),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
                ],
              ),
            ),
          ],
          if (mode == AppMode.ttc && state.lhTests.isNotEmpty) ...[
            const SizedBox(height: 12),
            LunaCard(
              palette: palette,
              padding: const EdgeInsets.all(14),
              onTap: () => onOpenTab(3),
              child: Row(
                children: [
                  Icon(
                    Icons.biotech_rounded,
                    color: LunaChartColors.ovulationInk(palette.brightness),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.latestLhStrip(state.lhTests.first.tag.label),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          l10n.latestLhStripSub(
                            state.lhTests.first.tcRatio.toStringAsFixed(2),
                            formatLocalizedShortDate(state.lhTests.first.date, l10n),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.compare,
                    style: TextStyle(
                      color: palette.primaryInk,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmartPeriodHeroBar extends StatelessWidget {
  const _SmartPeriodHeroBar({
    required this.state,
    required this.status,
    required this.activeDate,
    required this.onOpenDailyLog,
    required this.onOpenTimerSheet,
  });

  final AppState state;
  final SmartPeriodStatus status;
  final DateTime activeDate;
  final VoidCallback onOpenDailyLog;
  final VoidCallback onOpenTimerSheet;

  String _formatRemaining(DateTime end) {
    final diff = end.difference(DateTime.now());
    if (diff.inMinutes <= 0) return '0m';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = state.palette;
    final b = palette.brightness;
    const coral = LunaChartColors.periodEstrogen;
    final coralInk = LunaChartColors.periodInk(b);
    const indigo = LunaChartColors.ovulationLh;
    final indigoInk = LunaChartColors.ovulationInk(b);

    if (status.state == SmartPeriodState.activePeriod) {
      final hasTimer = state.profile.hasActiveProductTimer;
      final timerLabel = hasTimer
          ? l10n.timerActiveLabel(_formatRemaining(state.profile.productTimerEnd!))
          : l10n.timerChipLabel;

      return LunaCard(
        key: const ValueKey('smart-period-active'),
        palette: palette,
        color: coral.withValues(alpha: b == Brightness.dark ? 0.20 : 0.09),
        borderColor: coral.withValues(alpha: 0.45),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        onTap: onOpenDailyLog,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: b == Brightness.dark ? const Color(0xFFBC3557) : const Color(0xFFD43A5B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.activePeriodTitle(status.dayNumber, status.totalDays),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: coralInk,
                              height: 1.25,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.activePeriodTapHint,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: coralInk),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SquishTap(
                  key: const ValueKey('period-ended-btn'),
                  pressedScale: 0.94,
                  semanticLabel: l10n.noBleedingEnded,
                  onTap: () => state.endPeriodFrom(activeDate),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: coralInk.withValues(alpha: 0.48), width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline_rounded, size: 17, color: coralInk),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.noBleedingEnded,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                color: coralInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SquishTap(
                  key: const ValueKey('product-timer-chip'),
                  pressedScale: 0.94,
                  semanticLabel: timerLabel,
                  onTap: onOpenTimerSheet,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: hasTimer
                            ? (b == Brightness.dark ? indigo : const Color(0xFF4350D6))
                            : palette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: hasTimer
                              ? (b == Brightness.dark ? indigo : const Color(0xFF4350D6))
                              : indigoInk.withValues(alpha: 0.48),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasTimer ? Icons.timer_rounded : Icons.timer_outlined,
                            size: 17,
                            color: hasTimer
                                ? (b == Brightness.dark ? const Color(0xFF14101C) : Colors.white)
                                : indigoInk,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            timerLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: hasTimer
                                  ? (b == Brightness.dark ? const Color(0xFF14101C) : Colors.white)
                                  : indigoInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (status.state == SmartPeriodState.extendOneDay) {
      return LunaCard(
        key: const ValueKey('smart-period-extend'),
        palette: palette,
        color: coral.withValues(alpha: b == Brightness.dark ? 0.18 : 0.08),
        borderColor: coral.withValues(alpha: 0.42),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        onTap: () => state.extendPeriodOneDay(activeDate),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: coral.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.add_circle_outline_rounded, color: coralInk, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.stillBleedingTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: coralInk, height: 1.25),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.stillBleedingSubtitle(
                      formatLocalizedShortDate(activeDate, l10n),
                      status.dayNumber,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: b == Brightness.dark ? coral : const Color(0xFFD43A5B),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '+1d',
                style: TextStyle(
                  color: b == Brightness.dark ? const Color(0xFF1F0D18) : Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // State 1: Start of New Period — rich coral gradient with AA+ white text contrast.
    final startFill = b == Brightness.dark ? const Color(0xFFBC3557) : const Color(0xFFD43A5B);
    return LunaCard(
      key: const ValueKey('smart-period-start'),
      palette: palette,
      color: startFill,
      borderColor: startFill,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      onTap: () => state.startNewPeriod(activeDate),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.logPeriod,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.startPeriodSubtitle(status.usualDays),
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: Colors.white.withValues(alpha: 0.96),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.add_rounded, color: Colors.white, size: 26),
        ],
      ),
    );
  }
}

Future<void> _showProductTimerSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: state.palette.surface,
    sheetAnimationStyle: lunaSheetAnimationStyle(context),
    builder: (ctx) {
      final l10n = ctx.l10n;
      final palette = state.palette;
      final b = palette.brightness;
      final ovInk = LunaChartColors.ovulationInk(b);
      final ovFill = b == Brightness.dark ? LunaChartColors.ovulationLh : const Color(0xFF4350D6);
      final ovFg = b == Brightness.dark ? const Color(0xFF14101C) : Colors.white;
      final hasTimer = state.profile.hasActiveProductTimer;

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.timerSheetTitle, style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(l10n.timerSheetSubtitle, style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 16),
            Row(
              children: [4, 6, 8].map((h) {
                final active = hasTimer && state.profile.productTimerHours == h;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: h == 8 ? 0 : 10),
                    child: SquishTap(
                      pressedScale: 0.94,
                      selected: active,
                      semanticLabel: '${h}h ${l10n.timerHoursOption(h)}',
                      onTap: () async {
                        await state.startProductTimer(
                          h,
                          title: l10n.timerNotifTitle,
                          body: l10n.timerNotifBody(h),
                        );
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.timerStartedSnack(h))),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                        decoration: BoxDecoration(
                          color: active
                              ? ovFill
                              : LunaChartColors.ovulationLh.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: active
                                ? ovFill
                                : ovInk.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${h}h',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: active ? ovFg : ovInk,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.timerHoursOption(h),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.25,
                                color: active ? ovFg.withValues(alpha: 0.90) : palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (hasTimer) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await state.cancelProductTimer();
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.timerCanceledSnack)),
                      );
                    }
                  },
                  icon: const Icon(Icons.close_rounded),
                  label: Text(l10n.timerCancel),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _NowWhatPhaseCard extends StatelessWidget {
  const _NowWhatPhaseCard({required this.palette, required this.phase});

  final LunaPalette palette;
  final CyclePhase phase;

  ({
    String title,
    String summary,
    String tip1,
    String tip2,
    String hormones,
    String symptoms,
    String normal,
    Color accent,
    Color accentInk,
    IconData icon,
  }) _content(AppLocalizations l10n) {
    final b = palette.brightness;
    return switch (phase) {
      CyclePhase.period => (
          title: l10n.phasePeriod,
          summary: l10n.phasePeriodSummary,
          tip1: l10n.phasePeriodTip1,
          tip2: l10n.phasePeriodTip2,
          hormones: l10n.phasePeriodHormones,
          symptoms: l10n.phasePeriodSymptoms,
          normal: l10n.phasePeriodNormal,
          accent: LunaChartColors.periodEstrogen,
          accentInk: LunaChartColors.periodInk(b),
          icon: Icons.water_drop_rounded,
        ),
      CyclePhase.follicular => (
          title: l10n.phaseFollicular,
          summary: l10n.phaseFollicularSummary,
          tip1: l10n.phaseFollicularTip1,
          tip2: l10n.phaseFollicularTip2,
          hormones: l10n.phaseFollicularHormones,
          symptoms: l10n.phaseFollicularSymptoms,
          normal: l10n.phaseFollicularNormal,
          accent: LunaChartColors.fertileWindow,
          accentInk: LunaChartColors.fertileInk(b),
          icon: Icons.wb_twilight_rounded,
        ),
      CyclePhase.fertile || CyclePhase.ovulation => (
          title: localizedPhaseLabel(l10n, phase),
          summary: l10n.phaseOvulationSummary,
          tip1: l10n.phaseOvulationTip1,
          tip2: l10n.phaseOvulationTip2,
          hormones: l10n.phaseOvulationHormones,
          symptoms: l10n.phaseOvulationSymptoms,
          normal: l10n.phaseOvulationNormal,
          accent: LunaChartColors.ovulationLh,
          accentInk: LunaChartColors.ovulationInk(b),
          icon: Icons.auto_awesome_rounded,
        ),
      CyclePhase.luteal => (
          title: l10n.phaseLuteal,
          summary: l10n.phaseLutealSummary,
          tip1: l10n.phaseLutealTip1,
          tip2: l10n.phaseLutealTip2,
          hormones: l10n.phaseLutealHormones,
          symptoms: l10n.phaseLutealSymptoms,
          normal: l10n.phaseLutealNormal,
          accent: LunaChartColors.progesterone,
          accentInk: LunaChartColors.progesteroneInk(b),
          icon: Icons.nights_stay_rounded,
        ),
    };
  }

  void _openLearnMore(BuildContext context, AppLocalizations l10n) {
    final c = _content(l10n);
    final b = palette.brightness;
    final btnBg = b == Brightness.dark ? c.accent : c.accentInk;
    final btnFg = b == Brightness.dark ? const Color(0xFF14101C) : Colors.white;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      sheetAnimationStyle: lunaSheetAnimationStyle(context),
      builder: (ctx) {
        final sheetL10n = ctx.l10n;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          minChildSize: 0.45,
          maxChildSize: 0.90,
          builder: (_, ctrl) => ListView(
            controller: ctrl,
            physics: kLunaScrollPhysics,
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.accent.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(c.icon, color: c.accentInk, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      c.title,
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(c.summary, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 18),
              _EduSection(
                palette: palette,
                accent: LunaChartColors.ovulationInk(b),
                icon: Icons.waves_rounded,
                title: sheetL10n.learnMoreHormones,
                body: c.hormones,
              ),
              const SizedBox(height: 12),
              _EduSection(
                palette: palette,
                accent: LunaChartColors.periodInk(b),
                icon: Icons.spa_rounded,
                title: sheetL10n.learnMoreSymptoms,
                body: c.symptoms,
              ),
              const SizedBox(height: 12),
              _EduSection(
                palette: palette,
                accent: LunaChartColors.fertileInk(b),
                icon: Icons.verified_outlined,
                title: sheetL10n.learnMoreNormal,
                body: c.normal,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: btnBg,
                    foregroundColor: btnFg,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    sheetL10n.gotItButton,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = _content(l10n);

    return LunaCard(
      palette: palette,
      borderColor: c.accent.withValues(alpha: 0.28),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(c.icon, size: 13, color: c.accentInk),
                    const SizedBox(width: 5),
                    Text(
                      l10n.nowWhatHeader,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: c.accentInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  c.title,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            c.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 10),
          _TipLine(accent: c.accent, text: c.tip1),
          const SizedBox(height: 6),
          _TipLine(accent: c.accent, text: c.tip2),
          const SizedBox(height: 2),
          SquishTap(
            pressedScale: 0.96,
            semanticLabel: l10n.whatDoesThisMean,
            onTap: () => _openLearnMore(context, l10n),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.whatDoesThisMean,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: c.accentInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipLine extends StatelessWidget {
  const _TipLine({required this.accent, required this.text});
  final Color accent;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12.5, height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _EduSection extends StatelessWidget {
  const _EduSection({
    required this.palette,
    required this.accent,
    required this.icon,
    required this.title,
    required this.body,
  });

  final LunaPalette palette;
  final Color accent;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: palette.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13, height: 1.42)),
        ],
      ),
    );
  }
}

class _WeekStripCard extends StatefulWidget {
  const _WeekStripCard({
    required this.palette,
    required this.prediction,
    required this.selectedDate,
    required this.today,
    required this.onSelect,
  });

  final LunaPalette palette;
  final CyclePrediction prediction;
  final DateTime selectedDate;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  static const int dayCount = 21;
  static const int todayIndex = 10;
  static const double itemWidth = 54.0;
  static const double itemSpacing = 9.0;
  static const double leadingPadding = 0.0;

  static double centeredOffsetForIndex({
    required int index,
    required double viewportWidth,
    int itemCount = dayCount,
  }) {
    final totalContentWidth = leadingPadding * 2 +
        itemCount * itemWidth +
        (itemCount - 1) * itemSpacing;
    final maxExtent =
        (totalContentWidth - viewportWidth).clamp(0.0, double.infinity);
    final raw = leadingPadding +
        index * (itemWidth + itemSpacing) -
        (viewportWidth - itemWidth) / 2;
    return raw.clamp(0.0, maxExtent);
  }

  @override
  State<_WeekStripCard> createState() => _WeekStripCardState();
}

class _WeekStripCardState extends State<_WeekStripCard> {
  ScrollController? _scrollCtrl;
  double? _lastViewportWidth;
  bool _pendingRecenter = false;

  @override
  void didUpdateWidget(covariant _WeekStripCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final todayIso = toIsoDate(widget.today);
    final todayChanged = todayIso != toIsoDate(oldWidget.today);
    final returnedToToday = toIsoDate(widget.selectedDate) == todayIso &&
        toIsoDate(oldWidget.selectedDate) != todayIso;
    if ((todayChanged || returnedToToday) && !_pendingRecenter) {
      _pendingRecenter = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pendingRecenter = false;
        _recenterToToday(animate: true);
      });
    }
  }

  void _recenterToToday({required bool animate, double? viewportWidth}) {
    final ctrl = _scrollCtrl;
    if (!mounted || ctrl == null || !ctrl.hasClients) return;
    final width = viewportWidth ?? _lastViewportWidth;
    if (width == null || !width.isFinite || width <= 0) return;
    final rawTarget = _WeekStripCard.centeredOffsetForIndex(
      index: _WeekStripCard.todayIndex,
      viewportWidth: width,
    );
    final target = rawTarget.clamp(0.0, ctrl.position.maxScrollExtent);
    final duration = animate ? lunaDuration(context, 280) : Duration.zero;
    if (duration == Duration.zero) {
      ctrl.jumpTo(target);
    } else {
      ctrl.animateTo(
        target,
        duration: duration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.palette;
    final onPrimary = palette.onPrimary;
    final selectedIso = toIsoDate(widget.selectedDate);
    final todayIso = toIsoDate(widget.today);
    final days = List<DateTime>.generate(
      _WeekStripCard.dayCount,
      (i) => addDays(widget.today, i - _WeekStripCard.todayIndex),
    );

    return SizedBox(
      height: 94,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportWidth = constraints.maxWidth;
          final initialOffset = viewportWidth.isFinite && viewportWidth > 0
              ? _WeekStripCard.centeredOffsetForIndex(
                  index: _WeekStripCard.todayIndex,
                  viewportWidth: viewportWidth,
                )
              : 0.0;
          final ctrl = _scrollCtrl ??= ScrollController(
            initialScrollOffset: initialOffset,
          );
          if (_lastViewportWidth == null) {
            _lastViewportWidth = viewportWidth;
          } else if (viewportWidth.isFinite &&
              viewportWidth > 0 &&
              (viewportWidth - _lastViewportWidth!).abs() > 0.5 &&
              !_pendingRecenter) {
            _lastViewportWidth = viewportWidth;
            _pendingRecenter = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _pendingRecenter = false;
              _recenterToToday(animate: false, viewportWidth: viewportWidth);
            });
          }

          return ListView.separated(
            key: const ValueKey('home-date-strip'),
            controller: ctrl,
            physics: kLunaScrollPhysics,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: _WeekStripCard.leadingPadding,
            ),
            itemCount: days.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: _WeekStripCard.itemSpacing),
            itemBuilder: (ctx, i) {
              final d = days[i];
              final iso = toIsoDate(d);
              final isSelected = iso == selectedIso;
              final isToday = iso == todayIso;
              final phase = widget.prediction.phaseFor(d);
              final cd =
                  daysBetween(widget.prediction.currentCycleStart, d) + 1;
              final dotColor = switch (phase) {
                CyclePhase.period => LunaChartColors.periodEstrogen,
                CyclePhase.fertile => LunaChartColors.fertileWindow,
                CyclePhase.ovulation => LunaChartColors.ovulationLh,
                CyclePhase.luteal => LunaChartColors.progesterone,
                CyclePhase.follicular => palette.border,
              };

              return SquishTap(
                key: ValueKey('strip-day-$iso'),
                pressedScale: 0.90,
                selectionHaptic: true,
                selected: isSelected,
                semanticLabel: '${safeWeekdayShort(d, l10n.localeName)} ${d.day}',
                onTap: () => widget.onSelect(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  width: _WeekStripCard.itemWidth,
                  decoration: BoxDecoration(
                    color: isSelected ? palette.primary : palette.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? palette.primary
                          : (isToday
                              ? palette.primary.withValues(alpha: 0.65)
                              : palette.border.withValues(alpha: 0.6)),
                      width: isToday && !isSelected ? 1.6 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: palette.primary.withValues(alpha: 0.30),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: palette.cardShadow,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            safeWeekdayShort(d, l10n.localeName),
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? onPrimary.withValues(alpha: 0.85)
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? onPrimary : palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? onPrimary : dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (cd >= 1 && cd <= 60) ...[
                            const SizedBox(width: 2.5),
                            Text(
                              'D$cd',
                              style: TextStyle(
                                fontSize: 8.8,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? onPrimary.withValues(alpha: 0.85)
                                    : palette.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DynamicInsightCard extends StatelessWidget {
  const _DynamicInsightCard({
    required this.palette,
    required this.prediction,
    required this.activeDate,
    required this.mode,
    this.latestLh,
  });

  final LunaPalette palette;
  final CyclePrediction prediction;
  final DateTime activeDate;
  final AppMode mode;
  final LhTest? latestLh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = palette.brightness;
    final phase = prediction.phaseFor(activeDate);
    final cd = prediction.cycleDayFor(activeDate);
    final daysToOv = prediction.daysUntilOvulation(activeDate);
    final daysToPeriod = prediction.daysUntilNextPeriod(activeDate);

    String headline;
    String subtitle;
    Color accent;
    Color accentInk;

    if (phase == CyclePhase.period) {
      headline = l10n.insightPeriodDay(cd);
      subtitle = l10n.insightPeriodSub(
        formatLocalizedShortDate(prediction.ovulationDate, l10n),
      );
      accent = LunaChartColors.periodEstrogen;
      accentInk = LunaChartColors.periodInk(b);
    } else if (phase == CyclePhase.ovulation) {
      headline = mode == AppMode.ttc ? l10n.insightOvulationTtc : l10n.insightOvulation;
      subtitle = l10n.insightOvulationSub(
        formatLocalizedShortDate(prediction.predictedNextPeriodStart, l10n),
      );
      accent = LunaChartColors.ovulationLh;
      accentInk = LunaChartColors.ovulationInk(b);
    } else if (phase == CyclePhase.fertile) {
      headline = daysToOv > 0
          ? l10n.insightDaysToOvulation(daysToOv)
          : l10n.insightFertileActive;
      subtitle = mode == AppMode.ttc
          ? l10n.insightFertileTtcSub
          : l10n.insightFertileSub(
              formatLocalizedShortDate(prediction.fertileStart, l10n),
              formatLocalizedShortDate(prediction.fertileEnd, l10n),
            );
      accent = LunaChartColors.fertileWindow;
      accentInk = LunaChartColors.fertileInk(b);
    } else if (daysToOv > 0) {
      headline = l10n.insightDaysToOvulation(daysToOv);
      subtitle = l10n.insightFollicularSub(
        formatLocalizedShortDate(prediction.fertileStart, l10n),
      );
      accent = palette.primary;
      accentInk = palette.primaryInk;
    } else {
      headline = daysToPeriod > 0
          ? l10n.insightPeriodInDays(daysToPeriod)
          : l10n.insightPeriodExpectedSoon;
      subtitle = l10n.insightLutealSub(
        prediction.predictedCycleLength,
        prediction.predictedPeriodLength,
      );
      accent = LunaChartColors.progesterone;
      accentInk = LunaChartColors.progesteroneInk(b);
    }

    final ovSourceNote = switch (prediction.ovulationSource) {
      OvulationSource.lhAndBbtConfirmed => l10n.ovSourceConfirmed,
      OvulationSource.peakLhOverride => l10n.ovSourceLh,
      OvulationSource.bbtShiftOverride => l10n.ovSourceBbt,
      OvulationSource.predicted => l10n.ovSourcePredicted(
          prediction.predictedCycleLength,
          prediction.predictedPeriodLength,
        ),
    };

    return LunaCard(
      palette: palette,
      color: palette.surface,
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  headline,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accentInk),
                ),
              ),
              if (prediction.isIrregular)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: LunaChartColors.irregular.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.irregularBadge,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: LunaChartColors.irregularInk(b),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: palette.surfaceAlt.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_graph_rounded, size: 15, color: palette.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    prediction.isIrregular
                        ? l10n.irregularBufferNote(ovSourceNote)
                        : ovSourceNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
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

class _PregnancyHeroCard extends StatelessWidget {
  const _PregnancyHeroCard({required this.palette, required this.status});
  final LunaPalette palette;
  final PregnancyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onPrimary = palette.onPrimary;
    return LunaCard(
      palette: palette,
      color: palette.primary,
      borderColor: palette.primary,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: onPrimary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.pregTrimester(status.trimester),
                  style: TextStyle(color: onPrimary, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.pregDaysLeft(status.daysRemaining),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: onPrimary, fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${status.weeks}w ${status.daysRemainder}d',
            style: TextStyle(
              color: onPrimary,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.pregDueDateLine(
              formatLocalizedDate(status.dueDate, 'MMMM d, yyyy', l10n.localeName),
            ),
            style: TextStyle(color: onPrimary.withValues(alpha: 0.9), fontSize: 13.5),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: status.progress,
              minHeight: 9,
              backgroundColor: onPrimary.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation<Color>(onPrimary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'T1 · 1–13w',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: onPrimary.withValues(alpha: 0.85), fontSize: 10.5),
                ),
              ),
              Flexible(
                child: Text(
                  'T2 · 14–27w',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: onPrimary.withValues(alpha: 0.85), fontSize: 10.5),
                ),
              ),
              Flexible(
                child: Text(
                  'T3 · 28–40w',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: onPrimary.withValues(alpha: 0.85), fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PregnancyInsightCard extends StatelessWidget {
  const _PregnancyInsightCard({required this.palette, required this.status});
  final LunaPalette palette;
  final PregnancyStatus status;

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      palette: palette,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.spa_rounded, color: palette.primaryInk, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status.milestoneTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(status.milestoneDetail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact vertical tile for the 3-up Quick Actions row (Scan LH, Log BBT, Daily Logs).
class _CompactTripleTile extends StatelessWidget {
  const _CompactTripleTile({
    required this.palette,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final LunaPalette palette;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      palette: palette,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, height: 1.25, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.8, height: 1.25),
          ),
        ],
      ),
    );
  }
}

class _CompactActionTile extends StatelessWidget {
  const _CompactActionTile({
    required this.palette,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final LunaPalette palette;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      palette: palette,
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 13, height: 1.25, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.8, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
