import 'package:flutter/material.dart';
import '../theme/luna_theme.dart';
import 'luna_motion.dart';

/// Clean, warm empty-state component (minimal icon + 1 short sentence + 1 clear action).
/// Sized predictably so transitioning from empty to populated minimizes layout shift.
class LunaEmptyState extends StatelessWidget {
  const LunaEmptyState({
    super.key,
    required this.palette,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.accentColor,
    this.compact = false,
    this.actionKey,
  });

  final LunaPalette palette;
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? accentColor;
  final bool compact;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? palette.primary;
    final accentInk = accentColor == null
        ? palette.primaryInk
        : (accent == LunaChartColors.periodEstrogen
            ? LunaChartColors.periodInk(palette.brightness)
            : accent == LunaChartColors.fertileWindow
                ? LunaChartColors.fertileInk(palette.brightness)
                : accent == LunaChartColors.ovulationLh
                    ? LunaChartColors.ovulationInk(palette.brightness)
                    : accent == LunaChartColors.progesterone
                        ? LunaChartColors.progesteroneInk(palette.brightness)
                        : palette.primaryInk);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 16,
          vertical: compact ? 8 : 14,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: compact ? 38 : 46,
              height: compact ? 38 : 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(compact ? 12 : 16),
              ),
              child: Icon(icon, size: compact ? 20 : 24, color: accentInk),
            ),
            SizedBox(height: compact ? 8 : 10),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: compact ? 12 : 13,
                    height: 1.35,
                    color: palette.textSecondary,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? 10 : 12),
              SquishTap(
                key: actionKey,
                pressedScale: 0.94,
                semanticLabel: actionLabel,
                onTap: onAction,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            actionLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: palette.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cold-start placeholder reserving the exact vertical geometry of Home's
/// greeting header, Mode pill, Week strip, Hormone curve card, and Quick Actions
/// so zero layout jump occurs when local SQLite data resolves.
class LunaColdStartSkeleton extends StatelessWidget {
  const LunaColdStartSkeleton({super.key, required this.palette});
  final LunaPalette palette;

  Widget _box(double width, double height, {double radius = 20}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.surfaceAlt.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 118),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _box(180, 26, radius: 10),
                      const SizedBox(height: 6),
                      _box(128, 14, radius: 7),
                    ],
                  ),
                ),
                _box(48, 48, radius: 999),
              ],
            ),
            const SizedBox(height: 16),
            _box(double.infinity, 64, radius: 24),
            const SizedBox(height: 16),
            SizedBox(
              height: 94,
              child: Row(
                children: List.generate(
                  5,
                  (i) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == 4 ? 0 : 9),
                      child: _box(double.infinity, 94, radius: 20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _box(double.infinity, 296, radius: 28),
            const SizedBox(height: 18),
            _box(double.infinity, 78, radius: 24),
            const SizedBox(height: 12),
            SizedBox(
              height: 112,
              child: Row(
                children: [
                  Expanded(child: _box(double.infinity, 112, radius: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: _box(double.infinity, 112, radius: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: _box(double.infinity, 112, radius: 22)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
