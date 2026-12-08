import 'package:flutter/material.dart';

import 'accent_options.dart';

/// Turunan warna lengkap dari satu warna utama (aksen).
class AccentPalette {
  const AccentPalette({
    required this.primary,
    required this.deep,
    required this.soft,
    required this.secondary,
    required this.secondarySoft,
    required this.bg,
    required this.field,
    required this.outline,
    required this.text,
    required this.muted,
    required this.shadow,
    required this.headerColors,
    required this.accentColors,
  });

  final Color primary;
  final Color deep;
  final Color soft;
  final Color secondary;
  final Color secondarySoft;
  final Color bg;
  final Color field;
  final Color outline;
  final Color text;
  final Color muted;
  final Color shadow;
  final List<Color> headerColors; // Gradien header: 3 warna
  final List<Color> accentColors; // Gradien tombol/aksen: 2 warna

  /// Palet oranye asli aplikasi (tampilan bawaan, tidak berubah).
  static const orange = AccentPalette(
    primary: Color(0xFFFF6F2D),
    deep: Color(0xFFE85A17),
    soft: Color(0xFFFFE6D2),
    secondary: Color(0xFFFFC83D),
    secondarySoft: Color(0xFFFFF0C2),
    bg: Color(0xFFFFF9EF),
    field: Color(0xFFFFF6E8),
    outline: Color(0xFFF5E1C8),
    text: Color(0xFF2B1D12),
    muted: Color(0xFF9C8676),
    shadow: Color(0x1F9A5A1F),
    headerColors: [Color(0xFFFF6A2B), Color(0xFFFF8F33), Color(0xFFFFC83D)],
    accentColors: [Color(0xFFFF9A3D), Color(0xFFFF6F2D)],
  );

  static Color _hsl(double h, double s, double l) => HSLColor.fromAHSL(
    1,
    h % 360,
    s.clamp(0.0, 1.0),
    l.clamp(0.0, 1.0),
  ).toColor();

  /// Membuat palet dari warna aksen. Di tema gelap, aksen yang terlalu gelap dicerahkan agar terbaca.
  factory AccentPalette.forAccent(Color accent, {required bool isDark}) {
    var base = HSLColor.fromColor(accent);
    if (isDark && base.lightness < 0.40) {
      base = base.withLightness(base.saturation < 0.15 ? 0.92 : 0.62);
    }
    final primary = base.toColor();
    if (primary.toARGB32() == kDefaultAccentColor.toARGB32()) return orange;

    final h = base.hue;
    final s = base.saturation;
    final l = base.lightness;
    final neutral = s < 0.15;

    final secondary = neutral
        ? _hsl(h, s, l + 0.22)
        : _hsl(h + 28, s + 0.1, l < 0.55 ? 0.62 : l);
    final secondaryHsl = HSLColor.fromColor(secondary);

    return AccentPalette(
      primary: primary,
      deep: _hsl(h, s, l * 0.82),
      soft: _hsl(h, neutral ? s : s.clamp(0.0, 0.9), 0.92),
      secondary: secondary,
      secondarySoft: _hsl(
        secondaryHsl.hue,
        secondaryHsl.saturation.clamp(0.0, 0.9),
        0.91,
      ),
      bg: _hsl(h, neutral ? s : s.clamp(0.0, 0.8), 0.975),
      field: _hsl(h, neutral ? s : s.clamp(0.0, 0.8), 0.955),
      outline: _hsl(h, neutral ? s : s.clamp(0.0, 0.5), 0.88),
      text: _hsl(h, s.clamp(0.0, 0.35), 0.12),
      muted: _hsl(h, s.clamp(0.0, 0.18), 0.5),
      shadow: _hsl(h, s, l * 0.6).withValues(alpha: 0.14),
      headerColors: [primary, Color.lerp(primary, secondary, 0.55)!, secondary],
      accentColors: [Color.lerp(primary, secondary, 0.35)!, primary],
    );
  }
}

/// Palet warna aplikasi Kastok. Warna aksen mengikuti pilihan pengguna lewat [apply].
class AppColors {
  AppColors._();

  static AccentPalette _p = AccentPalette.orange;

  /// Menerapkan warna aksen dan mode terang/gelap. Panggil sebelum membangun ulang UI.
  static void apply(Color accent, {required bool isDark}) {
    _p = AccentPalette.forAccent(accent, isDark: isDark);
  }

  // ---- Warna aksen (berubah mengikuti pilihan pengguna) ----
  static Color get yolk => _p.secondary;
  static Color get yolkSoft => _p.secondarySoft;
  static Color get orange => _p.primary;
  static Color get orangeDeep => _p.deep;
  static Color get orangeSoft => _p.soft;
  static Color get bg => _p.bg;
  static Color get field => _p.field;
  static Color get text => _p.text;
  static Color get muted => _p.muted;
  static Color get outline => _p.outline;
  static Color get shadow => _p.shadow;

  /// Warna teks/ikon di atas warna aksen solid atau gradien (putih atau gelap, mana yang terbaca).
  static Color get onAccent =>
      _p.primary.computeLuminance() > 0.40 ? text : Colors.white;

  /// Warna teks pada chip terpilih (condong ke teks gelap seperti desain awal).
  static Color get onAccentChip =>
      _p.primary.computeLuminance() > 0.25 ? text : Colors.white;

  static LinearGradient get headerGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _p.headerColors,
    stops: const [0, 0.62, 1],
  );

  static LinearGradient get accentGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: _p.accentColors,
  );

  // ---- Warna tetap ----
  static const dark = Color(0xFF211B17);
  static const darkSurface = Color(0xFF2B231F);
  static const darkOutline = Color(0xFF42362F);
  static const darkMuted = Color(0xFFD8CFC7);
  static const danger = Color(0xFFD93025);
  static const dangerSoft = Color(0xFFFDE7E4);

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
        BorderSide(color: AppColors.orange, width: 1.5),
      ),
      errorBorder: roundedBorder(
        const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: roundedBorder(
        const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }

  static FilledButtonThemeData get _filledButtonTheme => FilledButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(AppColors.orange),
      foregroundColor: WidgetStatePropertyAll(AppColors.onAccent),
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
          side: BorderSide(color: AppColors.outline, width: 1.5),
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
      iconTheme: IconThemeData(color: AppColors.yolk),
    );
  }
}
