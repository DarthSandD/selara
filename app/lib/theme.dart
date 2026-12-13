import 'package:flutter/material.dart';

/// Selara tokens. See DESIGN.md for the reasoning and each color's job.
class SelaraColors {
  static const beras = Color(0xFFF8F8F5); // warm-green white background
  static const putihDaun = Color(0xFFFFFFFF); // hero surface only
  static const pandan = Color(0xFF0E5B3F); // deep pandan, primary
  static const daunMuda = Color(0xFF1E9E57); // live accent, savings
  static const kunyit = Color(0xFFE8A33D); // turmeric, sparingly
  static const tintaDaun = Color(0xFF14201A); // green-black ink
  static const kabut = Color(0xFFE4EDE5); // mist divider / chip fill
  static const malamDapur = Color(0xFF101613); // dark bg
  static const malamSurface = Color(0xFF1B231E);
  static const pandanDark = Color(0xFF2FA36B);
}

/// Soft photo depth. Green-tinted in light mode so photos sit on Beras
/// instead of looking pasted; deep black with a faint rim in Malam Dapur.
/// Two layers: a tight contact shadow plus a wide ambient falloff.
class SelaraShadows {
  /// List thumbs (week, recipes, payoff, swap). Restrained on purpose:
  /// rows must not turn into heavy cards.
  static List<BoxShadow> photoThumb(Brightness brightness) =>
      brightness == Brightness.dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
            ]
          : [
              BoxShadow(
                color: SelaraColors.tintaDaun.withValues(alpha: 0.20),
                blurRadius: 16,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: SelaraColors.pandan.withValues(alpha: 0.07),
                blurRadius: 26,
                offset: const Offset(0, 12),
                spreadRadius: -10,
              ),
            ];

  /// Hero photos: dish detail, intro steps. One step deeper than thumbs.
  static List<BoxShadow> photoHero(Brightness brightness) =>
      brightness == Brightness.dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 30,
                offset: const Offset(0, 14),
                spreadRadius: -8,
              ),
            ]
          : [
              BoxShadow(
                color: SelaraColors.tintaDaun.withValues(alpha: 0.20),
                blurRadius: 24,
                offset: const Offset(0, 12),
                spreadRadius: -8,
              ),
              BoxShadow(
                color: SelaraColors.pandan.withValues(alpha: 0.10),
                blurRadius: 44,
                offset: const Offset(0, 22),
                spreadRadius: -14,
              ),
            ];

  /// Splash collage. [lift] 0 = side photos, 1 = center rendang, which
  /// floats highest and casts onto the sides behind it.
  static List<BoxShadow> collage(Brightness brightness, double lift) {
    final dark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.40 + 0.12 * lift)
            : SelaraColors.tintaDaun.withValues(alpha: 0.15 + 0.08 * lift),
        blurRadius: 26 + 18 * lift,
        offset: Offset(0, 8 + 6 * lift),
        spreadRadius: -10 - 6 * lift,
      ),
      if (!dark)
        BoxShadow(
          color: SelaraColors.pandan.withValues(alpha: 0.05 + 0.03 * lift),
          blurRadius: 48 + 24 * lift,
          offset: Offset(0, 16 + 10 * lift),
          spreadRadius: -22,
        ),
    ];
  }
}

/// Selara page motion: fade with a short rise, easeOutCubic, 300ms.
/// Calmer than the stock Material slide, same on every platform.
class _SelaraPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SelaraPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.025), end: Offset.zero)
            .animate(curved),
        child: child,
      ),
    );
  }
}

ThemeData selaraTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? SelaraColors.pandanDark : SelaraColors.pandan,
    onPrimary: Colors.white,
    secondary: SelaraColors.kunyit,
    onSecondary: SelaraColors.tintaDaun,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: dark ? SelaraColors.malamSurface : SelaraColors.putihDaun,
    onSurface: dark ? const Color(0xFFE8F0E9) : SelaraColors.tintaDaun,
    surfaceContainerLowest: dark ? SelaraColors.malamDapur : SelaraColors.beras,
    outlineVariant: dark ? const Color(0xFF2C3830) : SelaraColors.kabut,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        dark ? SelaraColors.malamDapur : SelaraColors.beras,
    fontFamily: 'PlusJakartaSans',
  );
  return base.copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _SelaraPageTransitionsBuilder(),
      TargetPlatform.iOS: _SelaraPageTransitionsBuilder(),
      TargetPlatform.linux: _SelaraPageTransitionsBuilder(),
      TargetPlatform.macOS: _SelaraPageTransitionsBuilder(),
      TargetPlatform.windows: _SelaraPageTransitionsBuilder(),
      TargetPlatform.fuchsia: _SelaraPageTransitionsBuilder(),
    }),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? SelaraColors.malamSurface : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      dragHandleColor: dark ? const Color(0xFF3A4A3F) : SelaraColors.kabut,
    ),
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800, letterSpacing: -1, height: 1.05),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.12),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.15),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16,
            fontWeight: FontWeight.w800),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: SelaraColors.daunMuda,
      inactiveTrackColor: dark ? const Color(0xFF2C3830) : SelaraColors.kabut,
      thumbColor: Colors.white,
      overlayColor: SelaraColors.daunMuda.withValues(alpha: 0.15),
      trackHeight: 7,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? SelaraColors.malamSurface : Colors.white,
      indicatorColor: SelaraColors.kabut,
      labelTextStyle: WidgetStateProperty.all(const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w700)),
    ),
    dividerTheme: DividerThemeData(
      color: dark ? const Color(0xFF2C3830) : SelaraColors.kabut,
      thickness: 1,
      space: 1,
    ),
  );
}
