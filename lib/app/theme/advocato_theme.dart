import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/constants.dart';

ThemeData buildAdvocatoLightTheme() {
  return _applyTypography(_buildTheme(Brightness.light));
}

ThemeData buildAdvocatoDarkTheme() {
  return _applyTypography(_buildTheme(Brightness.dark));
}

ThemeData _buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;

  final ColorScheme colorScheme = isLight
      ? ColorScheme.light(
          primary: AdvocatoColors.primaryLight,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFD6DEE8),
          onPrimaryContainer: const Color(0xFF1A2B3D),
          secondary: AdvocatoColors.accent,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFEDE4D4),
          onSecondaryContainer: const Color(0xFF3D3225),
          tertiary: const Color(0xFF8B7355),
          onTertiary: Colors.white,
          surface: AdvocatoColors.surfaceLight,
          onSurface: const Color(0xFF1C1B1A),
          surfaceContainerHighest: AdvocatoColors.surfaceContainerLight,
          onSurfaceVariant: const Color(0xFF4F4D4A),
          outline: const Color(0xFF7F7D79),
          outlineVariant: const Color(0xFFC8C5C0),
          error: AdvocatoColors.error,
          onError: Colors.white,
          errorContainer: const Color(0xFFF2D8D8),
          onErrorContainer: const Color(0xFF3B1111),
          inverseSurface: const Color(0xFF31302E),
          shadow: const Color(0xFF1C1B1A),
        )
      : ColorScheme.dark(
          surface: AdvocatoColors.surfaceDark,
          onSurface: const Color(0xFFE4E2DD),
          primary: AdvocatoColors.primaryDark,
          onPrimary: const Color(0xFF0F1E2D),
          primaryContainer: const Color(0xFF1E3450),
          onPrimaryContainer: const Color(0xFFD3DEE8),
          secondary: const Color(0xFFD4C4A8),
          onSecondary: const Color(0xFF2D2418),
          secondaryContainer: const Color(0xFF4A3F30),
          onSecondaryContainer: const Color(0xFFEDE4D4),
          tertiary: const Color(0xFFA3947A),
          onTertiary: Colors.white,
          surfaceContainerHighest: AdvocatoColors.surfaceContainerDark,
          onSurfaceVariant: const Color(0xFFC8C5BE),
          outline: const Color(0xFF928F89),
          outlineVariant: const Color(0xFF494741),
          error: const Color(0xFFCF6679),
          onError: const Color(0xFF3B1111),
          errorContainer: const Color(0xFF5C1B1B),
          onErrorContainer: const Color(0xFFF2D8D8),
          inverseSurface: const Color(0xFFE4E2DD),
          shadow: const Color(0xFF000000),
        );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
      ),
      color: isLight ? const Color(0xFFF7F5F0) : const Color(0xFF1E1E2E),
      surfaceTintColor: Colors.transparent,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.06),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: isLight
          ? const Color(0xFFF7F5F0)
          : const Color(0xFF1E1E2E),
      indicatorColor: colorScheme.secondaryContainer.withValues(alpha: 0.5),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: colorScheme.onSurfaceVariant,
        );
      }),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AdvocatoColors.accent,
      foregroundColor: Colors.white,
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onSecondaryContainer;
          }
          return colorScheme.onSurface;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.secondaryContainer;
          }
          return Colors.transparent;
        }),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
          ),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: colorScheme.onPrimary,
        backgroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      hintStyle: TextStyle(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.large),
      ),
      elevation: 2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.small),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AdvocatoRadius.large),
          topRight: Radius.circular(AdvocatoRadius.large),
        ),
      ),
      elevation: 2,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
      thickness: 0.5,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
      ),
      elevation: 0,
      pressElevation: 1,
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.secondaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSurface),
      secondaryLabelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
      ),
      elevation: 3,
      color: colorScheme.surface,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        elevation: WidgetStatePropertyAll(3),
        shadowColor: WidgetStatePropertyAll(
          colorScheme.shadow.withValues(alpha: 0.12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
            side: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
          ),
        ),
        backgroundColor: WidgetStatePropertyAll(colorScheme.surface),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.onSurface,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.pill),
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(
        isLight ? const Color(0xFFEFEBE0) : const Color(0xFF252540),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    extensions: [],
  );
}

ThemeData _applyTypography(ThemeData base) {
  return base.copyWith(textTheme: GoogleFonts.interTextTheme(base.textTheme));
}
