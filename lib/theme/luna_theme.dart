import 'package:flutter/material.dart';
import '../widgets/luna_motion.dart';

enum LunaThemeId {
  pinkCoral,
  lavender,
  softSage,
  warmPeach,
  midnightPlum,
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
    secondary: Color(0xFF39A9A0),
    accentOvulation: Color(0xFF7B61FF),
    accentFertile: Color(0xFF2FA89B),
    accentPeriod: Color(0xFFF25C78),
    accentLuteal: Color(0xFFF29F67),
    accentPeak: Color(0xFF7B61FF),
    accentHigh: Color(0xFFF25C78),
    accentLow: Color(0xFF8B93A7),
    textPrimary: Color(0xFF241B22),
    textSecondary: Color(0xFF6F5F69),
    border: Color(0xFFF2DCE2),
    cardShadow: Color(0x14D95B7A),
  );

  static const lavender = LunaPalette(
    id: LunaThemeId.lavender,
    name: 'Lavender & White',
    subtitle: 'Soft lilac & fertile purple',
    brightness: Brightness.light,
    background: Color(0xFFF5F2FF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEDE7FF),
    primary: Color(0xFF7C4DFF),
    primarySoft: Color(0xFFE6DCFF),
    secondary: Color(0xFFEC5F95),
    accentOvulation: Color(0xFF651FFF),
    accentFertile: Color(0xFF7C4DFF),
    accentPeriod: Color(0xFFEC5F95),
    accentLuteal: Color(0xFF4CA5B8),
    accentPeak: Color(0xFF651FFF),
    accentHigh: Color(0xFF9E6BFF),
    accentLow: Color(0xFF8C88A4),
    textPrimary: Color(0xFF201A33),
    textSecondary: Color(0xFF665E7F),
    border: Color(0xFFE1D9F8),
    cardShadow: Color(0x147C4DFF),
  );

  static const softSage = LunaPalette(
    id: LunaThemeId.softSage,
    name: 'Soft Sage',
    subtitle: 'Botanical green & warm cream',
    brightness: Brightness.light,
    background: Color(0xFFF3F7F4),
    surface: Color(0xFFFFFEFB),
    surfaceAlt: Color(0xFFE5EFE8),
    primary: Color(0xFF468267),
    primarySoft: Color(0xFFD9EAE0),
    secondary: Color(0xFFD9726A),
    accentOvulation: Color(0xFF3E7CB1),
    accentFertile: Color(0xFF468267),
    accentPeriod: Color(0xFFD9726A),
    accentLuteal: Color(0xFFC9924A),
    accentPeak: Color(0xFF2D6A4F),
    accentHigh: Color(0xFF5C9B7B),
    accentLow: Color(0xFF7E8C84),
    textPrimary: Color(0xFF1C2922),
    textSecondary: Color(0xFF5A6D63),
    border: Color(0xFFD6E3DA),
    cardShadow: Color(0x143D6E57),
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
    secondary: Color(0xFF5D9E93),
    accentOvulation: Color(0xFF7D67C8),
    accentFertile: Color(0xFF5D9E93),
    accentPeriod: Color(0xFFD95B5B),
    accentLuteal: Color(0xFFF0A24F),
    accentPeak: Color(0xFFCC5533),
    accentHigh: Color(0xFFEA8358),
    accentLow: Color(0xFF9C8478),
    textPrimary: Color(0xFF2B1D17),
    textSecondary: Color(0xFF776156),
    border: Color(0xFFF2DFD2),
    cardShadow: Color(0x14D66D48),
  );

  static const midnightPlum = LunaPalette(
    id: LunaThemeId.midnightPlum,
    name: 'Midnight Plum',
    subtitle: 'OLED dark with rose & violet',
    brightness: Brightness.dark,
    background: Color(0xFF0C0912),
    surface: Color(0xFF191323),
    surfaceAlt: Color(0xFF251C34),
    primary: Color(0xFFF47C98),
    primarySoft: Color(0xFF3A1F31),
    secondary: Color(0xFFA78BFA),
    accentOvulation: Color(0xFFA78BFA),
    accentFertile: Color(0xFF4FD1C5),
    accentPeriod: Color(0xFFF47C98),
    accentLuteal: Color(0xFFF6AD7B),
    accentPeak: Color(0xFFC4B5FD),
    accentHigh: Color(0xFFF47C98),
    accentLow: Color(0xFF9087A3),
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
      onPrimary: Colors.white,
      secondary: secondary,
      onSecondary: Colors.white,
      error: const Color(0xFFD94A5A),
      onError: Colors.white,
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
