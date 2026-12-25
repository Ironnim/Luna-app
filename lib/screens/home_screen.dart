import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_state.dart';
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
  });

  final AppState state;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final palette = state.palette;
    final mode = state.profile.mode;
    final today = todayDate();
    final activeDate = state.selectedDate;
    final pred = state.prediction;
    final preg = state.pregnancy;
    final activeLog = state.logFor(activeDate);
    final isLoggedPeriod = state.periodFor(activeDate) != null;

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
                      state.timeAwareGreeting(),
                      style: Theme.of(context).textTheme.headlineMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('EEEE, MMMM d').format(today),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FrostedGlassContainer(
                palette: palette,
                borderRadius: BorderRadius.circular(999),
                padding: const EdgeInsets.all(11),
                blurSigma: 14,
                borderColor: palette.primary.withValues(alpha: 0.22),
                child: Icon(Icons.nightlight_round, color: palette.primary, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LunaPopIn(
            delayMs: 40,
            child: ModePickerButton(
              palette: palette,
              selected: mode,
              onChanged: state.setMode,
            ),
          ),
          const SizedBox(height: 18),
          LunaFadeSlideSwitcher(
            duration: const Duration(milliseconds: 360),
            child: Column(
              key: ValueKey(mode),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: mode == AppMode.pregnancy
                  ? [
                      LunaPopIn(delayMs: 80, child: _PregnancyHeroCard(palette: palette, status: preg)),
                      const SizedBox(height: 16),
                      LunaPopIn(delayMs: 140, child: _PregnancyInsightCard(palette: palette, status: preg)),
                    ]
                  : [
                      LunaPopIn(
                        delayMs: 70,
                        child: _WeekStripCard(
                          palette: palette,
                          prediction: pred,
                          selectedDate: activeDate,
                          today: today,
                          onSelect: state.selectDate,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LunaPopIn(
                        delayMs: 120,
                        child: HormoneCurveCard(
                          palette: palette,
                          prediction: pred,
                          activeDate: activeDate,
                          mode: mode,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LunaPopIn(
                        delayMs: 170,
                        child: _DynamicInsightCard(
                          palette: palette,
                          prediction: pred,
                          activeDate: activeDate,
                          mode: mode,
                          latestLh: state.lhTests.isNotEmpty ? state.lhTests.first : null,
                        ),
                      ),
                    ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.70,
            children: mode == AppMode.pregnancy
                ? [
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.edit_note_rounded,
                      color: palette.primary,
                      title: 'Daily Logs',
                      subtitle: activeLog.symptoms.isEmpty
                          ? 'Symptoms & mood'
                          : '${activeLog.symptoms.length} logged',
                      onTap: () => showDailyLogSheet(context, state: state, date: activeDate),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.calendar_month_rounded,
                      color: palette.accentFertile,
                      title: 'Calendar',
                      subtitle: 'Due ${formatShortDate(preg.dueDate)}',
                      onTap: () => onOpenTab(1),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.favorite_outline_rounded,
                      color: palette.accentOvulation,
                      title: 'Intimacy',
                      subtitle: activeLog.intimacy?.label ?? 'Log today',
                      onTap: () => showDailyLogSheet(
                        context,
                        state: state,
                        date: activeDate,
                        focusIntimacy: true,
                      ),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.palette_outlined,
                      color: palette.accentLuteal,
                      title: 'Due Date',
                      subtitle: 'Update in Settings',
                      onTap: () => onOpenTab(4),
                    ),
                  ]
                : [
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.water_drop_rounded,
                      color: palette.accentPeriod,
                      title: isLoggedPeriod ? 'Unlog Period' : 'Log Period',
                      subtitle: formatShortDate(activeDate),
                      onTap: () => state.togglePeriodDay(activeDate),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.camera_alt_rounded,
                      color: palette.accentOvulation,
                      title: 'Scan LH Test',
                      subtitle: state.lhTests.isEmpty
                          ? 'Auto T/C ratio'
                          : 'Last ${state.lhTests.first.tcRatio.toStringAsFixed(2)}',
                      onTap: () => onOpenTab(3),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.thermostat_rounded,
                      color: palette.accentLuteal,
                      title: 'Log BBT',
                      subtitle: activeLog.bbtCelsius != null
                          ? state.profile.tempUnit.displayTemp(activeLog.bbtCelsius!)
                          : 'Morning temp',
                      onTap: () => showDailyLogSheet(
                        context,
                        state: state,
                        date: activeDate,
                        focusBbt: true,
                      ),
                    ),
                    _QuickActionTile(
                      palette: palette,
                      icon: Icons.edit_note_rounded,
                      color: palette.accentFertile,
                      title: 'Daily Logs',
                      subtitle: activeLog.hasAnyData ? 'Edit entries' : 'Flow, CM, mood',
                      onTap: () => showDailyLogSheet(context, state: state, date: activeDate),
                    ),
                  ],
          ),
          if (mode != AppMode.pregnancy) ...[
            const SizedBox(height: 10),
            LunaCard(
              palette: palette,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              onTap: () => showDailyLogSheet(
                context,
                state: state,
                date: activeDate,
                focusIntimacy: true,
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: palette.accentOvulation.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.favorite_rounded, color: palette.accentOvulation, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Intimacy & Notes', style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          activeLog.intimacy != null && activeLog.intimacy != IntimacyType.none
                              ? 'Logged: ${activeLog.intimacy!.label}'
                              : 'Tap to log intimacy for ${formatShortDate(activeDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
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
            const SizedBox(height: 14),
            LunaCard(
              palette: palette,
              padding: const EdgeInsets.all(14),
              onTap: () => onOpenTab(3),
              child: Row(
                children: [
                  Icon(Icons.biotech_rounded, color: palette.accentPeak, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Latest LH Strip · ${state.lhTests.first.tag.label}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          'T/C ${state.lhTests.first.tcRatio.toStringAsFixed(2)} on ${formatShortDate(state.lhTests.first.date)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Compare',
                    style: TextStyle(
                      color: palette.primary,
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

class _WeekStripCard extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final days = List<DateTime>.generate(21, (i) => addDays(today, i - 10));
    return SizedBox(
      height: 86,
      child: ListView.separated(
        physics: kLunaScrollPhysics,
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 9),
        itemBuilder: (ctx, i) {
          final d = days[i];
          final iso = toIsoDate(d);
          final isSelected = iso == toIsoDate(selectedDate);
          final isToday = iso == toIsoDate(today);
          final phase = prediction.phaseFor(d);
          final cd = daysBetween(prediction.currentCycleStart, d) + 1;
          final dotColor = switch (phase) {
            CyclePhase.period => palette.accentPeriod,
            CyclePhase.fertile => palette.accentFertile,
            CyclePhase.ovulation => palette.accentOvulation,
            CyclePhase.luteal => palette.accentLuteal,
            CyclePhase.follicular => palette.border,
          };

          return SquishTap(
            pressedScale: 0.90,
            selectionHaptic: true,
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              width: 52,
              decoration: BoxDecoration(
                color: isSelected ? palette.primary : palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? palette.primary
                      : (isToday ? palette.primary.withValues(alpha: 0.65) : palette.border.withValues(alpha: 0.6)),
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
                  Text(
                    DateFormat('E').format(d).substring(0, 2),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white70 : palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (cd >= 1 && cd <= 60) ...[
                        const SizedBox(width: 2),
                        Text(
                          'D$cd',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white70 : palette.textSecondary,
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
    final phase = prediction.phaseFor(activeDate);
    final cd = prediction.cycleDayFor(activeDate);
    final daysToOv = prediction.daysUntilOvulation(activeDate);
    final daysToPeriod = prediction.daysUntilNextPeriod(activeDate);

    String headline;
    String subtitle;
    Color accent;

    if (phase == CyclePhase.period) {
      headline = 'Period Day $cd';
      subtitle = 'Rest, hydrate, and log flow changes anytime. Next ovulation est. ${formatShortDate(prediction.ovulationDate)}.';
      accent = palette.accentPeriod;
    } else if (phase == CyclePhase.ovulation) {
      headline = mode == AppMode.ttc ? 'Peak Fertility · Ovulation Day' : 'Ovulation Day';
      subtitle = 'Peak chance day. Predicted next period: ${formatShortDate(prediction.predictedNextPeriodStart)}.';
      accent = palette.accentOvulation;
    } else if (phase == CyclePhase.fertile) {
      headline = daysToOv > 0
          ? '$daysToOv ${daysToOv == 1 ? 'Day' : 'Days'} to Ovulation'
          : 'Fertile Window Active';
      subtitle = mode == AppMode.ttc
          ? 'Scan LH strips morning & afternoon to catch your surge peak.'
          : 'You are in your fertile window (${formatShortDate(prediction.fertileStart)}–${formatShortDate(prediction.fertileEnd)}).';
      accent = palette.accentFertile;
    } else if (daysToOv > 0) {
      headline = '$daysToOv Days to Ovulation';
      subtitle = 'Estimated fertile window opens ${formatShortDate(prediction.fertileStart)}.';
      accent = palette.primary;
    } else {
      headline = daysToPeriod > 0
          ? 'Period in $daysToPeriod ${daysToPeriod == 1 ? 'Day' : 'Days'}'
          : 'Period Expected Soon';
      subtitle = 'Cycle average: ${prediction.predictedCycleLength}d · Period avg: ${prediction.predictedPeriodLength}d.';
      accent = palette.accentLuteal;
    }

    final ovSourceNote = switch (prediction.ovulationSource) {
      OvulationSource.lhAndBbtConfirmed => 'Ovulation confirmed by Peak LH + BBT shift',
      OvulationSource.peakLhOverride => 'Adjusted from Peak LH strip',
      OvulationSource.bbtShiftOverride => 'Adjusted from BBT 3-over-6 thermal shift',
      OvulationSource.predicted => 'Rolling avg: ${prediction.predictedCycleLength}d cycle · ${prediction.predictedPeriodLength}d period',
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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accent),
                ),
              ),
              if (prediction.isIrregular)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE07A2F).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Irregular',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE07A2F),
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
                        ? '$ovSourceNote · Fertile buffer widened (±1d)'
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
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Trimester ${status.trimester}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${status.daysRemaining}d left',
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${status.weeks}w ${status.daysRemainder}d',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Estimated due date: ${DateFormat('MMMM d, yyyy').format(status.dueDate)}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13.5),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: status.progress,
              minHeight: 9,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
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
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10.5),
                ),
              ),
              Flexible(
                child: Text(
                  'T2 · 14–27w',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10.5),
                ),
              ),
              Flexible(
                child: Text(
                  'T3 · 28–40w',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10.5),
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
            child: Icon(Icons.spa_rounded, color: palette.primary, size: 26),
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

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
