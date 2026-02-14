import 'dart:ui' show ColorSpace;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// Design tokens
//
// Semantic colors, type scale, spacing and radii mirrored from the Figma
// variables (see `shared/tokens.json`). Every color has a dark and a light
// value; screens read them with `AppColors.of(context)` and never use raw hex.

/// Display P3 color (components 0…1) for vivid status and accent colors.
Color p3(double r, double g, double b, [double a = 1]) =>
    Color.from(alpha: a, red: r, green: g, blue: b, colorSpace: ColorSpace.displayP3);

/// Parses "#RRGGBB" / "#RRGGBBAA".
Color hexColor(String hex, {Color fallback = const Color(0xFF121316)}) {
  var s = hex.replaceAll('#', '');
  if (s.length == 8) s = s.substring(6) + s.substring(0, 6); // RRGGBBAA → AARRGGBB
  if (s.length == 6) s = 'FF$s';
  final v = int.tryParse(s, radix: 16);
  return v == null ? fallback : Color(v);
}

/// "#RRGGBB" interpreted in Display P3 (used for category accents).
Color p3Hex(String hex) {
  final c = hexColor(hex);
  return p3(c.r, c.g, c.b);
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.isDark,
    required this.background,
    required this.layout,
    required this.elevated,
    required this.card,
    required this.cardInner,
    required this.muted,
    required this.mask,
    required this.playerBackground,
    required this.foreground,
    required this.foregroundMuted,
    required this.primary,
    required this.primaryForeground,
    required this.border,
    required this.success,
    required this.successBright,
    required this.warning,
    required this.info,
    required this.destructive,
    required this.star,
  });

  final bool isDark;
  // Backgrounds
  final Color background;
  final Color layout;
  final Color elevated;
  final Color card;
  final Color cardInner;
  final Color muted;
  final Color mask;
  final Color playerBackground;
  // Content
  final Color foreground;
  final Color foregroundMuted;
  // Actions
  final Color primary;
  final Color primaryForeground;
  // Lines
  final Color border;
  // Status (Display P3)
  final Color success;
  final Color successBright;
  final Color warning;
  final Color info;
  final Color destructive;

  /// Rating stars and highlights.
  final Color star;

  /// Foreground at an opacity, e.g. `c.fg(0.6)`.
  Color fg(double opacity) => foreground.withValues(alpha: opacity);

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>() ?? dark;

  static final dark = AppColors(
    isDark: true,
    background: const Color(0xFF121316),
    layout: const Color(0xFF121316),
    elevated: const Color(0xFF1C1D20),
    card: const Color(0x4D2B2E35),
    cardInner: const Color(0x4D0C0C10),
    muted: const Color(0xFF26292D),
    mask: const Color(0xCC121316),
    playerBackground: const Color(0x66121316),
    foreground: const Color(0xFFFAFAFA),
    foregroundMuted: const Color(0xFF96989E),
    primary: const Color(0xFFF3F3F3),
    primaryForeground: const Color(0xFF000000),
    border: const Color(0xFF373942),
    success: p3(0.00, 0.62, 0.42),
    successBright: p3(0.10, 0.82, 0.48),
    warning: p3(1.00, 0.72, 0.00),
    info: p3(0.18, 0.42, 1.00),
    destructive: p3(1.00, 0.27, 0.25),
    star: p3(1.00, 0.78, 0.05),
  );

  static final light = AppColors(
    isDark: false,
    background: const Color(0xFFF8FAFC),
    layout: const Color(0xFFF8FAFC),
    elevated: const Color(0xFFFFFFFF),
    card: const Color(0xFFFFFFFF),
    cardInner: const Color(0x0A0A0A0A),
    muted: const Color(0xFFE6E6E6),
    mask: const Color(0xCCFFFFFF),
    playerBackground: const Color(0x33FFFFFF),
    foreground: const Color(0xFF0A0A0A),
    foregroundMuted: const Color(0xFF6B6E75),
    primary: const Color(0xFF000000),
    primaryForeground: const Color(0xFFFAFAFA),
    border: const Color(0xFFE5E5E5),
    success: p3(0.00, 0.55, 0.37),
    successBright: p3(0.00, 0.68, 0.40),
    warning: p3(0.93, 0.58, 0.00),
    info: p3(0.10, 0.32, 0.92),
    destructive: p3(0.90, 0.16, 0.16),
    star: p3(0.98, 0.64, 0.00),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => (other is AppColors && t > 0.5) ? other : this;
}

