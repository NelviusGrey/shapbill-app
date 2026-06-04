import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _buildTheme(Brightness.light);
  static ThemeData dark() => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scaffoldTone = isDark ? const Color(0xFF091510) : const Color(0xFFF7FCFA);
    final canvasTone = isDark ? const Color(0xFF0C1C15) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFF1F8F5) : AppColors.ink;
    final textMuted = isDark ? const Color(0xFF9AB1A7) : AppColors.muted;
    final glassBase = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.62);

    final baseBody = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    final textTheme = baseBody.copyWith(
      displayLarge: GoogleFonts.sora(fontSize: 42, fontWeight: FontWeight.w700, color: textPrimary),
      displayMedium: GoogleFonts.sora(fontSize: 34, fontWeight: FontWeight.w700, color: textPrimary),
      headlineMedium: GoogleFonts.sora(fontSize: 26, fontWeight: FontWeight.w700, color: textPrimary),
      headlineSmall: GoogleFonts.sora(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary),
      titleLarge: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
      bodyLarge: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      bodyMedium: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
      bodySmall: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w500, color: textMuted),
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      secondary: AppColors.softGold,
      onSecondary: isDark ? AppColors.deepEmerald : Colors.white,
      error: AppColors.danger,
      onError: Colors.white,
      surface: canvasTone,
      onSurface: textPrimary,
      tertiary: AppColors.deepEmerald,
      onTertiary: Colors.white,
      outline: isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.76),
      outlineVariant: isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.softGray,
      shadow: Colors.black.withValues(alpha: isDark ? 0.24 : 0.08),
      scrim: Colors.black.withValues(alpha: 0.42),
      inverseSurface: isDark ? const Color(0xFFF6FCF8) : const Color(0xFF0F1714),
      onInverseSurface: isDark ? AppColors.ink : Colors.white,
      inversePrimary: AppColors.mint,
      surfaceTint: AppColors.emerald,
    );

    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(
        color: isDark ? Colors.white.withValues(alpha: 0.14) : AppColors.glassStroke,
        width: 1.1,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldTone,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
      ),
      cardTheme: CardThemeData(
        color: glassBase,
        shadowColor: const Color(0x33043B2E),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.38),
        hintStyle: textTheme.bodyMedium?.copyWith(color: textMuted.withValues(alpha: 0.86)),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textMuted),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.softGold, width: 1.4),
        ),
        errorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        focusedErrorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      ),
      chipTheme: ChipThemeData(
        selectedColor: AppColors.emerald.withValues(alpha: 0.16),
        secondarySelectedColor: AppColors.emerald.withValues(alpha: 0.16),
        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.52),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.glassStroke),
        labelStyle: textTheme.bodySmall?.copyWith(color: textPrimary),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.deepEmerald,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      dividerColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.45),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF102019).withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.94),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark ? const Color(0xFF102019) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? const Color(0xFF102019) : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
