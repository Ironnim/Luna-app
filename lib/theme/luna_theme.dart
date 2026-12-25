import 'package:flutter/material.dart';
import '../widgets/luna_motion.dart';

enum LunaThemeId {
  pinkCoral,
  lavender,
  softSage,
  warmPeach,
  midnightPlum,
}

/// Fixed high-contrast semantic chart & cycle palette used across ALL light
/// and dark themes so graphs never flatten into monochrome theme colors.
abstract final class LunaChartColors {
  static const Color periodEstrogen = Color(0xFFF0627D); // Coral-Pink
  static const Color fertileWindow = Color(0xFF26A69A);  // Clear Teal
  static const Color ovulationLh = Color(0xFF6C7BFF);    // Periwinkle / Indigo-Blue
  static const Color progesterone = Color(0xFFF2A65A);   // Warm Golden Amber
  static const Color irregular = Color(0xFFE68A2E);      // Amber alert
  static const Color lhLow = Color(0xFF8B93A7);          // Neutral slate

  // Accessible WCAG AA (>= 4.7:1) text ink variants for light surfaces while
  // keeping graph strokes, dots, bands, and legend swatches unchanged above.
  static Color periodInk(Brightness b) =>
      b == Brightness.dark ? periodEstrogen : const Color(0xFFC22E50);
  static Color fertileInk(Brightness b) =>
      b == Brightness.dark ? fertileWindow : const Color(0xFF147A70);
  static Color ovulationInk(Brightness b) =>
      b == Brightness.dark ? ovulationLh : const Color(0xFF4350D6);
  static Color progesteroneInk(Brightness b) =>
      b == Brightness.dark ? progesterone : const Color(0xFF96570C);
  static Color irregularInk(Brightness b) =>
      b == Brightness.dark ? irregular : const Color(0xFFA34F08);
  static Color lowInk(Brightness b) =>
      b == Brightness.dark ? lhLow : const Color(0xFF5B6478);

  /// High-contrast text color placed ON a solid semantic fill.
  static Color onColor(Color bg) =>
      bg == progesterone || bg == irregular ? const Color(0xFF2B1800) : Colors.white;
}

@immutable
class LunaPalette {
  const LunaPalette({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.primary,
    required this.primarySoft,
    required this.secondary,
    required this.accentOvulation,
    required this.accentFertile,
    required this.accentPeriod,
    required this.accentLuteal,
    required this.accentPeak,
    required this.accentHigh,
    required this.accentLow,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.cardShadow,
  });

  final LunaThemeId id;
  final String name;
  final String subtitle;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color primary;
  final Color primarySoft;
  final Color secondary;
  final Color accentOvulation;
  final Color accentFertile;
  final Color accentPeriod;
  final Color accentLuteal;
  final Color accentPeak;
  final Color accentHigh;
  final Color accentLow;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color cardShadow;

  /// Accessible foreground color placed on a solid [primary] surface.
  Color get onPrimary =>
      brightness == Brightness.dark ? const Color(0xFF1F0D18) : Colors.white;

  /// Accessible text color when [primary] is rendered as small text on [surface].
  Color get primaryInk => switch (id) {
        LunaThemeId.pinkCoral => const Color(0xFFC22E50),
        LunaThemeId.lavender => const Color(0xFF6344CC),
        LunaThemeId.softSage => const Color(0xFF196E54),
        LunaThemeId.warmPeach => const Color(0xFFB54622),
        LunaThemeId.midnightPlum => primary,
      };