/// Shortcut: `context.colors.foreground`.
extension AppThemeContext on BuildContext {
  AppColors get colors => AppColors.of(this);
  bool get isCupertino {
    final p = Theme.of(this).platform;
    return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
  }
}

// MARK: Typography — Figma `size/weight` scale (SF Pro on iOS, Roboto on Android).

class AppType {
  static const _family = null;
  static TextStyle _s(double size, FontWeight w, double lineSpacing) => TextStyle(
    fontFamily: _family,
    fontSize: size,
    fontWeight: w,
    height: (size + lineSpacing) / size,
    letterSpacing: 0,
  );

  static final xs = _s(12, FontWeight.w400, 4);
  static final xsMedium = _s(12, FontWeight.w500, 4);
  static final sm = _s(13, FontWeight.w400, 4);
  static final smMedium = _s(13, FontWeight.w500, 4);
  static final base = _s(14, FontWeight.w400, 6);
  static final baseMedium = _s(14, FontWeight.w500, 6);
  static final baseSemibold = _s(14, FontWeight.w600, 6);
  static final lg = _s(16, FontWeight.w400, 8);
  static final lgMedium = _s(16, FontWeight.w500, 8);
  static final xl = _s(18, FontWeight.w400, 8);
  static final xlSemibold = _s(18, FontWeight.w600, 8);
  static final title2 = _s(20, FontWeight.w600, 8);
  static final title = _s(24, FontWeight.w600, 6);
  static final largeTitle = _s(30, FontWeight.w600, 6);
  static final display = _s(36, FontWeight.w700, 6);

  /// Serif display font used for series titles (bundled Cinzel, OFL).
  static TextStyle cinzel(double size, {FontWeight weight = FontWeight.w600}) =>
      TextStyle(fontFamily: 'Cinzel', fontSize: size, fontWeight: weight);
}

/// 4-point spacing scale.
class Spacing {
  static const double xxs = 4, xs = 8, sm = 12, md = 16, lg = 24, xl = 32, xxl = 48;
}

/// Corner radii.
class Radii {
  static const double sm = 8, md = 12, lg = 16, xl = 24, xxl = 32;
}

// MARK: ThemeData

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.primaryForeground,
    secondary: c.foreground,
    onSecondary: c.background,
    error: c.destructive,
    onError: Colors.white,
    surface: c.background,
    onSurface: c.foreground,
    surfaceContainerLowest: c.background,
    surfaceContainerLow: c.elevated,
    surfaceContainer: c.elevated,
    surfaceContainerHigh: c.elevated,
    surfaceContainerHighest: c.muted,
    onSurfaceVariant: c.foregroundMuted,
    outline: c.border,
    outlineVariant: c.border,
    secondaryContainer: c.muted,
    onSecondaryContainer: c.foreground,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.foreground, displayColor: c.foreground),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.foreground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: AppType.lgMedium.copyWith(color: c.foreground, fontWeight: FontWeight.w600),
    ),
    dividerTheme: DividerThemeData(color: c.border, thickness: 0.5, space: 0.5),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.elevated,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.fg(0.3),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.successBright : c.muted),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.foreground,
      inactiveTrackColor: c.fg(0.2),
      thumbColor: c.foreground,
      overlayColor: c.fg(0.08),
      trackHeight: 4,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.foreground,
      linearTrackColor: c.fg(0.15),
      circularTrackColor: c.fg(0.15),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.foreground : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.background : c.foreground,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: c.border)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.fg(0.12),
      labelTextStyle: WidgetStatePropertyAll(AppType.xsMedium.copyWith(color: c.foreground)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.foreground,
      contentTextStyle: AppType.baseMedium.copyWith(color: c.background),
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: c.foreground,
      scaffoldBackgroundColor: c.background,
      barBackgroundColor: c.background,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
