import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../theme/luna_theme.dart';

/// Shared Apple-style bouncy overscroll physics used across Luna.
const ScrollPhysics kLunaScrollPhysics = BouncingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

bool lunaReduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

Duration lunaDuration(BuildContext context, int milliseconds) =>
    lunaReduceMotion(context)
        ? Duration.zero
        : Duration(milliseconds: milliseconds);

AnimationStyle lunaSheetAnimationStyle(BuildContext context) =>
    lunaReduceMotion(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 240),
            reverseDuration: Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

class LunaScrollBehavior extends MaterialScrollBehavior {
  const LunaScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => kLunaScrollPhysics;
}

/// GPU-accelerated tactile "squish & spring-pop" wrapper.
/// Uses [Listener] for 0ms press response (never delayed by scroll arenas)
/// and [ScaleTransition] so zero widget rebuilds happen during 60/120fps springs.
class SquishTap extends StatefulWidget {
  const SquishTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.92,
    this.haptic = true,
    this.selectionHaptic = false,
    this.semanticLabel,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;
  final bool selectionHaptic;
  final String? semanticLabel;
  final bool? selected;

  @override
  State<SquishTap> createState() => _SquishTapState();
}

class _SquishTapState extends State<SquishTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Offset? _downPos;
  bool _pointerActive = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _springTo(
    double target, {
    double stiffness = 460,
    double damping = 16,
    double velocity = 0.0,
  }) {
    if (mounted && lunaReduceMotion(context)) {
      _ctrl.value = 1.0;
      return;
    }
    final sim = SpringSimulation(
      SpringDescription(mass: 1.0, stiffness: stiffness, damping: damping),
      _ctrl.value,
      target,
      velocity,
    );
    _ctrl.animateWith(sim);
  }

  void _handlePointerDown(PointerDownEvent e) {
    if (widget.onTap == null) return;
    _downPos = e.position;
    _pointerActive = true;
    _springTo(widget.pressedScale, stiffness: 560, damping: 24);
  }

  void _handlePointerUp(PointerUpEvent e) {
    if (!_pointerActive) return;
    _pointerActive = false;
    _springTo(1.0, stiffness: 320, damping: 13, velocity: 1.8);
    _downPos = null;
  }

  void _handlePointerMove(PointerMoveEvent e) {
    if (!_pointerActive || _downPos == null) return;
    if ((e.position - _downPos!).distance > 18) {
      _pointerActive = false;
      _springTo(1.0, stiffness: 340, damping: 18);
    }
  }

  void _handlePointerCancel(PointerCancelEvent _) {
    if (!_pointerActive) return;
    _pointerActive = false;
    _springTo(1.0, stiffness: 340, damping: 18);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    final reduced = mounted && lunaReduceMotion(context);
    if (!reduced && _ctrl.value > 0.97) {
      _ctrl.value = widget.pressedScale;
      _springTo(1.0, stiffness: 320, damping: 13, velocity: 1.8);
    }
    if (widget.haptic) {
      if (widget.selectionHaptic) {
        HapticFeedback.selectionClick();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return Semantics(
      button: true,
      enabled: true,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _handlePointerDown,
        onPointerUp: _handlePointerUp,
        onPointerMove: _handlePointerMove,
        onPointerCancel: _handlePointerCancel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          child: ScaleTransition(
            scale: _ctrl,
            alignment: Alignment.center,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Dreamy softly-animated pastel ambient backdrop behind Luna screens so
/// frosted glass and bubbly white cards visibly float with depth.
class LunaAmbientBackground extends StatefulWidget {
  const LunaAmbientBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  final LunaPalette palette;
  final Widget child;

  @override
  State<LunaAmbientBackground> createState() => _LunaAmbientBackgroundState();
}

class _LunaAmbientBackgroundState extends State<LunaAmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = lunaReduceMotion(context);
    if (reduce && _animating) {
      _drift.stop();
      _animating = false;
    } else if (!reduce && !_animating) {
      _drift.repeat(reverse: true);
      _animating = true;
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final isDark = p.brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: lunaDuration(context, 240),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                p.background,
                Color.lerp(p.background, p.primarySoft, isDark ? 0.25 : 0.42)!,
                Color.lerp(p.background, p.surfaceAlt, isDark ? 0.35 : 0.55)!,
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _drift,
              builder: (context, _) {
                final t = _drift.value;
                return CustomPaint(
                  painter: _AmbientOrbsPainter(
                    primary: p.primary.withValues(alpha: isDark ? 0.20 : 0.16),
                    secondary: p.secondary.withValues(alpha: isDark ? 0.18 : 0.14),
                    warm: p.accentLuteal.withValues(alpha: isDark ? 0.14 : 0.12),
                    t: t,
                  ),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AmbientOrbsPainter extends CustomPainter {
  _AmbientOrbsPainter({
    required this.primary,
    required this.secondary,
    required this.warm,
    required this.t,
  });

  final Color primary;
  final Color secondary;
  final Color warm;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final wave1 = math.sin(t * math.pi);
    final wave2 = math.cos(t * math.pi);

    void drawOrb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(size.width * (0.18 + 0.08 * wave1), size.height * (0.10 + 0.05 * wave2)),
      size.width * 0.62,
      primary,
    );
    drawOrb(
      Offset(size.width * (0.88 - 0.09 * wave1), size.height * (0.36 + 0.08 * wave1)),
      size.width * 0.56,
      secondary,
    );
    drawOrb(
      Offset(size.width * (0.30 + 0.10 * wave2), size.height * (0.84 - 0.06 * wave1)),
      size.width * 0.64,
      warm,
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientOrbsPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}

/// Playful springy entrance for bubbly cards on load / mode switch.
class LunaPopIn extends StatefulWidget {
  const LunaPopIn({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  final Widget child;
  final int delayMs;

  @override
  State<LunaPopIn> createState() => _LunaPopInState();
}

class _LunaPopInState extends State<LunaPopIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _opacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.80, curve: Curves.easeOut),
    );
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (lunaReduceMotion(context)) {
      _ctrl.value = 1.0;
    } else if (widget.delayMs == 0) {
      _ctrl.forward();
    } else {
      Future<void>.delayed(Duration(milliseconds: widget.delayMs.clamp(0, 120)), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (lunaReduceMotion(context)) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// Smooth bouncy number/text transition when stepping values (e.g. 28 → 29 days).
class LunaBumpValue extends StatelessWidget {
  const LunaBumpValue({
    super.key,
    required this.value,
    this.style,
  });

  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (lunaReduceMotion(context)) {
      return Text(value, textAlign: TextAlign.center, style: style);
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(anim),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: Text(
        value,
        key: ValueKey(value),
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

/// Subtle frosted-glass surface with backdrop blur and soft specular highlight border.
class FrostedGlassContainer extends StatelessWidget {
  const FrostedGlassContainer({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(30)),
    this.padding = EdgeInsets.zero,
    this.opacity,
    this.blurSigma = 20.0,
    this.borderColor,
    this.shadows,
  });

  final LunaPalette palette;
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double? opacity;
  final double blurSigma;
  final Color? borderColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final isDark = palette.brightness == Brightness.dark;
    final fillAlpha = opacity ?? (isDark ? 0.66 : 0.74);
    final edge = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.92));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: fillAlpha),
            borderRadius: borderRadius,
            border: Border.all(color: edge, width: 1.2),
            boxShadow: shadows ??
                [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: isDark ? 0.14 : 0.10),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Smooth fade + gentle upward slide when switching modes or tabs.
/// Honors Android's Reduce motion setting with an instant switch.
class LunaFadeSlideSwitcher extends StatelessWidget {
  const LunaFadeSlideSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (lunaReduceMotion(context)) return child;
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, anim) {
        final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(anim);
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: widget,
          ),
        );
      },
      child: child,
    );
  }
}

/// Floating frosted-glass bottom navigation bar with a gliding spring bubble pill.
class FrostedBottomNav extends StatelessWidget {
  const FrostedBottomNav({
    super.key,
    required this.palette,
    required this.currentIndex,
    required this.onTap,
  });

  final LunaPalette palette;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
      (Icons.calendar_month_outlined, Icons.calendar_month_rounded, l10n.navCalendar),
      (Icons.show_chart_rounded, Icons.ssid_chart_rounded, l10n.navCharts),
      (Icons.biotech_outlined, Icons.biotech_rounded, l10n.navTests),
      (Icons.settings_outlined, Icons.settings_rounded, l10n.navSettings),
    ];
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final alignX = -1.0 + (2.0 * currentIndex) / (items.length - 1);
    final reduce = lunaReduceMotion(context);

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad > 0 ? bottomPad + 4 : 14),
        child: FrostedGlassContainer(
          palette: palette,
          borderRadius: BorderRadius.circular(34),
          padding: const EdgeInsets.all(7),
          blurSigma: 24,
          shadows: [
            BoxShadow(
              color: palette.primary.withValues(
                alpha: palette.brightness == Brightness.dark ? 0.20 : 0.16,
              ),
              blurRadius: 32,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: palette.cardShadow.withValues(alpha: 0.20),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          child: SizedBox(
            height: 62,
            child: Stack(
              children: [
                AnimatedAlign(
                  alignment: Alignment(alignX, 0),
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: FractionallySizedBox(
                    widthFactor: 1 / items.length,
                    heightFactor: 1.0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              palette.primarySoft,
                              palette.primarySoft.withValues(alpha: 0.72),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: palette.primary.withValues(alpha: 0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(items.length, (i) {
                    final item = items[i];
                    final selected = i == currentIndex;
                    return Expanded(
                      child: SquishTap(
                        pressedScale: 0.86,
                        selectionHaptic: true,
                        selected: selected,
                        semanticLabel: item.$3,
                        onTap: () => onTap(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: selected && !reduce ? 1.12 : 1.0,
                                duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                child: Icon(
                                  selected ? item.$2 : item.$1,
                                  size: 22,
                                  color: selected
                                      ? palette.primaryInk
                                      : palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.$3,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    height: 1.15,
                                    fontWeight:
                                        selected ? FontWeight.w800 : FontWeight.w600,
                                    color: selected
                                        ? palette.primaryInk
                                        : palette.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
