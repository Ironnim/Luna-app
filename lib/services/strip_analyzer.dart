import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../models/models.dart';

class StripAnalysisResult {
  const StripAnalysisResult({
    required this.tcRatio,
    required this.controlIntensity,
    required this.testIntensity,
    required this.cPosition,
    required this.tPosition,
    required this.tag,
    required this.profile,
    required this.orientationFlipped,
    required this.croppedWidth,
    required this.croppedHeight,
  });

  final double tcRatio;
  final double controlIntensity;
  final double testIntensity;
  final double cPosition; // normalized 0..1 across horizontal strip
  final double tPosition; // normalized 0..1 across horizontal strip
  final LhTag tag;
  final List<double> profile; // smoothed baseline-subtracted dye signal
  final bool orientationFlipped;
  final int croppedWidth;
  final int croppedHeight;
}

/// Pure-Dart, 100% on-device lateral-flow LH/OPK strip intensity analyzer.
///
/// Pipeline:
/// 1. EXIF auto-orient & crop to the guided rectangular strip region.
/// 2. Compute per-pixel magenta/pink dye absorption weighted against the local
///    white-pad background percentile to compensate for uneven lighting.
/// 3. Project a 1D intensity profile perpendicular to the strip axis (central
///    50% band to reject edge shadows and bezel reflections).
/// 4. Smooth with a 5-tap Gaussian-like kernel and subtract a rolling baseline.
/// 5. Locate Control (C) and Test (T) line peaks and calculate `T / C`.
class StripAnalyzer {
  /// Calculates a clamped, rounded T/C ratio from raw dye line intensities.
  static double calculateRatio({
    required double testIntensity,
    required double controlIntensity,
  }) {
    final safeTest = math.max(0.0, testIntensity);
    final safeControl = math.max(controlIntensity, 0.01);
    final raw = safeTest / safeControl;
    return double.parse(raw.clamp(0.0, 3.0).toStringAsFixed(2));
  }

  /// Auto-tags an LH strip ratio using standard clinical-style thresholds.
  static LhTag classifyRatio(double ratio) => LhTag.fromRatio(ratio);

