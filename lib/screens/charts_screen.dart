import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import '../widgets/bbt_lh_chart_painter.dart';
import '../widgets/cycle_history_painter.dart';
import '../widgets/daily_log_sheet.dart';
import '../widgets/luna_empty_state.dart';
import '../widgets/luna_motion.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = state.palette;
    final pred = state.prediction;
    final unit = state.profile.tempUnit;
    final irregularCount = pred.historicalCycles.where((c) => c.isIrregular).length;
    final patterns = CycleEngine.analyzePatterns(
      prediction: pred,
      dailyLogs: state.dailyLogs,
      lhTests: state.lhTests,
    );
    final deviation = CycleEngine.detectLatestDeviation(pred);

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
                    Text(l10n.chartsTitle, style: Theme.of(context).textTheme.headlineMedium),
                    Text(
                      l10n.chartsSubtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SquishTap(
                pressedScale: 0.92,
                selectionHaptic: true,
                semanticLabel: unit == TempUnit.celsius ? '°C / °F' : '°F / °C',
                onTap: state.toggleTempUnit,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: FrostedGlassContainer(
                    palette: palette,
                    borderRadius: BorderRadius.circular(999),
                    blurSigma: 14,
                    borderColor: palette.primary.withValues(alpha: 0.25),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: Center(
                      child: Text(
                        unit == TempUnit.celsius ? '°C  |  °f' : '°c  |  °F',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: palette.primaryInk,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Cycle Patterns card (compact progressive insight)
          _CyclePatternsCard(
            palette: palette,
            patterns: patterns,
            onOpenLogs: () => showDailyLogSheet(
              context,
              state: state,
              date: state.selectedDate,
            ),
          ),
          if (deviation != null) ...[
            const SizedBox(height: 14),
            _DeviationReflectionCard(
              state: state,
              deviation: deviation,
            ),
          ],
          const SizedBox(height: 14),
          LunaCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.bbtLhOverlay,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            pred.coverlineCelsius != null
                                ? l10n.coverlineDetected(unit.displayTemp(pred.coverlineCelsius!))
                                : l10n.coverlineHint,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: palette.surfaceAlt,
                        foregroundColor: palette.primaryInk,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => showDailyLogSheet(
                        context,
                        state: state,
                        date: state.selectedDate,
                        focusBbt: true,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      tooltip: l10n.logBbtShort,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BbtLhOverlayChart(
                  palette: palette,
                  prediction: pred,
                  dailyLogs: state.dailyLogs,
                  lhTests: state.lhTests,
                  tempUnit: unit,
                  onLogBbt: () => showDailyLogSheet(
                    context,
                    state: state,
                    date: state.selectedDate,
                    focusBbt: true,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _KeyItem(
                      color: LunaChartColors.periodEstrogen,
                      label: 'BBT (${unit.symbol})',
                    ),
                    _KeyItem(
                      color: LunaChartColors.progesterone,
                      label: l10n.keyCoverlineShift,
                    ),
                    _KeyItem(
                      color: LunaChartColors.ovulationLh,
                      label: l10n.keyLhPeak,
                    ),
                    _KeyItem(
                      color: LunaChartColors.periodEstrogen,
                      label: l10n.keyLhHigh,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCard(
                    palette: palette,
                    label: l10n.avgCycle,
                    value: '${pred.predictedCycleLength}d',
                    sub: 'σ = ${pred.cycleLengthStdDev}d',
                    color: LunaChartColors.ovulationInk(palette.brightness),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    palette: palette,
                    label: l10n.avgPeriod,
                    value: '${pred.predictedPeriodLength}d',
                    sub: l10n.lutealApprox(pred.estimatedLutealLength),
                    color: LunaChartColors.periodInk(palette.brightness),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    palette: palette,
                    label: l10n.irregularLabel,
                    value: '$irregularCount',
                    sub: pred.isIrregular ? l10n.flaggedLabel : l10n.regularLabel,
                    color: irregularCount > 0 || pred.isIrregular
                        ? LunaChartColors.irregularInk(palette.brightness)
                        : LunaChartColors.fertileInk(palette.brightness),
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
                Text(
                  l10n.cycleHistoryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.cycleHistorySubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                CycleHistoryChart(
                  palette: palette,
                  cycles: pred.historicalCycles,
                  onLogPeriod: state.periodDays.isEmpty
                      ? () => state.startNewPeriod(state.selectedDate)
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (pred.historicalCycles.isNotEmpty)
            LunaCard(
              palette: palette,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.recentCyclesTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  ...pred.historicalCycles.reversed.take(6).map(
                    (c) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.isIrregular
                                  ? LunaChartColors.irregular
                                  : LunaChartColors.fertileWindow,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${formatLocalizedShortDate(c.start, l10n)} – ${formatLocalizedShortDate(c.end, l10n)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            l10n.cycleFlowSummary(c.cycleLength, c.periodLength),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: c.isIrregular
                                  ? LunaChartColors.irregularInk(palette.brightness)
                                  : palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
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

class _CyclePatternsCard extends StatelessWidget {
  const _CyclePatternsCard({
    required this.palette,
    required this.patterns,
    this.onOpenLogs,
  });
  final LunaPalette palette;
  final List<CyclePattern> patterns;
  final VoidCallback? onOpenLogs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fertileInk = LunaChartColors.fertileInk(palette.brightness);
    return LunaCard(
      palette: palette,
      borderColor: LunaChartColors.fertileWindow.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: LunaChartColors.fertileWindow.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  color: fertileInk,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.cyclePatternsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (patterns.isEmpty)
            LunaEmptyState(
              key: const ValueKey('charts-patterns-empty'),
              palette: palette,
              icon: Icons.auto_awesome_outlined,
              accentColor: LunaChartColors.fertileWindow,
              message: l10n.cyclePatternsEmpty,
              actionLabel: onOpenLogs != null ? l10n.emptyPatternsAction : null,
              onAction: onOpenLogs,
              compact: true,
            )
          else
            ...patterns.asMap().entries.map((entry) {
              final p = entry.value;
              final text = switch (p.kind) {
                CyclePatternKind.prePeriodSymptoms => l10n.patternPrePeriod(
                    p.symptoms.join(' & '),
                    p.count,
                    p.total,
                  ),
                CyclePatternKind.periodLength => l10n.patternPeriodLength(p.days),
                CyclePatternKind.steadyLength => l10n.patternSteady(p.days),
                CyclePatternKind.ovulationTiming => l10n.patternOvulationTiming(p.days),
              };
              final dotColor = entry.key == 0
                  ? LunaChartColors.fertileWindow
                  : LunaChartColors.ovulationLh;
              return Padding(
                padding: EdgeInsets.only(bottom: entry.key == patterns.length - 1 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13.2,
                              height: 1.38,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DeviationReflectionCard extends StatelessWidget {
  const _DeviationReflectionCard({
    required this.state,
    required this.deviation,
  });

  final AppState state;
  final CycleDeviation deviation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = state.palette;
    final progInk = LunaChartColors.progesteroneInk(palette.brightness);
    final fertileInk = LunaChartColors.fertileInk(palette.brightness);
    final onAmber = LunaChartColors.onColor(LunaChartColors.progesterone);
    final existing = state.reflectionFor(deviation.cycleStart);
    final selectedTags = existing?.tags.toSet() ?? <String>{};
    final prompt = deviation.kind == CycleDeviationKind.periodLength
        ? l10n.reflectionPeriodPrompt(deviation.actualDays, deviation.usualDays)
        : l10n.reflectionPrompt(deviation.actualDays, deviation.usualDays);

    return LunaCard(
      key: const ValueKey('deviation-reflection-card'),
      palette: palette,
      color: LunaChartColors.progesterone.withValues(
        alpha: palette.brightness == Brightness.dark ? 0.14 : 0.10,
      ),
      borderColor: LunaChartColors.progesterone.withValues(alpha: 0.42),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.psychology_alt_rounded,
                color: progInk,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reflectionTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: progInk,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            prompt,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12.8,
                  color: palette.textPrimary,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: LunaReflectionTags.all.map((tag) {
              final isSelected = selectedTags.contains(tag);
              final label = localizedReflectionTag(l10n, tag);
              return SquishTap(
                pressedScale: 0.92,
                selectionHaptic: true,
                selected: isSelected,
                semanticLabel: label,
                onTap: () {
                  final next = Set<String>.from(selectedTags);
                  if (isSelected) {
                    next.remove(tag);
                  } else {
                    next.add(tag);
                  }
                  state.saveCycleReflection(
                    CycleReflection(
                      cycleStart: deviation.cycleStart,
                      tags: next.toList(),
                      note: existing?.note ?? '',
                    ),
                  );
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? LunaChartColors.progesterone
                          : palette.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected
                            ? LunaChartColors.progesterone
                            : palette.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? onAmber : palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (selectedTags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: fertileInk,
                ),
                const SizedBox(width: 5),
                Text(
                  l10n.reflectionSaved,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: fertileInk,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _KeyItem extends StatelessWidget {
  const _KeyItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.palette,
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  final LunaPalette palette;
  final String label;
  final String value;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LunaCard(
      palette: palette,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5, height: 1.2),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10, height: 1.2),
          ),
        ],
      ),
    );
  }
}
