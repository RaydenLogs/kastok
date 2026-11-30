import 'package:flutter/material.dart';

/// Palet warna aplikasi Kastok (kuning telur + oranye hangat).
class AppColors {
  AppColors._();

  static const yolk = Color(0xFFFFC83D);
  static const yolkSoft = Color(0xFFFFF0C2);
  static const orange = Color(0xFFFF6F2D);
  static const orangeDeep = Color(0xFFE85A17);
  static const orangeSoft = Color(0xFFFFE6D2);
  static const bg = Color(0xFFFFF9EF);
  static const field = Color(0xFFFFF6E8);
  static const text = Color(0xFF2B1D12);
  static const muted = Color(0xFF9C8676);
  static const outline = Color(0xFFF5E1C8);
  static const dark = Color(0xFF211B17);
  static const darkSurface = Color(0xFF2B231F);
  static const darkOutline = Color(0xFF42362F);
  static const darkMuted = Color(0xFFD8CFC7);
  static const danger = Color(0xFFD93025);
  static const dangerSoft = Color(0xFFFDE7E4);
  static const shadow = Color(0x1F9A5A1F);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6A2B), Color(0xFFFF8F33), yolk],
    stops: [0, 0.62, 1],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9A3D), orange],
  );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color textOn(BuildContext context) =>
      isDark(context) ? yolk : text;

  static Color mutedOn(BuildContext context) =>
      isDark(context) ? darkMuted : muted;

  static Color surfaceOn(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color fieldOn(BuildContext context) =>
      isDark(context) ? darkSurface : field;

  static Color outlineOn(BuildContext context) =>
      isDark(context) ? darkOutline : outline;
}

/// Konfigurasi ThemeData untuk mode terang dan mode gelap.
class AppTheme {
  AppTheme._();

  static InputDecorationTheme _inputTheme(Color fillColor) {
    OutlineInputBorder roundedBorder([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: side,
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: roundedBorder(),
      focusedBorder: roundedBorder(
        const BorderSide(color: AppColors.orange, width: 1.5),
      ),
      errorBorder: roundedBorder(
        const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: roundedBorder(
        const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }

  static final FilledButtonThemeData _filledButtonTheme =
      FilledButtonThemeData(
    style: ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll(AppColors.orange),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );

  static SnackBarThemeData _snackBarTheme() => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.dark,
    contentTextStyle: const TextStyle(color: Colors.white),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  static NavigationBarThemeData _navBarTheme({
    required Color backgroundColor,
    required Color indicatorColor,
    required Color selectedColor,
    required Color unselectedColor,
  }) {
    return NavigationBarThemeData(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      indicatorColor: indicatorColor,
      elevation: 0,
      height: 74,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? selectedColor
              : unselectedColor,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 26,
          color: states.contains(WidgetState.selected)
              ? selectedColor
              : unselectedColor,
        ),
      ),
    );
  }

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        primary: AppColors.orange,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      navigationBarTheme: _navBarTheme(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.orangeSoft,
        selectedColor: AppColors.orange,
        unselectedColor: AppColors.muted,
      ),
      inputDecorationTheme: _inputTheme(AppColors.field),
      filledButtonTheme: _filledButtonTheme,
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.outline, width: 1.5),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: _snackBarTheme(),
      textTheme: ThemeData.light(useMaterial3: true).textTheme.apply(
            bodyColor: AppColors.text,
            displayColor: AppColors.text,
          ),
    );
  }

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: AppColors.orange,
        primary: AppColors.orange,
      ),
      scaffoldBackgroundColor: const Color(0xFF17120F),
      navigationBarTheme: _navBarTheme(
        backgroundColor: const Color(0xFF241E1A),
        indicatorColor: AppColors.orange.withValues(alpha: 0.22),
        selectedColor: AppColors.yolk,
        unselectedColor: AppColors.darkMuted,
      ),
      inputDecorationTheme: _inputTheme(AppColors.darkSurface),
      filledButtonTheme: _filledButtonTheme,
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.yolk,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.darkOutline, width: 1.5),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: _snackBarTheme(),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.yolk,
        displayColor: AppColors.yolk,
      ),
      iconTheme: const IconThemeData(color: AppColors.yolk),
    );
  }
}
