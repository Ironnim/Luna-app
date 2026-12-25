import 'package:flutter/material.dart';
import '../l10n/l10n_helpers.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import 'luna_motion.dart';

IconData _iconForMode(AppMode mode) => switch (mode) {
      AppMode.trackCycle => Icons.water_drop_rounded,
      AppMode.ttc => Icons.favorite_rounded,
      AppMode.pregnancy => Icons.child_friendly_rounded,
    };

/// Vertical (top-to-bottom) full-width mode selector cards.
/// Always displays complete titles and plain-language descriptions with no truncation.
class ModeSwitcherPill extends StatelessWidget {
  const ModeSwitcherPill({
    super.key,
    required this.palette,
    required this.selected,
    required this.onChanged,
  });

  final LunaPalette palette;
  final AppMode selected;
  final ValueChanged<AppMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(AppMode.values.length, (i) {
        final mode = AppMode.values[i];
        final isSelected = mode == selected;
        return Padding(
          padding: EdgeInsets.only(bottom: i == AppMode.values.length - 1 ? 0 : 10),
          child: SquishTap(
            pressedScale: 0.96,
            selectionHaptic: true,
            onTap: () => onChanged(mode),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? palette.primarySoft.withValues(alpha: 0.78)
                    : palette.surfaceAlt.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? palette.primary : palette.border,
                  width: isSelected ? 1.8 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: palette.primary.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected ? palette.primary : palette.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? palette.primary
                            : palette.border.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Icon(
                      _iconForMode(mode),
                      size: 20,
                      color: isSelected ? palette.onPrimary : palette.primaryInk,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizedModeTitle(l10n, mode),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? palette.primaryInk : palette.textPrimary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          localizedModeDesc(l10n, mode),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 12.5,
                                height: 1.32,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      color: palette.primaryInk,
                      size: 24,
                    )
                  else
                    Icon(
                      Icons.circle_outlined,
                      color: palette.border,
                      size: 24,
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Compact frosted trigger pill for the Home screen header.
class ModePickerButton extends StatelessWidget {
  const ModePickerButton({
    super.key,
    required this.palette,
    required this.selected,
    required this.onChanged,
  });

  final LunaPalette palette;
  final AppMode selected;
  final ValueChanged<AppMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SquishTap(
      pressedScale: 0.96,
      selectionHaptic: true,
      semanticLabel: '${localizedModeTitle(l10n, selected)}, ${l10n.switchMode}',
      onTap: () => showModePickerSheet(
        context,
        palette: palette,
        selected: selected,
        onChanged: onChanged,
      ),
      child: FrostedGlassContainer(
        palette: palette,
        borderRadius: BorderRadius.circular(24),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        blurSigma: 14,
        opacity: palette.brightness == Brightness.dark ? 0.68 : 0.78,
        borderColor: palette.primary.withValues(alpha: 0.25),
        shadows: [
          BoxShadow(
            color: palette.cardShadow.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(_iconForMode(selected), color: palette.primaryInk, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedModeTitle(l10n, selected),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    localizedModeDesc(l10n, selected),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.primarySoft.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.switchMode,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.primaryInk,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: palette.primaryInk),
                    ],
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

Future<void> showModePickerSheet(
  BuildContext context, {
  required LunaPalette palette,
  required AppMode selected,
  required ValueChanged<AppMode> onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    ),
    backgroundColor: palette.surface,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.chooseFocusTitle,
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.chooseFocusSubtitle,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ModeSwitcherPill(
              palette: palette,
              selected: selected,
              onChanged: (mode) {
                Navigator.of(ctx).pop();
                onChanged(mode);
              },
            ),
          ],
        ),
      );
    },
  );
}