  static const pinkCoral = LunaPalette(
    id: LunaThemeId.pinkCoral,
    name: 'Pink Coral',
    subtitle: 'Warm blush & coral rose',
    brightness: Brightness.light,
    background: Color(0xFFFFF5F7),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFEBF0),
    primary: Color(0xFFF25C78),
    primarySoft: Color(0xFFFFE0E7),
    secondary: Color(0xFF26A69A),
    accentOvulation: LunaChartColors.ovulationLh,
    accentFertile: LunaChartColors.fertileWindow,
    accentPeriod: LunaChartColors.periodEstrogen,
    accentLuteal: LunaChartColors.progesterone,
    accentPeak: LunaChartColors.ovulationLh,
    accentHigh: LunaChartColors.periodEstrogen,
    accentLow: LunaChartColors.lhLow,
    textPrimary: Color(0xFF241B22),
    textSecondary: Color(0xFF6F5F69),
    border: Color(0xFFF2DCE2),
    cardShadow: Color(0x14D95B7A),
  );

  static const lavender = LunaPalette(
    id: LunaThemeId.lavender,
    name: 'Lavender & White',
    subtitle: 'Crisp white with soft lilac accents',
    brightness: Brightness.light,
    background: Color(0xFFFAF8FF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF1EDFF),
    primary: Color(0xFF7C5CE6),
    primarySoft: Color(0xFFECE6FF),
    secondary: Color(0xFF26A69A),
    accentOvulation: LunaChartColors.ovulationLh,
    accentFertile: LunaChartColors.fertileWindow,
    accentPeriod: LunaChartColors.periodEstrogen,
    accentLuteal: LunaChartColors.progesterone,
    accentPeak: LunaChartColors.ovulationLh,
    accentHigh: LunaChartColors.periodEstrogen,
    accentLow: LunaChartColors.lhLow,
    textPrimary: Color(0xFF201A33),
    textSecondary: Color(0xFF686080),
    border: Color(0xFFE6DFF7),
    cardShadow: Color(0x127C5CE6),
  );

  static const softSage = LunaPalette(
    id: LunaThemeId.softSage,
    name: 'Soft Sage',
    subtitle: 'Fresh mint-eucalyptus & warm white',
    brightness: Brightness.light,
    background: Color(0xFFF4FCF8),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE2F5EC),
    primary: Color(0xFF1F8467),
    primarySoft: Color(0xFFD5F2E6),
    secondary: Color(0xFFF0627D),
    accentOvulation: LunaChartColors.ovulationLh,
    accentFertile: LunaChartColors.fertileWindow,
    accentPeriod: LunaChartColors.periodEstrogen,
    accentLuteal: LunaChartColors.progesterone,
    accentPeak: LunaChartColors.ovulationLh,
    accentHigh: LunaChartColors.periodEstrogen,
    accentLow: LunaChartColors.lhLow,
    textPrimary: Color(0xFF1A2B24),
    textSecondary: Color(0xFF567065),
    border: Color(0xFFCFE8DC),
    cardShadow: Color(0x121F8467),
  );

  static const warmPeach = LunaPalette(
    id: LunaThemeId.warmPeach,
    name: 'Warm Peach',
    subtitle: 'Gentle sunset & terracotta',
    brightness: Brightness.light,
    background: Color(0xFFFFF6F0),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFE9DB),
    primary: Color(0xFFE6734D),
    primarySoft: Color(0xFFFFE0D1),
    secondary: Color(0xFF26A69A),
    accentOvulation: LunaChartColors.ovulationLh,
    accentFertile: LunaChartColors.fertileWindow,
    accentPeriod: LunaChartColors.periodEstrogen,
    accentLuteal: LunaChartColors.progesterone,
    accentPeak: LunaChartColors.ovulationLh,
    accentHigh: LunaChartColors.periodEstrogen,
    accentLow: LunaChartColors.lhLow,
    textPrimary: Color(0xFF2B1D17),
    textSecondary: Color(0xFF776156),
    border: Color(0xFFF2DFD2),
    cardShadow: Color(0x14D66D48),
  );

  static const midnightPlum = LunaPalette(
    id: LunaThemeId.midnightPlum,
    name: 'Midnight Plum',
    subtitle: 'OLED dark with vibrant chart colors',
    brightness: Brightness.dark,
    background: Color(0xFF0C0912),
    surface: Color(0xFF191323),
    surfaceAlt: Color(0xFF251C34),
    primary: Color(0xFFF47C98),
    primarySoft: Color(0xFF3A1F31),
    secondary: Color(0xFF6C7BFF),
    accentOvulation: LunaChartColors.ovulationLh,
    accentFertile: LunaChartColors.fertileWindow,
    accentPeriod: LunaChartColors.periodEstrogen,
    accentLuteal: LunaChartColors.progesterone,
    accentPeak: LunaChartColors.ovulationLh,
    accentHigh: LunaChartColors.periodEstrogen,
    accentLow: LunaChartColors.lhLow,
    textPrimary: Color(0xFFF6F1FA),
    textSecondary: Color(0xFFB3A6C4),
    border: Color(0xFF2E2340),
    cardShadow: Color(0x40000000),
  );

  static const List<LunaPalette> all = [
    pinkCoral,
    lavender,
    softSage,
    warmPeach,
    midnightPlum,
  ];

  static LunaPalette fromId(LunaThemeId id) {
    return all.firstWhere((p) => p.id == id, orElse: () => pinkCoral);
  }

  static LunaPalette fromString(String? raw) {
    if (raw == null) return pinkCoral;
    return all.firstWhere(
      (p) => p.id.name == raw,
      orElse: () => pinkCoral,
    );
  }

  ThemeData toThemeData() {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: isDark ? const Color(0xFF0A1412) : Colors.white,
      error: isDark ? const Color(0xFFFF7A88) : const Color(0xFFC73348),
      onError: isDark ? const Color(0xFF2B060B) : Colors.white,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceAlt,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: border.withValues(alpha: isDark ? 0.65 : 0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return surfaceAlt;
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primarySoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : textSecondary,
            size: 24,
          );
        }),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: textPrimary,
          letterSpacing: -0.6,
        ),
        headlineSmall: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.2,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.35,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
      ),
    );
  }
}

class LunaCard extends StatelessWidget {
  const LunaCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.radius = 30,
    this.onTap,
  });

  final LunaPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = palette.brightness == Brightness.dark;
    final defaultFill = isDark
        ? palette.surface.withValues(alpha: 0.90)
        : palette.surface.withValues(alpha: 0.92);
    final defaultBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.95);

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? defaultFill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? defaultBorder,
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: isDark ? 0.10 : 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
    if (onTap == null) return card;
    return SquishTap(
      pressedScale: 0.95,
      onTap: onTap,
      child: card,
    );
  }
}
