import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/luna_theme.dart';
import 'luna_motion.dart';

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
    return FrostedGlassContainer(
      palette: palette,
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.all(5),
      blurSigma: 14,
      opacity: palette.brightness == Brightness.dark ? 0.65 : 0.72,
      borderColor: palette.border.withValues(alpha: 0.65),
      shadows: [
        BoxShadow(
          color: palette.cardShadow.withValues(alpha: 0.14),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
      child: Row(
        children: AppMode.values.map((mode) {
          final isSelected = mode == selected;
          final icon = switch (mode) {
            AppMode.trackCycle => Icons.water_drop_rounded,
            AppMode.ttc => Icons.favorite_rounded,
            AppMode.pregnancy => Icons.child_friendly_rounded,
          };
          return Expanded(
            child: SquishTap(
              pressedScale: 0.93,
              selectionHaptic: true,
              onTap: () => onChanged(mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected ? palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: palette.primary.withValues(alpha: 0.16),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedScale(
                      scale: isSelected ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        icon,
                        size: 14,
                        color: isSelected
                            ? palette.primary
                            : palette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        mode.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w500,
                          color: isSelected
                              ? palette.primary
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