  /// Analyzes encoded image bytes (JPEG/PNG) within an optional normalized ROI
  /// rectangle `[left, top, width, height]` (defaults to centered horizontal strip).
  static StripAnalysisResult analyzeImageBytes(
    Uint8List bytes, {
    double roiLeft = 0.08,
    double roiTop = 0.36,
    double roiWidth = 0.84,
    double roiHeight = 0.28,
    double? manualCPosition,
    double? manualTPosition,
  }) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Could not decode strip image.');
    }
    final oriented = img.bakeOrientation(decoded);

    final cropX = (oriented.width * roiLeft).round().clamp(0, oriented.width - 1);
    final cropY = (oriented.height * roiTop).round().clamp(0, oriented.height - 1);
    final cropW = (oriented.width * roiWidth)
        .round()
        .clamp(16, oriented.width - cropX);
    final cropH = (oriented.height * roiHeight)
        .round()
        .clamp(8, oriented.height - cropY);

    var crop = img.copyCrop(
      oriented,
      x: cropX,
      y: cropY,
      width: cropW,
      height: cropH,
    );

    // If a user holds the strip vertically inside the box, rotate horizontally.
    if (crop.height > crop.width * 1.2) {
      crop = img.copyRotate(crop, angle: 90);
    }

    return analyzeStripImage(
      crop,
      manualCPosition: manualCPosition,
      manualTPosition: manualTPosition,
    );
  }

  /// Core pixel-intensity analysis on a horizontally oriented cropped strip image.
  static StripAnalysisResult analyzeStripImage(
    img.Image strip, {
    double? manualCPosition,
    double? manualTPosition,
  }) {
    final w = strip.width;
    final h = strip.height;
    final yStart = (h * 0.25).floor().clamp(0, h - 1);
    final yEnd = (h * 0.75).ceil().clamp(yStart + 1, h);

    // Extract green/blue absorption vs red channel (enhances pink/purple OPK dye).
    final rawCols = List<double>.filled(w, 0.0);
    final bgSamples = <double>[];

    for (var x = 0; x < w; x++) {
      double colSum = 0;
      int count = 0;
      for (var y = yStart; y < yEnd; y++) {
        final p = strip.getPixel(x, y);
        final r = p.rNormalized;
        final g = p.gNormalized;
        final b = p.bNormalized;
        // Pink/magenta dye strongly absorbs green while reflecting more red.
        // Combining luminance darkness + (r - g) handles both warm pink and dark purple lines.
        final lum = 0.299 * r + 0.587 * g + 0.114 * b;
        final dyeTint = math.max(0.0, (r - g) * 0.85 + (r - b) * 0.25);
        final signal = (1.0 - lum) * 0.72 + dyeTint * 0.65;
        colSum += signal;
        if (x % 2 == 0 && y % 2 == 0) bgSamples.add(lum);
        count++;
      }
      rawCols[x] = count > 0 ? colSum / count : 0.0;
    }

    bgSamples.sort();
    final bgScale = bgSamples.isEmpty
        ? 1.0
        : bgSamples[(bgSamples.length * 0.85).floor().clamp(0, bgSamples.length - 1)]
            .clamp(0.25, 1.0);

    // Normalize slightly by local strip whiteness.
    final normCols = rawCols.map((v) => v / bgScale).toList();
    final smoothed = _smooth5(normCols);
    final signal = _subtractLocalBaseline(smoothed);

    return evaluateProfile(
      signal,
      width: w,
      height: h,
      manualCPosition: manualCPosition,
      manualTPosition: manualTPosition,
    );
  }

  /// Evaluates a 1D baseline-subtracted dye intensity profile.
  /// Exposed directly for deterministic unit testing with synthetic strips.
  static StripAnalysisResult evaluateProfile(
    List<double> profile, {
    int width = 100,
    int height = 30,
    double? manualCPosition,
    double? manualTPosition,
  }) {
    final len = profile.length;
    if (len < 10) {
      return StripAnalysisResult(
        tcRatio: 0.0,
        controlIntensity: 0.01,
        testIntensity: 0.0,
        cPosition: 0.32,
        tPosition: 0.68,
        tag: LhTag.low,
        profile: profile,
        orientationFlipped: false,
        croppedWidth: width,
        croppedHeight: height,
      );
    }

    double cPos;
    double tPos;
    bool flipped = false;

    if (manualCPosition != null && manualTPosition != null) {
      cPos = manualCPosition.clamp(0.05, 0.95);
      tPos = manualTPosition.clamp(0.05, 0.95);
    } else {
      final leftIdx = _argMaxInRange(profile, (len * 0.14).floor(), (len * 0.48).ceil());
      final rightIdx = _argMaxInRange(profile, (len * 0.52).floor(), (len * 0.88).ceil());
      final leftVal = _bandMean(profile, leftIdx);
      final rightVal = _bandMean(profile, rightIdx);

      // Standard horizontal convention: Control (C) is typically the stronger line
      // on the reference half when reading left-to-right; if right is far stronger
      // than left (> 1.4x) and user hasn't fixed positions, treat it as C unless peak.
      // We keep C on left by default so users can easily fine-tune or swap C/T.
      if (leftVal < 0.02 && rightVal > leftVal) {
        cPos = rightIdx / (len - 1);
        tPos = leftIdx / (len - 1);
        flipped = true;
      } else {
        cPos = leftIdx / (len - 1);
        tPos = rightIdx / (len - 1);
      }
    }

    final cIdx = (cPos * (len - 1)).round().clamp(0, len - 1);
    final tIdx = (tPos * (len - 1)).round().clamp(0, len - 1);
    final cIntensity = math.max(0.0, _bandMean(profile, cIdx));
    final tIntensity = math.max(0.0, _bandMean(profile, tIdx));

    final ratio = calculateRatio(
      testIntensity: tIntensity,
      controlIntensity: cIntensity,
    );

    return StripAnalysisResult(
      tcRatio: ratio,
      controlIntensity: double.parse(cIntensity.toStringAsFixed(4)),
      testIntensity: double.parse(tIntensity.toStringAsFixed(4)),
      cPosition: cPos,
      tPosition: tPos,
      tag: classifyRatio(ratio),
      profile: profile,
      orientationFlipped: flipped,
      croppedWidth: width,
      croppedHeight: height,
    );
  }

  /// Generates a clean horizontal demo strip PNG bytes (useful for synthetic tests/preview).
  static Uint8List generateSyntheticStripPng({
    required double controlStrength,
    required double testStrength,
    int width = 240,
    int height = 60,
  }) {
    final im = img.Image(width: width, height: height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        // Off-white cotton nitrocellulose pad.
        double r = 244, g = 241, b = 240;
        final nx = x / (width - 1);
        final cDist = (nx - 0.34).abs() / 0.026;
        final tDist = (nx - 0.66).abs() / 0.026;
        final cDye = controlStrength * math.exp(-0.5 * cDist * cDist);
        final tDye = testStrength * math.exp(-0.5 * tDist * tDist);
        final dye = (cDye + tDye).clamp(0.0, 1.0);
        // Magenta-pink lateral flow antibody dye.
        r = r * (1 - dye * 0.25) + 185 * (dye * 0.25);
        g = g * (1 - dye * 0.85) + 32 * (dye * 0.85);
        b = b * (1 - dye * 0.55) + 95 * (dye * 0.55);
        im.setPixelRgb(x, y, r.round().clamp(0, 255), g.round().clamp(0, 255), b.round().clamp(0, 255));
      }
    }
    return Uint8List.fromList(img.encodePng(im));
  }

  /// Compresses a captured LH strip photo into lossy WebP (max [maxWidth] px
  /// wide, preserving aspect ratio and EXIF orientation) so local strip storage
  /// stays lean without sacrificing line readability.
  static Uint8List compressStripToWebP(
    Uint8List rawBytes, {
    int maxWidth = 1080,
    int quality = 82,
    int method = 2,
  }) {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode strip image for WebP conversion.');
    }
    var oriented = img.bakeOrientation(decoded);
    if (oriented.width > maxWidth) {
      oriented = img.copyResize(
        oriented,
        width: maxWidth,
        interpolation: img.Interpolation.linear,
      );
    }
    return Uint8List.fromList(
      img.encodeWebP(
        oriented,
        lossless: false,
        quality: quality.clamp(1, 100),
        method: method.clamp(0, 6),
      ),
    );
  }

  static List<double> _smooth5(List<double> input) {
    final n = input.length;
    final out = List<double>.filled(n, 0.0);
    const kernel = [1.0, 2.0, 4.0, 2.0, 1.0];
    const kSum = 10.0;
    for (var i = 0; i < n; i++) {
      double acc = 0;
      for (var k = -2; k <= 2; k++) {
        final idx = (i + k).clamp(0, n - 1);
        acc += input[idx] * kernel[k + 2];
      }
      out[i] = acc / kSum;
    }
    return out;
  }

  static List<double> _subtractLocalBaseline(List<double> input) {
    final n = input.length;
    final win = math.max(5, (n * 0.14).round());
    final out = List<double>.filled(n, 0.0);
    for (var i = 0; i < n; i++) {
      final start = math.max(0, i - win);
      final end = math.min(n - 1, i + win);
      final slice = input.sublist(start, end + 1)..sort();
      // 25th percentile reliably tracks the white pad floor without being pulled up by lines.
      final floorVal = slice[(slice.length * 0.25).floor()];
      out[i] = math.max(0.0, input[i] - floorVal);
    }
    return out;
  }

  static int _argMaxInRange(List<double> data, int start, int end) {
    final s = start.clamp(0, data.length - 1);
    final e = end.clamp(s + 1, data.length);
    var bestIdx = s;
    var bestVal = data[s];
    for (var i = s + 1; i < e; i++) {
      if (data[i] > bestVal) {
        bestVal = data[i];
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  static double _bandMean(List<double> data, int center) {
    final radius = math.max(1, (data.length * 0.015).round());
    final start = math.max(0, center - radius);
    final end = math.min(data.length - 1, center + radius);
    double sum = 0;
    int count = 0;
    for (var i = start; i <= end; i++) {
      sum += data[i];
      count++;
    }
    return count > 0 ? sum / count : 0.0;
  }
}
