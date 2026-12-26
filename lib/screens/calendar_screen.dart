import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import '../widgets/daily_log_sheet.dart';
import '../widgets/luna_empty_state.dart';
import '../widgets/luna_motion.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.state,
    this.referenceToday,
  });

  final AppState state;

  /// Optional override for deterministic widget tests. Defaults to [todayDate].
  final DateTime? referenceToday;

  // Fixed, width-independent row metrics so the current-month-centered scroll
  // offset is mathematically exact on frame 0 with zero flash or jump.
  static const double listTopPadding = 4.0;
  static const double listBottomPadding = 118.0;
  static const double monthHeaderHeight = 32.0;
  static const double rowHeight = 48.0;
  static const double rowGap = 4.0;
  static const double monthBottomGap = 10.0;
  static const double columnGap = 4.0;
  // Exact distance from the top edge of the previous month's final week row
  // to the top edge of the current month header (row + month bottom gap).
  static const double prevWeekRowSpan = rowHeight + monthBottomGap;

  static int weekRowCount(DateTime monthStart) {
    final daysInMonth = DateTime.utc(monthStart.year, monthStart.month + 1, 0).day;
    final firstOffset = monthStart.weekday % 7; // Sunday = 0
    return (firstOffset + daysInMonth + 6) ~/ 7;
  }

  static double monthBlockHeight(DateTime monthStart) {
    final rows = weekRowCount(monthStart);
    return monthHeaderHeight +
        rows * rowHeight +
        (rows - 1) * rowGap +
        monthBottomGap;
  }

  /// Scroll offset that positions the previous month's final week row right
  /// under the weekday header, framing the full current month centered with
  /// the start of the upcoming month visible below.
  static double offsetForCurrentMonthCentered(
    List<DateTime> months,
    DateTime today,
  ) {
    var acc = listTopPadding;
    for (final m in months) {
      if (m.year == today.year && m.month == today.month) {
        return (acc - prevWeekRowSpan).clamp(0.0, double.infinity);
      }
      acc += monthBlockHeight(m);
    }
    return 0.0;
  }

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _editPeriodMode = false;
  bool _isScrolledAway = false;
  late final DateTime _today;
  late final List<DateTime> _months;
  late final double _defaultOffset;
  late final ScrollController _scrollCtrl;

  @override
  void initState() {
    super.initState();
    _today = dateOnly(widget.referenceToday ?? todayDate());
    _months = List.generate(
      13,
      (i) => DateTime.utc(_today.year, _today.month - 6 + i, 1),
    );
    _defaultOffset = CalendarScreen.offsetForCurrentMonthCentered(_months, _today);
    _scrollCtrl = ScrollController(initialScrollOffset: _defaultOffset)
      ..addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollCtrl.hasClients) return;
    final away = (_scrollCtrl.offset - _defaultOffset).abs() > 28.0;
    if (away != _isScrolledAway && mounted) {
      setState(() => _isScrolledAway = away);
    }
  }

  void _jumpToCurrentMonth() {
    if (!_scrollCtrl.hasClients) return;
    final duration = lunaDuration(context, 280);
    if (duration == Duration.zero) {
      _scrollCtrl.jumpTo(_defaultOffset);
    } else {
      _scrollCtrl.animateTo(
        _defaultOffset,
        duration: duration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_handleScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.state.palette;
    final pred = widget.state.prediction;
    final hasPeriods = widget.state.periodDays.isNotEmpty;
    final todayIso = toIsoDate(_today);
    // Sunday-anchored weekday sample dates.
    final weekdayHeaders = List.generate(
      7,
      (i) => safeWeekdayShort(DateTime.utc(2026, 1, 4 + i), l10n.localeName),
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.calendarTitle, style: Theme.of(context).textTheme.headlineMedium),
                      Text(
                        _editPeriodMode ? l10n.calendarEditHint : l10n.calendarViewHint,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SquishTap(
                  pressedScale: 0.93,
                  semanticLabel: _editPeriodMode ? l10n.done : l10n.editPeriod,
                  onTap: () => setState(() => _editPeriodMode = !_editPeriodMode),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: AnimatedContainer(
                      duration: lunaDuration(context, 190),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _editPeriodMode
                            ? (palette.brightness == Brightness.dark
                                ? LunaChartColors.periodEstrogen
                                : const Color(0xFFD43A5B))
                            : palette.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _editPeriodMode ? Icons.check_rounded : Icons.edit_calendar_rounded,
                            size: 18,
                            color: _editPeriodMode ? Colors.white : palette.primaryInk,
                          ),
                          const SizedBox(width: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _editPeriodMode ? l10n.done : l10n.editPeriod,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: _editPeriodMode ? Colors.white : palette.primaryInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!hasPeriods && !_editPeriodMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: LunaCard(
                key: const ValueKey('calendar-empty-card'),
                palette: palette,
                borderColor: LunaChartColors.periodEstrogen.withValues(alpha: 0.35),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: LunaEmptyState(
                  palette: palette,
                  icon: Icons.calendar_today_rounded,
                  accentColor: LunaChartColors.periodEstrogen,
                  message: l10n.emptyCalendarBody,
                  actionLabel: l10n.logPeriod,
                  actionKey: const ValueKey('empty-calendar-log-period-btn'),
                  onAction: () => widget.state.startNewPeriod(_today),
                  compact: true,
                ),
              ),
            ),
          // Reserved-height header row holding legend + unobtrusive "Today" jump pill
          // so showing/hiding "Today" never shifts the calendar grid vertically.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        _CalLegend(color: LunaChartColors.periodEstrogen, label: l10n.legendPeriod, filled: true),
                        _CalLegend(color: LunaChartColors.periodEstrogen, label: l10n.legendPredicted, filled: false),
                        _CalLegend(color: LunaChartColors.fertileWindow, label: l10n.legendFertile, filled: true),
                        _CalLegend(color: LunaChartColors.ovulationLh, label: l10n.legendOvulation, filled: true),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IgnorePointer(
                    ignoring: !_isScrolledAway,
                    child: ExcludeSemantics(
                      excluding: !_isScrolledAway,
                      child: AnimatedOpacity(
                        duration: lunaDuration(context, 180),
                        opacity: _isScrolledAway ? 1.0 : 0.0,
                        child: AnimatedScale(
                          duration: lunaDuration(context, 180),
                          scale: _isScrolledAway ? 1.0 : 0.90,
                          child: SquishTap(
                            key: const ValueKey('calendar-today-btn'),
                            pressedScale: 0.92,
                            selectionHaptic: true,
                            semanticLabel: l10n.todayLabel,
                            onTap: _jumpToCurrentMonth,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 48,
                                maxWidth: 108,
                              ),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: palette.primarySoft,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: palette.primary.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.today_rounded,
                                          size: 14,
                                          color: palette.primaryInk,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          l10n.todayLabel,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            height: 1.2,
                                            fontWeight: FontWeight.w700,
                                            color: palette.primaryInk,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: weekdayHeaders
                  .map((d) => Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              d,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const Divider(height: 10),
          Expanded(
            child: ListView.builder(
              key: const ValueKey('calendar-list'),
              physics: kLunaScrollPhysics,
              padding: const EdgeInsets.fromLTRB(
                12,
                CalendarScreen.listTopPadding,
                12,
                CalendarScreen.listBottomPadding,
              ),
              controller: _scrollCtrl,
              itemCount: _months.length,
              itemBuilder: (ctx, idx) {
                final monthStart = _months[idx];
                final daysInMonth = DateTime.utc(monthStart.year, monthStart.month + 1, 0).day;
                final firstWeekdayOffset = monthStart.weekday % 7; // Sunday = 0
                final rows = CalendarScreen.weekRowCount(monthStart);

                return SizedBox(
                  height: CalendarScreen.monthBlockHeight(monthStart),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: CalendarScreen.monthHeaderHeight,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                            child: Text(
                              formatLocalizedDate(monthStart, 'MMMM yyyy', l10n.localeName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.2),
                            ),
                          ),
                        ),
                      ),
                      for (var r = 0; r < rows; r++) ...[
                        SizedBox(
                          key: ValueKey('cal-week-${monthStart.year}-${monthStart.month}-$r'),
                          height: CalendarScreen.rowHeight,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var c = 0; c < 7; c++) ...[
                                if (c > 0) const SizedBox(width: CalendarScreen.columnGap),
                                Expanded(
                                  child: _buildDayCell(
                                    monthStart: monthStart,
                                    daysInMonth: daysInMonth,
                                    firstWeekdayOffset: firstWeekdayOffset,
                                    cellIndex: r * 7 + c,
                                    todayIso: todayIso,
                                    palette: palette,
                                    pred: pred,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (r < rows - 1) const SizedBox(height: CalendarScreen.rowGap),
                      ],
                      const SizedBox(height: CalendarScreen.monthBottomGap),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required DateTime monthStart,
    required int daysInMonth,
    required int firstWeekdayOffset,
    required int cellIndex,
    required String todayIso,
    required LunaPalette palette,
    required dynamic pred,
  }) {
    final dayNum = cellIndex - firstWeekdayOffset + 1;
    if (dayNum < 1 || dayNum > daysInMonth) {
      return const SizedBox.shrink();
    }

    final date = DateTime.utc(monthStart.year, monthStart.month, dayNum);
    final iso = toIsoDate(date);
    final isToday = iso == todayIso;
    final isLoggedPeriod = pred.loggedPeriodSet.contains(iso) as bool;
    final isPredictedPeriod = !isLoggedPeriod && (pred.predictedPeriodSet.contains(iso) as bool);
    final isOvulation = pred.ovulationSet.contains(iso) as bool;
    final isFertile = !isLoggedPeriod && !isPredictedPeriod && (pred.fertileSet.contains(iso) as bool);
    final hasLog = widget.state.logFor(date).hasAnyData;

    Color bg = Colors.transparent;
    Color fg = palette.textPrimary;
    Border? border;

    if (isLoggedPeriod) {
      bg = palette.brightness == Brightness.dark
          ? LunaChartColors.periodEstrogen
          : const Color(0xFFD43A5B);
      fg = Colors.white;
    } else if (isPredictedPeriod) {
      bg = LunaChartColors.periodEstrogen.withValues(alpha: 0.14);
      fg = LunaChartColors.periodInk(palette.brightness);
      border = Border.all(
        color: LunaChartColors.periodEstrogen.withValues(alpha: 0.55),
        width: 1.2,
      );
    } else if (isOvulation) {
      bg = palette.brightness == Brightness.dark
          ? LunaChartColors.ovulationLh
          : const Color(0xFF4350D6);
      fg = Colors.white;
    } else if (isFertile) {
      bg = LunaChartColors.fertileWindow.withValues(alpha: 0.18);
      fg = LunaChartColors.fertileInk(palette.brightness);
    }

    if (isToday) {
      border = Border.all(
        color: isLoggedPeriod || isOvulation
            ? palette.textPrimary
            : palette.primary,
        width: 2,
      );
    }

    return SquishTap(
      key: ValueKey('cal-day-$iso'),
      pressedScale: 0.86,
      selectionHaptic: true,
      onTap: () {
        if (_editPeriodMode) {
          widget.state.togglePeriodDay(date);
        } else {
          widget.state.selectDate(date);
          showDailyLogSheet(
            context,
            state: widget.state,
            date: date,
          );
        }
      },
      child: AnimatedContainer(
        duration: lunaDuration(context, 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: border,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$dayNum',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isToday || isLoggedPeriod || isOvulation
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: fg,
              ),
            ),
            if (hasLog && !isLoggedPeriod)
              Positioned(
                bottom: 5,
                child: Container(
                  width: 4.5,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: isOvulation ? Colors.white : palette.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalLegend extends StatelessWidget {
  const _CalLegend({
    required this.color,
    required this.label,
    required this.filled,
  });

  final Color color;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? color : color.withValues(alpha: 0.16),
            shape: BoxShape.circle,
            border: filled ? null : Border.all(color: color, width: 1.2),
          ),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
