import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import 'luna_motion.dart';

Future<void> showDailyLogSheet(
  BuildContext context, {
  required AppState state,
  required DateTime date,
  bool focusBbt = false,
  bool focusIntimacy = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 420),
      reverseDuration: Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    ),
    backgroundColor: state.palette.surface,
    builder: (ctx) => _DailyLogSheetBody(
      state: state,
      date: dateOnly(date),
      focusBbt: focusBbt,
      focusIntimacy: focusIntimacy,
    ),
  );
}

class _DailyLogSheetBody extends StatefulWidget {
  const _DailyLogSheetBody({
    required this.state,
    required this.date,
    required this.focusBbt,
    required this.focusIntimacy,
  });

  final AppState state;
  final DateTime date;
  final bool focusBbt;
  final bool focusIntimacy;

  @override
  State<_DailyLogSheetBody> createState() => _DailyLogSheetBodyState();
}

class _DailyLogSheetBodyState extends State<_DailyLogSheetBody> {
  FlowLevel? _flow;
  CervicalMucus? _mucus;
  late Set<String> _symptoms;
  late Set<String> _moods;
  IntimacyType? _intimacy;
  late TextEditingController _bbtCtrl;
  late TextEditingController _notesCtrl;
  final FocusNode _bbtFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final existing = widget.state.logFor(widget.date);
    final period = widget.state.periodFor(widget.date);
    _flow = existing.flow ?? period?.flow;
    _mucus = existing.cervicalMucus;
    _symptoms = existing.symptoms.toSet();
    _moods = existing.moods.toSet();
    _intimacy = existing.intimacy;
    if (widget.focusIntimacy && _intimacy == null) {
      _intimacy = IntimacyType.unprotectedSex;
    }
    final unit = widget.state.profile.tempUnit;
    _bbtCtrl = TextEditingController(
      text: existing.bbtCelsius != null
          ? unit.formatFromCelsius(existing.bbtCelsius!).toStringAsFixed(2)
          : '',
    );
    _notesCtrl = TextEditingController(text: existing.notes);
    if (widget.focusBbt) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _bbtFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _bbtCtrl.dispose();
    _notesCtrl.dispose();
    _bbtFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final unit = widget.state.profile.tempUnit;
    double? bbtC;
    final raw = _bbtCtrl.text.trim().replaceAll(',', '.');
    if (raw.isNotEmpty) {
      final parsed = double.tryParse(raw);
      if (parsed == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid temperature number.')),
        );
        return;
      }
      final converted = unit.toCelsius(parsed);
      if (converted < 34.5 || converted > 39.5) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              unit == TempUnit.celsius
                  ? 'BBT should be between 34.5 and 39.5 °C.'
                  : 'BBT should be between 94.1 and 103.1 °F.',
            ),
          ),
        );
        return;
      }
      bbtC = double.parse(converted.toStringAsFixed(2));
    }

    await widget.state.saveDailyLog(
      DailyLog(
        date: widget.date,
        flow: _flow,
        cervicalMucus: _mucus,
        symptoms: _symptoms.toList(),
        moods: _moods.toList(),
        intimacy: _intimacy,
        bbtCelsius: bbtC,
        notes: _notesCtrl.text.trim(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.state.palette;
    final mode = widget.state.profile.mode;
    final unit = widget.state.profile.tempUnit;
    final symptomOptions = mode == AppMode.pregnancy
        ? LunaLogOptions.pregnancySymptoms
        : LunaLogOptions.cycleSymptoms;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dailyLogTitle,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          formatLocalizedDate(widget.date, 'EEEE, MMMM d, yyyy', l10n.localeName),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel, style: TextStyle(color: palette.textSecondary)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  if (mode != AppMode.pregnancy) ...[
                    _SectionTitle(label: l10n.menstrualFlow, palette: palette),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: FlowLevel.values.map((lvl) {
                        final selected = _flow == lvl;
                        return _SelectChip(
                          label: lvl.label,
                          selected: selected,
                          activeColor: LunaChartColors.periodEstrogen,
                          palette: palette,
                          onTap: () => setState(() => _flow = selected ? null : lvl),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(label: l10n.cervicalMucus, palette: palette),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CervicalMucus.values.map((cm) {
                        final selected = _mucus == cm;
                        return _SelectChip(
                          label: cm.label,
                          selected: selected,
                          activeColor: LunaChartColors.fertileWindow,
                          palette: palette,
                          onTap: () => setState(() => _mucus = selected ? null : cm),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(label: l10n.bbtLabel, palette: palette),
                    TextField(
                      controller: _bbtCtrl,
                      focusNode: _bbtFocus,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: unit == TempUnit.celsius ? 'e.g. 36.45' : 'e.g. 97.61',
                        suffixText: unit.symbol,
                        prefixIcon: Icon(Icons.thermostat_rounded, color: palette.primary),
                        filled: true,
                        fillColor: palette.surfaceAlt.withValues(alpha: 0.6),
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
                    const SizedBox(height: 18),
                  ],
                  _SectionTitle(
                    label: mode == AppMode.pregnancy ? l10n.pregnancySymptoms : l10n.physicalSymptoms,
                    palette: palette,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: symptomOptions.map((sym) {
                      final selected = _symptoms.contains(sym);
                      return _SelectChip(
                        label: sym,
                        selected: selected,
                        activeColor: palette.primary,
                        palette: palette,
                        onTap: () => setState(() {
                          if (selected) {
                            _symptoms.remove(sym);
                          } else {
                            _symptoms.add(sym);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _SectionTitle(label: l10n.moods, palette: palette),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LunaLogOptions.moods.map((mood) {
                      final selected = _moods.contains(mood);
                      return _SelectChip(
                        label: mood,
                        selected: selected,
                        activeColor: palette.secondary,
                        palette: palette,
                        onTap: () => setState(() {
                          if (selected) {
                            _moods.remove(mood);
                          } else {
                            _moods.add(mood);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _SectionTitle(label: l10n.intimacy, palette: palette),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: IntimacyType.values.map((it) {
                      final selected = _intimacy == it;
                      return _SelectChip(
                        label: it.label,
                        selected: selected,
                        activeColor: LunaChartColors.ovulationLh,
                        palette: palette,
                        onTap: () => setState(() => _intimacy = selected ? null : it),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _SectionTitle(label: l10n.notes, palette: palette),
                  TextField(
                    controller: _notesCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.notesHint,
                      filled: true,
                      fillColor: palette.surfaceAlt.withValues(alpha: 0.6),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _save,
                  child: Text(
                    l10n.saveLog,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label, required this.palette});
  final String label;
  final LunaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final LunaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SquishTap(
      pressedScale: 0.92,
      selectionHaptic: true,
      selected: selected,
      semanticLabel: label,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor : palette.surfaceAlt.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeColor : palette.border,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? LunaChartColors.onColor(activeColor) : palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
