import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import '../widgets/bbt_lh_chart_painter.dart';
import '../widgets/cycle_history_painter.dart';
import '../widgets/daily_log_sheet.dart';
import '../widgets/luna_motion.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = state.palette;
    final pred = state.prediction;
    final unit = state.profile.tempUnit;
    final irregularCount = pred.historicalCycles.where((c) => c.isIrregular).length;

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
                    Text('Charts & Trends', style: Theme.of(context).textTheme.headlineMedium),
                    Text(
                      'BBT shift, LH surge & cycle history',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              SquishTap(
                pressedScale: 0.92,
                selectionHaptic: true,
                onTap: state.toggleTempUnit,
                child: FrostedGlassContainer(
                  palette: palette,
                  borderRadius: BorderRadius.circular(999),
                  blurSigma: 14,
                  borderColor: palette.primary.withValues(alpha: 0.25),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    unit == TempUnit.celsius ? '°C  |  °f' : '°c  |  °F',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                            'BBT + LH Overlay',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            pred.coverlineCelsius != null
                                ? 'Coverline ${unit.displayTemp(pred.coverlineCelsius!)} · Shift detected'
                                : '3-over-6 rule detects thermal shift automatically',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: palette.surfaceAlt,
                        foregroundColor: palette.primary,
                      ),
                      onPressed: () => showDailyLogSheet(
                        context,
                        state: state,
                        date: state.selectedDate,
                        focusBbt: true,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      tooltip: 'Log BBT',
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
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _KeyItem(color: palette.primary, label: 'BBT (${unit.symbol})'),
                    _KeyItem(color: palette.accentLuteal, label: 'Coverline / Shift'),
                    _KeyItem(color: palette.accentPeak, label: 'LH Peak (≥1.0)'),
                    _KeyItem(color: palette.accentHigh, label: 'LH High (0.5–0.99)'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  palette: palette,
                  label: 'Avg Cycle',
                  value: '${pred.predictedCycleLength}d',
                  sub: 'σ = ${pred.cycleLengthStdDev}d',
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  palette: palette,
                  label: 'Avg Period',
                  value: '${pred.predictedPeriodLength}d',
                  sub: 'Luteal ~${pred.estimatedLutealLength}d',
                  color: palette.accentPeriod,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  palette: palette,
                  label: 'Irregular',
                  value: '$irregularCount',
                  sub: pred.isIrregular ? 'Flagged' : 'Regular',
                  color: irregularCount > 0 || pred.isIrregular
                      ? const Color(0xFFE07A2F)
                      : palette.accentFertile,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LunaCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cycle Length & Period History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Shaded band marks typical 21–35 day range. "!" flags irregular cycles.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                CycleHistoryChart(
                  palette: palette,
                  cycles: pred.historicalCycles,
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
                  Text('Recent Cycles', style: Theme.of(context).textTheme.titleMedium),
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
                                  ? const Color(0xFFE07A2F)
                                  : palette.accentFertile,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${formatShortDate(c.start)} – ${formatShortDate(c.end)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            '${c.cycleLength}d · ${c.periodLength}d flow',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: c.isIrregular
                                  ? const Color(0xFFE07A2F)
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

class _KeyItem extends StatelessWidget {
  const _KeyItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          Text(sub, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}
