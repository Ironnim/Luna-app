import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:luna/models/models.dart';
import 'package:luna/services/strip_analyzer.dart';

void main() {
  group('StripAnalyzer ratio & tagging', () {
    test('calculates accurate T/C ratio and handles zero control safely', () {
      expect(StripAnalyzer.calculateRatio(testIntensity: 0.25, controlIntensity: 0.80), 0.31);
      expect(StripAnalyzer.calculateRatio(testIntensity: 0.60, controlIntensity: 0.80), 0.75);
      expect(StripAnalyzer.calculateRatio(testIntensity: 0.96, controlIntensity: 0.80), 1.20);
      expect(StripAnalyzer.calculateRatio(testIntensity: 0.0, controlIntensity: 0.50), 0.0);
      expect(StripAnalyzer.calculateRatio(testIntensity: 5.0, controlIntensity: 0.0), 3.0);
    });

    test('classifies Low (<0.50), High (0.50-0.99), and Peak (>=1.00)', () {
      expect(StripAnalyzer.classifyRatio(0.0), LhTag.low);
      expect(StripAnalyzer.classifyRatio(0.49), LhTag.low);
      expect(StripAnalyzer.classifyRatio(0.50), LhTag.high);
      expect(StripAnalyzer.classifyRatio(0.99), LhTag.high);
      expect(StripAnalyzer.classifyRatio(1.00), LhTag.peak);
      expect(StripAnalyzer.classifyRatio(1.85), LhTag.peak);
    });
  });

  group('StripAnalyzer synthetic strip image pipeline', () {
    test('detects Low LH strip from faint test line', () {
      final png = StripAnalyzer.generateSyntheticStripPng(
        controlStrength: 0.90,
        testStrength: 0.20,
      );
      final res = StripAnalyzer.analyzeImageBytes(
        png,
        roiLeft: 0.0,
        roiTop: 0.0,
        roiWidth: 1.0,
        roiHeight: 1.0,
      );
      expect(res.tag, LhTag.low);
      expect(res.tcRatio, lessThan(0.5));
      expect(res.cPosition, inInclusiveRange(0.28, 0.40));
      expect(res.tPosition, inInclusiveRange(0.60, 0.72));
    });

    test('detects High LH strip from moderately strong test line', () {
      final png = StripAnalyzer.generateSyntheticStripPng(
        controlStrength: 0.90,
        testStrength: 0.65,
      );
      final res = StripAnalyzer.analyzeImageBytes(
        png,
        roiLeft: 0.0,
        roiTop: 0.0,
        roiWidth: 1.0,
        roiHeight: 1.0,
      );
      expect(res.tag, LhTag.high);
      expect(res.tcRatio, inInclusiveRange(0.50, 0.99));
    });

    test('detects Peak LH strip when test line >= control line', () {
      final png = StripAnalyzer.generateSyntheticStripPng(
        controlStrength: 0.72,
        testStrength: 0.95,
      );
      final res = StripAnalyzer.analyzeImageBytes(
        png,
        roiLeft: 0.0,
        roiTop: 0.0,
        roiWidth: 1.0,
        roiHeight: 1.0,
      );
      expect(res.tag, LhTag.peak);
      expect(res.tcRatio, greaterThanOrEqualTo(1.0));
    });

    test('respects manual C/T marker overrides', () {
      final png = StripAnalyzer.generateSyntheticStripPng(
        controlStrength: 0.85,
        testStrength: 0.85,
      );
      final res = StripAnalyzer.analyzeImageBytes(
        png,
        roiLeft: 0.0,
        roiTop: 0.0,
        roiWidth: 1.0,
        roiHeight: 1.0,
        manualCPosition: 0.34,
        manualTPosition: 0.66,
      );
      expect(res.cPosition, 0.34);
      expect(res.tPosition, 0.66);
      expect(res.tcRatio, inInclusiveRange(0.85, 1.15));
    });

    test('compressStripToWebP resizes to maxWidth 1080 and outputs valid WebP bytes', () {
      final png = StripAnalyzer.generateSyntheticStripPng(
        controlStrength: 0.90,
        testStrength: 0.75,
        width: 1440,
        height: 240,
      );
      final webp = StripAnalyzer.compressStripToWebP(
        png,
        maxWidth: 1080,
        quality: 82,
      );

      expect(webp.length, greaterThan(12));
      expect(ascii.decode(webp.sublist(0, 4)), 'RIFF');
      expect(ascii.decode(webp.sublist(8, 12)), 'WEBP');
      final decoded = img.decodeWebP(webp);
      expect(decoded, isNotNull);
      expect(decoded!.width, 1080);
      expect(decoded.height, 180);
      expect(webp.length, lessThan(png.length));
    });
  });
}
