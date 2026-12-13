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
