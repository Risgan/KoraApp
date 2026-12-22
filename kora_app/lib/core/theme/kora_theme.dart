import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'kora_colors.dart';

abstract final class KoraTheme {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle tabular(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: tabularFeatures,
    );
  }

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF0F766E),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFCCFBF1),
          onPrimaryContainer: Color(0xFF042F2E),
          secondary: Color(0xFF2563EB),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xFFDBEAFE),
          onSecondaryContainer: Color(0xFF1E3A8A),
          tertiary: Color(0xFF0284C7),
          onTertiary: Color(0xFFFFFFFF),
          tertiaryContainer: Color(0xFFE0F2FE),
          onTertiaryContainer: Color(0xFF0C4A6E),
          error: Color(0xFFF43F5E),
          onError: Color(0xFFFFFFFF),
          errorContainer: Color(0xFFFFE4E6),
          onErrorContainer: Color(0xFF881337),
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF0F172A),
          surfaceContainerHighest: Color(0xFFEBF2F7),
          onSurfaceVariant: Color(0xFF475569),
          outline: Color(0xFFCBD5E1),
          outlineVariant: Color(0xFFDCE6F0),
          shadow: Color(0x140F172A),
          scrim: Color(0x660F172A),
          inverseSurface: Color(0xFF0F172A),
          onInverseSurface: Color(0xFFF4F8FB),
          inversePrimary: Color(0xFF34D399),
        ),
        scaffoldBg: const Color(0xFFF4F8FB),
        semanticColors: KoraSemanticColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFF34D399),
          onPrimary: Color(0xFF042F2E),
          primaryContainer: Color(0xFF0F3D36),
          onPrimaryContainer: Color(0xFFA7F3D0),
          secondary: Color(0xFF38BDF8),
          onSecondary: Color(0xFF082F49),
          secondaryContainer: Color(0xFF123552),
          onSecondaryContainer: Color(0xFFBAE6FD),
          tertiary: Color(0xFF2DD4BF),
          onTertiary: Color(0xFF042F2E),
          tertiaryContainer: Color(0xFF0D3B3A),
          onTertiaryContainer: Color(0xFF99F6E4),
          error: Color(0xFFFB7185),
          onError: Color(0xFF4C0519),
          errorContainer: Color(0xFF4C0519),
          onErrorContainer: Color(0xFFFFE4E6),
          surface: Color(0xFF101827),
          onSurface: Color(0xFFF1F5F9),
          surfaceContainerHighest: Color(0xFF1B263B),
          onSurfaceVariant: Color(0xFF94A3B8),
          outline: Color(0xFF334155),
          outlineVariant: Color(0xFF24344D),
          shadow: Color(0xFF000000),
          scrim: Color(0x99000000),
          inverseSurface: Color(0xFFF1F5F9),
          onInverseSurface: Color(0xFF070B12),
          inversePrimary: Color(0xFF0F766E),
        ),
        scaffoldBg: const Color(0xFF070B12),
        semanticColors: KoraSemanticColors.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required KoraSemanticColors semanticColors,
  }) {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      brightness == Brightness.dark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    );

    final textTheme = baseTextTheme.copyWith(
      displayMedium: baseTextTheme.displayMedium?.copyWith(
        fontSize: 34,
        height: 40 / 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: colorScheme.onSurface,
        fontFeatures: tabularFeatures,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: colorScheme.onSurface,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: colorScheme.onSurface,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: colorScheme.onSurface,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: colorScheme.onSurface,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: colorScheme.onSurface,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        color: colorScheme.onSurfaceVariant,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: colorScheme.onSurface,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: colorScheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      extensions: [semanticColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardTheme(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: colorScheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
