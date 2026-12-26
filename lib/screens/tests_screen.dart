import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/app_state.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../services/strip_analyzer.dart';
import '../theme/luna_theme.dart';
import '../widgets/luna_empty_state.dart';
import '../widgets/luna_motion.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;

  Future<void> _captureOrPick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 92,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final result = StripAnalyzer.analyzeImageBytes(bytes);
      if (!mounted) return;
      await _openReviewSheet(bytes: bytes, initial: result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read strip image: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openManualLog() async {
    final demoBytes = StripAnalyzer.generateSyntheticStripPng(
      controlStrength: 0.85,
      testStrength: 0.50,
    );
    final result = StripAnalyzer.analyzeImageBytes(
      demoBytes,
      roiLeft: 0.0,
      roiTop: 0.0,
      roiWidth: 1.0,
      roiHeight: 1.0,
    );
    await _openReviewSheet(bytes: demoBytes, initial: result, isManualOnly: true);
  }

  Future<void> _openReviewSheet({
    required Uint8List bytes,
    required StripAnalysisResult initial,
    bool isManualOnly = false,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: lunaSheetAnimationStyle(context),
      backgroundColor: widget.state.palette.surface,
      builder: (ctx) => _StripReviewSheet(
        state: widget.state,
        imageBytes: bytes,
        initial: initial,
        isManualOnly: isManualOnly,
      ),
    );
  }

  Color _tagColor(LhTag tag) {
    return switch (tag) {
      LhTag.peak => LunaChartColors.ovulationLh,
      LhTag.high => LunaChartColors.periodEstrogen,
      LhTag.low => LunaChartColors.lhLow,
    };
  }

  Color _tagInk(LhTag tag, Brightness b) {
    return switch (tag) {
      LhTag.peak => LunaChartColors.ovulationInk(b),
      LhTag.high => LunaChartColors.periodInk(b),
      LhTag.low => LunaChartColors.lowInk(b),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = widget.state.palette;
    final tests = widget.state.lhTests;
    final decodeWidth = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(320, 1080);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: kLunaScrollPhysics,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.testsTitle, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.testsSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  LunaCard(
                    palette: palette,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: palette.surfaceAlt,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: palette.primary.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                height: 44,
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: palette.primary, width: 2),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: palette.primarySoft.withValues(alpha: 0.6),
                                          borderRadius: const BorderRadius.horizontal(
                                            left: Radius.circular(6),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'LH',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: palette.primaryInk,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 5,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          _GuideLine(label: 'C', color: LunaChartColors.periodEstrogen),
                                          _GuideLine(label: 'T', color: LunaChartColors.ovulationLh),
                                        ],
                                      ),
                                    ),
                                    const Expanded(flex: 2, child: SizedBox()),
                                  ],
                                ),
                              ),
                              Positioned(
                                left: 10,
                                right: 10,
                                bottom: 8,
                                child: Text(
                                  l10n.alignStripHint,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: palette.primary,
                                  foregroundColor: palette.onPrimary,
                                  minimumSize: const Size(0, 48),
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                onPressed: _busy ? null : () => _captureOrPick(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_rounded, size: 19),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.camera, style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.primaryInk,
                                  side: BorderSide(color: palette.primaryInk.withValues(alpha: 0.6)),
                                  minimumSize: const Size(0, 48),
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                onPressed: _busy ? null : () => _captureOrPick(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_rounded, size: 19),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.gallery, style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                          onPressed: _busy ? null : _openManualLog,
                          icon: Icon(Icons.tune_rounded, size: 17, color: palette.textSecondary),
                          label: Text(
                            l10n.manualTcEntry,
                            style: TextStyle(color: palette.textSecondary, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.stripGalleryTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        l10n.savedCount(tests.length),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (tests.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 118),
              sliver: SliverToBoxAdapter(
                child: LunaCard(
                  key: const ValueKey('tests-empty-card'),
                  palette: palette,
                  child: LunaEmptyState(
                    palette: palette,
                    icon: Icons.biotech_outlined,
                    accentColor: LunaChartColors.ovulationLh,
                    message: l10n.emptyTestsBody,
                    actionLabel: l10n.scanFirstLhStrip,
                    onAction: _busy ? null : () => _captureOrPick(ImageSource.camera),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 118),
              sliver: SliverList.builder(
                itemCount: tests.length,
                itemBuilder: (ctx, index) {
                  final test = tests[index];
                  final tagCol = _tagColor(test.tag);
                  final tagInk = _tagInk(test.tag, palette.brightness);
                  final cd = widget.state.prediction.cycleDayFor(test.date);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LunaCard(
                      palette: palette,
                      padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: tagCol.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  test.tag.label.toUpperCase(),
                                  style: TextStyle(
                                    color: tagInk,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'T/C ${test.tcRatio.toStringAsFixed(2)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                icon: Icon(Icons.delete_outline_rounded, size: 20, color: palette.textSecondary),
                                onPressed: () => widget.state.deleteLhTest(test),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'CD $cd · ${DateFormat('MMM d, h:mm a').format(test.recordedAt)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                          if (test.imagePath != null) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                height: 48,
                                width: double.infinity,
                                child: Image.file(
                                  File(test.imagePath!),
                                  cacheWidth: decodeWidth,
                                  gaplessPlayback: true,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: palette.surfaceAlt,
                                    alignment: Alignment.center,
                                    child: Text('Image unavailable', style: Theme.of(context).textTheme.bodySmall),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (test.tcRatio / 1.8).clamp(0.03, 1.0),
                              minHeight: 6,
                              backgroundColor: palette.surfaceAlt,
                              valueColor: AlwaysStoppedAnimation<Color>(tagCol),
                            ),
                          ),
                        ],
                      ),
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

class _GuideLine extends StatelessWidget {
  const _GuideLine({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 4, height: 22, decoration: BoxDecoration(color: color.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}

class _StripReviewSheet extends StatefulWidget {
  const _StripReviewSheet({
    required this.state,
    required this.imageBytes,
    required this.initial,
    required this.isManualOnly,
  });

  final AppState state;
  final Uint8List imageBytes;
  final StripAnalysisResult initial;
  final bool isManualOnly;

  @override
  State<_StripReviewSheet> createState() => _StripReviewSheetState();
}

class _StripReviewSheetState extends State<_StripReviewSheet> {
  late double _ratio;
  late double _cPos;
  late double _tPos;
  late double _cInt;
  late double _tInt;
  late DateTime _testDate;
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initial.tcRatio;
    _cPos = widget.initial.cPosition;
    _tPos = widget.initial.tPosition;
    _cInt = widget.initial.controlIntensity;
    _tInt = widget.initial.testIntensity;
    _testDate = widget.state.selectedDate;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _reanalyzePositions() {
    try {
      final res = StripAnalyzer.analyzeImageBytes(
        widget.imageBytes,
        roiLeft: widget.isManualOnly ? 0.0 : 0.08,
        roiTop: widget.isManualOnly ? 0.0 : 0.36,
        roiWidth: widget.isManualOnly ? 1.0 : 0.84,
        roiHeight: widget.isManualOnly ? 1.0 : 0.28,
        manualCPosition: _cPos,
        manualTPosition: _tPos,
      );
      setState(() {
        _ratio = res.tcRatio;
        _cInt = res.controlIntensity;
        _tInt = res.testIntensity;
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String? savedPath;
    if (!widget.isManualOnly) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final stripsDir = Directory(p.join(dir.path, 'lh_strips'));
        if (!await stripsDir.exists()) await stripsDir.create(recursive: true);
        final rawBytes = widget.imageBytes;
        final webpBytes = await Isolate.run(
          () => StripAnalyzer.compressStripToWebP(
            rawBytes,
            maxWidth: 1080,
            quality: 82,
          ),
        );
        final filePath = p.join(
          stripsDir.path,
          'lh_${DateTime.now().millisecondsSinceEpoch}.webp',
        );
        await File(filePath).writeAsBytes(webpBytes, flush: true);
        savedPath = filePath;
      } catch (_) {}
    }

    final tag = StripAnalyzer.classifyRatio(_ratio);
    await widget.state.addLhTest(
      LhTest(
        date: dateOnly(_testDate),
        recordedAt: DateTime.now(),
        imagePath: savedPath,
        tcRatio: double.parse(_ratio.toStringAsFixed(2)),
        autoRatio: widget.initial.tcRatio,
        controlIntensity: _cInt,
        testIntensity: _tInt,
        cPosition: _cPos,
        tPosition: _tPos,
        tag: tag,
        notes: _notesCtrl.text.trim(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final b = palette.brightness;
    final tag = StripAnalyzer.classifyRatio(_ratio);
    final tagCol = switch (tag) {
      LhTag.peak => LunaChartColors.ovulationLh,
      LhTag.high => LunaChartColors.periodEstrogen,
      LhTag.low => LunaChartColors.lhLow,
    };
    final tagInk = switch (tag) {
      LhTag.peak => LunaChartColors.ovulationInk(b),
      LhTag.high => LunaChartColors.periodInk(b),
      LhTag.low => LunaChartColors.lowInk(b),
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(999)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isManualOnly ? 'Log LH Reading' : 'Review LH Strip',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: tagCol.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${tag.label} · ${_ratio.toStringAsFixed(2)}',
                    style: TextStyle(color: tagInk, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ],
            ),
            if (!widget.isManualOnly) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 100,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (ctx, c) => Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(widget.imageBytes, fit: BoxFit.cover),
                        Positioned(
                          left: c.maxWidth * (0.08 + 0.84 * _cPos) - 1,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 2.5, color: LunaChartColors.periodEstrogen),
                        ),
                        Positioned(
                          left: c.maxWidth * (0.08 + 0.84 * _tPos) - 1,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 2.5, color: LunaChartColors.ovulationLh),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'C line marker (${(_cPos * 100).round()}%)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: LunaChartColors.periodInk(b),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      'T line marker (${(_tPos * 100).round()}%)',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: LunaChartColors.ovulationInk(b),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _cPos,
                min: 0.10,
                max: 0.90,
                activeColor: LunaChartColors.periodEstrogen,
                onChanged: (v) => setState(() => _cPos = v),
                onChangeEnd: (_) => _reanalyzePositions(),
              ),
              Slider(
                value: _tPos,
                min: 0.10,
                max: 0.90,
                activeColor: LunaChartColors.ovulationLh,
                onChanged: (v) => setState(() => _tPos = v),
                onChangeEnd: (_) => _reanalyzePositions(),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Fine-tune T/C Ratio', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  _ratio.toStringAsFixed(2),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: tagInk),
                ),
              ],
            ),
            Slider(
              value: _ratio.clamp(0.0, 2.5),
              min: 0.0,
              max: 2.5,
              divisions: 250,
              activeColor: tagCol,
              onChanged: (v) => setState(() => _ratio = double.parse(v.toStringAsFixed(2))),
            ),
            Text(
              'Auto-tags: Low (<0.50) · High (0.50–0.99) · Peak (≥1.00)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                hintText: 'Optional note (e.g., FMU, 2nd test today)',
                filled: true,
                fillColor: palette.surfaceAlt.withValues(alpha: 0.6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: palette.border),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: palette.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving ? 'Saving...' : 'Save Result (${tag.label})',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
