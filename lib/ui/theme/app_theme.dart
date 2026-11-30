import 'package:flutter/material.dart';

// Palet kuning telur + oranye
class AppColors {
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

  static Color textOn(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppColors.yolk
      : AppColors.text;

  static Color mutedOn(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFD8CFC7)
      : AppColors.muted;

  static Color surfaceOn(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF2B231F)
      : Colors.white;

  static Color fieldOn(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF2B231F)
      : field;
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        primary: AppColors.orange,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.orangeSoft,
        elevation: 0,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected)
                ? AppColors.orange
                : AppColors.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected)
                ? AppColors.orange
                : AppColors.muted,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(AppColors.orange),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.outline, width: 1.5),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.dark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textTheme: ThemeData.light(useMaterial3: true).textTheme
          .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    );
  }

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: AppColors.orange,
      ),
      scaffoldBackgroundColor: const Color(0xFF17120F),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF241E1A),
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.orange.withValues(alpha: 0.22),
        elevation: 0,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected)
                ? AppColors.yolk
                : const Color(0xFFD8CFC7),
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected)
                ? AppColors.yolk
                : const Color(0xFFD8CFC7),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2B231F),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(AppColors.orange),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.yolk,
        displayColor: AppColors.yolk,
      ),
      iconTheme: const IconThemeData(color: AppColors.yolk),
    );
  }
}
