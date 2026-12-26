import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import '../widgets/daily_log_sheet.dart';
import '../widgets/luna_empty_state.dart';
import '../widgets/luna_motion.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _editPeriodMode = false;
  late final List<DateTime> _months;
  late final ScrollController _scrollCtrl;

  @override
  void initState() {
    super.initState();
    final now = todayDate();
    _months = List.generate(13, (i) => DateTime.utc(now.year, now.month - 6 + i, 1));
    _scrollCtrl = ScrollController(initialScrollOffset: 6 * 320.0);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.state.palette;
    final pred = widget.state.prediction;
    final hasPeriods = widget.state.periodDays.isNotEmpty;
    final today = todayDate();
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                  onAction: () => widget.state.startNewPeriod(today),
                  compact: true,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _CalLegend(color: LunaChartColors.periodEstrogen, label: l10n.legendPeriod, filled: true),
                _CalLegend(color: LunaChartColors.periodEstrogen, label: l10n.legendPredicted, filled: false),
                _CalLegend(color: LunaChartColors.fertileWindow, label: l10n.legendFertile, filled: true),
                _CalLegend(color: LunaChartColors.ovulationLh, label: l10n.legendOvulation, filled: true),
              ],
            ),
          ),
          const SizedBox(height: 6),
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
          const Divider(height: 14),
          Expanded(
            child: ListView.builder(
              physics: kLunaScrollPhysics,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 118),
              controller: _scrollCtrl,
              itemCount: _months.length,
              itemBuilder: (ctx, idx) {
                final monthStart = _months[idx];
                final daysInMonth = DateTime.utc(monthStart.year, monthStart.month + 1, 0).day;
                final firstWeekdayOffset = monthStart.weekday % 7; // Sunday = 0
                final cellCount = firstWeekdayOffset + daysInMonth;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
                        child: Text(
                          formatLocalizedDate(monthStart, 'MMMM yyyy', l10n.localeName),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 5,
                          crossAxisSpacing: 4,
                          childAspectRatio: 0.90,
                        ),
                        itemCount: cellCount,
                        itemBuilder: (ctx, cIdx) {
                          if (cIdx < firstWeekdayOffset) {
                            return const SizedBox.shrink();
                          }
                          final dayNum = cIdx - firstWeekdayOffset + 1;
                          final date = DateTime.utc(monthStart.year, monthStart.month, dayNum);
                          final iso = toIsoDate(date);
                          final isToday = iso == toIsoDate(today);
                          final isLoggedPeriod = pred.loggedPeriodSet.contains(iso);
                          final isPredictedPeriod = !isLoggedPeriod && pred.predictedPeriodSet.contains(iso);
                          final isOvulation = pred.ovulationSet.contains(iso);
                          final isFertile = !isLoggedPeriod && !isPredictedPeriod && pred.fertileSet.contains(iso);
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
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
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
                        },
                      ),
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
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5)),
      ],
    );
  }
}
