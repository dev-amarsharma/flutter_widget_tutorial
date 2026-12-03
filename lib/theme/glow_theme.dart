import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App palette — "Night ocean".
///
/// Same glow style as the other apps in this family, on this app's own base
/// colour. Mostly [forest] (background), [moss] for surfaces, [mist] for
/// text. [glow] is rare — one main action per screen.
class GlowColors {
  GlowColors._();

  // Core palette
  static const deepNight = Color(0xFF020B14); // page edges, overlays
  static const forest = Color(0xFF061826); // main background
  static const moss = Color(0xFF0B2A3D); // cards, sheets, buttons
  static const glow = Color(0xFF5CE1FF); // primary action, focus
  static const mist = Color(0xFFE6F8FF); // text and icons

  // Derived tones
  static const canopy = Color(0xFF0D3550); // glow at the top of each page
  static const mossLight = Color(0xFF134056);
  static const mistMuted = Color(0xFF9BBACB);
  static const mistFaint = Color(0xFF5E7D8F);
  static const border = Color(0x22E6F8FF);

  // Tile colours — used as the base colour of each learning branch,
  // and for rewards (XP, streaks, badges).
  static const cyan = Color(0xFF5FD9C8);
  static const lime = Color(0xFFA6DB5C);
  static const gold = Color(0xFFF2CF5E);
  static const pink = Color(0xFFEE7FBE);
  static const violet = Color(0xFFA08AF0);
  static const orange = Color(0xFFF5A35C);

  static const List<Color> branchColors = [
    cyan,
    lime,
    gold,
    pink,
    violet,
    orange,
  ];

  /// Base colour for the branch (learning track) at [index].
  static Color branch(int index) =>
      branchColors[index.abs() % branchColors.length];

  // Feedback
  static const success = glow;
  static const danger = pink;
}

/// Fredoka for headings and numbers, Manrope for everything you read.
class GlowText {
  GlowText._();

  static TextStyle display({Color color = GlowColors.mist, double size = 34}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        height: 38 / 34,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle title({Color color = GlowColors.mist, double size = 22}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle number({Color color = GlowColors.mist, double size = 18}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.1,
      );

  static TextStyle body({
    Color color = GlowColors.mist,
    double size = 16,
    FontWeight weight = FontWeight.w600,
  }) =>
      GoogleFonts.manrope(
        fontSize: size,
        height: 1.5,
        fontWeight: weight,
        color: color,
      );

  static TextStyle caption({Color color = GlowColors.mistMuted, double size = 13}) =>
      GoogleFonts.manrope(
        fontSize: size,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle label({Color color = GlowColors.glow, double size = 12}) =>
      GoogleFonts.manrope(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        color: color,
      );
}

class GlowTheme {
  GlowTheme._();

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
    );

    final textTheme = GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: GlowColors.mist,
      displayColor: GlowColors.mist,
    );

    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: GlowColors.glow,
        onPrimary: GlowColors.deepNight,
        secondary: GlowColors.cyan,
        onSecondary: GlowColors.deepNight,
        tertiary: GlowColors.gold,
        error: GlowColors.pink,
        onError: GlowColors.deepNight,
        surface: GlowColors.moss,
        onSurface: GlowColors.mist,
        surfaceContainerHighest: GlowColors.mossLight,
        outline: GlowColors.border,
      ),
      scaffoldBackgroundColor: GlowColors.forest,
      canvasColor: GlowColors.forest,
      textTheme: textTheme.copyWith(
        headlineLarge: GlowText.display(),
        headlineMedium: GlowText.title(size: 28),
        titleLarge: GlowText.title(),
        titleMedium: GlowText.title(size: 18),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: GlowColors.mist,
        titleTextStyle: GlowText.title(size: 20),
        iconTheme: const IconThemeData(color: GlowColors.mist),
      ),
      iconTheme: const IconThemeData(color: GlowColors.mist),
      dividerColor: GlowColors.border,
      dividerTheme: const DividerThemeData(color: GlowColors.border, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: GlowColors.glow,
        linearTrackColor: GlowColors.deepNight,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: GlowColors.mossLight,
        contentTextStyle: GlowText.body(size: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: GlowColors.border),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GlowColors.moss,
        hintStyle: GlowText.caption(color: GlowColors.mistFaint, size: 14),
        prefixIconColor: GlowColors.mistMuted,
        suffixIconColor: GlowColors.mistMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: GlowColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: GlowColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: GlowColors.glow, width: 1.4),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? GlowColors.mist
              : GlowColors.mistMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? GlowColors.glow
              : GlowColors.deepNight,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(GlowColors.border),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: GlowColors.moss,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: GlowColors.border),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: GlowColors.moss,
        dialHandColor: GlowColors.glow,
        hourMinuteColor: GlowColors.mossLight,
        hourMinuteTextColor: GlowColors.mist,
        dayPeriodColor: GlowColors.mossLight,
        dayPeriodTextColor: GlowColors.mist,
        dialBackgroundColor: GlowColors.deepNight,
        entryModeIconColor: GlowColors.mistMuted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: GlowColors.glow,
        unselectedLabelColor: GlowColors.mistMuted,
        indicatorColor: GlowColors.glow,
        dividerColor: GlowColors.border,
        labelStyle: GlowText.body(size: 14, weight: FontWeight.w700),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: GlowColors.glow),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: GlowColors.glow,
        selectionColor: Color(0x555CE1FF),
        selectionHandleColor: GlowColors.glow,
      ),
    );
  }
}
