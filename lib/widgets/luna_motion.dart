import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../theme/luna_theme.dart';

/// Shared Apple-style bouncy overscroll physics used across Luna.
const ScrollPhysics kLunaScrollPhysics = BouncingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

class LunaScrollBehavior extends MaterialScrollBehavior {
  const LunaScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => kLunaScrollPhysics;
}

/// Tactile "squish & spring-pop" micro-interaction wrapper.
/// Scales smoothly down to [pressedScale] on touch and springs back with
/// subtle bounce on release, paired with light haptic feedback.
class SquishTap extends StatefulWidget {
  const SquishTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
    this.haptic = true,
    this.selectionHaptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;
  final bool selectionHaptic;

  @override
  State<SquishTap> createState() => _SquishTapState();
}

class _SquishTapState extends State<SquishTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController.unbounded(vsync: this, value: 1.0)
      ..addListener(() {
        if (mounted) setState(() => _scale = _ctrl.value);
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _springTo(double target, {double stiffness = 420, double damping = 22}) {
    final sim = SpringSimulation(
      SpringDescription(mass: 1.0, stiffness: stiffness, damping: damping),
      _ctrl.value,
      target,
      0.0,
    );
    _ctrl.animateWith(sim);
  }

  void _onDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    _springTo(widget.pressedScale, stiffness: 520, damping: 28);
  }

  void _onUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    _springTo(1.0, stiffness: 360, damping: 16);
    if (widget.haptic) {
      if (widget.selectionHaptic) {
        HapticFeedback.selectionClick();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    widget.onTap?.call();
  }

  void _onCancel() {
    if (widget.onTap == null) return;
    _springTo(1.0, stiffness: 360, damping: 16);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onDown,
      onTapUp: _onUp,
      onTapCancel: _onCancel,
      child: Transform.scale(
        scale: _scale,
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

/// Subtle frosted-glass surface with backdrop blur and soft specular border.
class FrostedGlassContainer extends StatelessWidget {
  const FrostedGlassContainer({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.padding = EdgeInsets.zero,
    this.opacity,
    this.blurSigma = 18.0,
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
    final fillAlpha = opacity ?? (isDark ? 0.72 : 0.78);
    final edge = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.85));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: fillAlpha),
            borderRadius: borderRadius,
            border: Border.all(color: edge, width: 1.1),
            boxShadow: shadows ??
                [
                  BoxShadow(
                    color: palette.cardShadow,
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Smooth fade + gentle upward slide entrance when switching modes or sections.
class LunaFadeSlideSwitcher extends StatelessWidget {
  const LunaFadeSlideSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 380),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, anim) {
        final fade = CurvedAnimation(parent: anim, curve: Curves.easeOut);
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(anim);
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: widget),
        );
      },
      child: child,
    );
  }
}

/// Floating frosted-glass bottom navigation bar with springy squish icons.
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

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Calendar'),
    (Icons.show_chart_rounded, Icons.ssid_chart_rounded, 'Charts'),
    (Icons.biotech_outlined, Icons.biotech_rounded, 'Tests'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad > 0 ? bottomPad : 14),
      child: FrostedGlassContainer(
        palette: palette,
        borderRadius: BorderRadius.circular(32),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        blurSigma: 22,
        shadows: [
          BoxShadow(
            color: palette.cardShadow.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final selected = i == currentIndex;
            return Expanded(
              child: SquishTap(
                pressedScale: 0.90,
                selectionHaptic: true,
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    color: selected
                        ? palette.primarySoft.withValues(alpha: 0.92)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: selected ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          selected ? item.$2 : item.$1,
                          size: 23,
                          color: selected ? palette.primary : palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected ? palette.primary : palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
