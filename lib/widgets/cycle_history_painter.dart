import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../l10n/l10n_helpers.dart';
import '../services/cycle_engine.dart';
import '../theme/luna_theme.dart';
import 'luna_empty_state.dart';

class CycleHistoryChart extends StatelessWidget {
  const CycleHistoryChart({
    super.key,
    required this.palette,
    required this.cycles,
    this.onLogPeriod,
  });

  final LunaPalette palette;
  final List<HistoricalCycle> cycles;
  final VoidCallback? onLogPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (cycles.isEmpty) {
      return SizedBox(
        height: 196,
        width: double.infinity,
        child: LunaEmptyState(
          key: const ValueKey('charts-history-empty'),
          palette: palette,
          icon: Icons.bar_chart_rounded,
          accentColor: LunaChartColors.ovulationLh,
          message: l10n.emptyHistoryBody,
          actionLabel: onLogPeriod != null ? l10n.logPeriod : null,
          onAction: onLogPeriod,
          compact: true,
        ),
      );
    }

    final display = cycles.length > 8 ? cycles.sublist(cycles.length - 8) : cycles;

    return SizedBox(
      height: 196,
      width: double.infinity,
      child: CustomPaint(
        painter: _CycleHistoryPainter(palette: palette, cycles: display),
      ),
    );
  }
}

class _CycleHistoryPainter extends CustomPainter {
  _CycleHistoryPainter({required this.palette, required this.cycles});

  final LunaPalette palette;
  final List<HistoricalCycle> cycles;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 28.0;
    const rightPad = 10.0;
    const topPad = 22.0;
    const bottomPad = 32.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    final baseY = topPad + chartH;

    final maxVal = math.max(
      40,
      cycles.map((c) => c.cycleLength).reduce(math.max) + 4,
    ).toDouble();

    double yFor(double v) => baseY - (v / maxVal).clamp(0.0, 1.0) * chartH;

    // Shaded normal cycle band (21–35 days).
    final bandTop = yFor(35);
    final bandBottom = yFor(21);
    canvas.drawRect(
      Rect.fromLTRB(leftPad, bandTop, leftPad + chartW, bandBottom),
      Paint()..color = LunaChartColors.fertileWindow.withValues(alpha: 0.11),
    );

    // Axis lines for 21 and 35 days.
    for (final tick in [0, 21, 35]) {
      final y = yFor(tick.toDouble());
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        Paint()
          ..color = tick == 0
              ? palette.border
              : LunaChartColors.fertileWindow.withValues(alpha: 0.42)
          ..strokeWidth = 1,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '$tick',
          style: TextStyle(fontSize: 9.5, color: palette.textSecondary),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - 6));
    }

    final slotW = chartW / cycles.length;
    final barW = math.min(34.0, slotW * 0.54);

    for (var i = 0; i < cycles.length; i++) {
      final c = cycles[i];
      final cx = leftPad + slotW * i + slotW / 2;
      final totalTop = yFor(c.cycleLength.toDouble());
      final periodTop = yFor(c.periodLength.toDouble());

      final barColor = c.isIrregular
          ? LunaChartColors.irregular
          : LunaChartColors.ovulationLh;

      // Full cycle length bar.
      canvas.drawRRect(
        RRect.fromLTRBR(
          cx - barW / 2,
          totalTop,
          cx + barW / 2,
          baseY,
          const Radius.circular(8),
        ),
        Paint()..color = barColor.withValues(alpha: 0.28),
      );

      // Period duration segment at bottom of bar.
      canvas.drawRRect(
        RRect.fromLTRBR(
          cx - barW / 2,
          periodTop,
          cx + barW / 2,
          baseY,
          const Radius.circular(8),
        ),
        Paint()..color = LunaChartColors.periodEstrogen,
      );

      // Cycle length label above bar.
      final valText = c.isIrregular ? '${c.cycleLength}d !' : '${c.cycleLength}d';
      final tpVal = TextPainter(
        text: TextSpan(
          text: valText,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: c.isIrregular
                ? LunaChartColors.irregularInk(palette.brightness)
                : palette.textPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tpVal.paint(canvas, Offset(cx - tpVal.width / 2, totalTop - 16));

      // Period duration label inside bottom.
      if (baseY - periodTop > 14) {
        final tpP = TextPainter(
          text: TextSpan(
            text: '${c.periodLength}d',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tpP.paint(canvas, Offset(cx - tpP.width / 2, periodTop + (baseY - periodTop - tpP.height) / 2));
      }

      // Month label below axis.
      final mLabel = DateFormat('MMM').format(c.start);
      final tpM = TextPainter(
        text: TextSpan(
          text: mLabel,
          style: TextStyle(fontSize: 10, color: palette.textSecondary),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tpM.paint(canvas, Offset(cx - tpM.width / 2, baseY + 8));
    }
  }

  @override
  bool shouldRepaint(covariant _CycleHistoryPainter oldDelegate) =>
      oldDelegate.palette.id != palette.id || oldDelegate.cycles != cycles;
}
